/// Where a URL host points, as far as its text alone shows.
enum HostScope {
  /// A name, or an address outside the ranges below.
  public,

  /// The device itself: `localhost`, `127.0.0.0/8`, `::1`, and `0.0.0.0`,
  /// which operating systems connect to loopback.
  loopback,

  /// A private, link-local, or carrier-grade NAT address.
  private,
}

/// Classifies [host], which must not have a trailing dot.
///
/// Reads the numeric notations that browsers and operating systems accept for
/// an IPv4 address, such as `127.1`, `2130706433`, and `0x7f.0.0.1`, because a
/// check that knows fewer notations than the network stack can be bypassed.
/// Names are not resolved, and Unicode digits, which browsers convert to ASCII,
/// are not recognized.
HostScope classifyHost(String host) {
  if (host == 'localhost' || host.endsWith('.localhost')) {
    return HostScope.loopback;
  }
  if (host.contains(':')) return _classifyIPv6(host);

  // A leading zero means octal to browsers and decimal to some resolvers, so
  // the host is only as public as its least public reading.
  for (final octal in [true, false]) {
    final address = _parseIPv4(host, leadingZeroIsOctal: octal);
    if (address == null) continue;
    final scope = _classifyIPv4(address);
    if (scope != HostScope.public) return scope;
  }
  return HostScope.public;
}

/// Parses one to four numeric parts the way `inet_aton` does: the last part
/// fills all remaining bytes.
int? _parseIPv4(String host, {required bool leadingZeroIsOctal}) {
  final parts = host.split('.');
  if (parts.length > 4) return null;

  var address = 0;
  for (final (index, part) in parts.indexed) {
    final value = _parseNumber(part, leadingZeroIsOctal: leadingZeroIsOctal);
    if (value == null) return null;
    final isLast = index == parts.length - 1;
    final bytes = isLast ? 4 - index : 1;
    // Multiplication, because shifts are limited to 32 bits on the web.
    final limit = const [1, 0x100, 0x10000, 0x1000000, 0x100000000][bytes];
    if (value >= limit) return null;
    address = address * limit + value;
  }
  return address;
}

int? _parseNumber(String part, {required bool leadingZeroIsOctal}) {
  if (part.startsWith('0x')) {
    return part.length == 2 ? 0 : _parseDigits(part.substring(2), 16);
  }
  final isOctal = leadingZeroIsOctal && part.length > 1 && part[0] == '0';
  return _parseDigits(part, isOctal ? 8 : 10);
}

/// Like [int.tryParse], but without accepting a sign.
int? _parseDigits(String digits, int radix) =>
    RegExp(r'^[0-9a-f]+$').hasMatch(digits)
    ? int.tryParse(digits, radix: radix)
    : null;

HostScope _classifyIPv4(int address) {
  final a = address ~/ 0x1000000;
  final b = address ~/ 0x10000 % 0x100;
  return switch ((a, b)) {
    (0 || 127, _) => HostScope.loopback,
    (10, _) => HostScope.private,
    (100, >= 64 && <= 127) => HostScope.private, // carrier-grade NAT
    (169, 254) => HostScope.private, // link-local
    (172, >= 16 && <= 31) => HostScope.private,
    (192, 168) => HostScope.private,
    _ => HostScope.public,
  };
}

HostScope _classifyIPv6(String host) {
  final List<int> bytes;
  try {
    // A zone id, as in fe80::1%en0, is not part of the address.
    bytes = Uri.parseIPv6Address(host.split('%').first);
  } on FormatException {
    return HostScope.public;
  }

  bool startsWith(List<int> prefix) =>
      prefix.indexed.every((entry) => bytes[entry.$1] == entry.$2);

  // Forms that carry an IPv4 address in the last four bytes: compatible (which
  // also covers :: and ::1), mapped, and NAT64.
  const zeros = [0, 0, 0, 0, 0, 0, 0, 0, 0, 0];
  if (startsWith([...zeros, 0, 0]) ||
      startsWith([...zeros, 0xff, 0xff]) ||
      startsWith([0x00, 0x64, 0xff, 0x9b, 0, 0, 0, 0, 0, 0, 0, 0])) {
    return _classifyIPv4(
      bytes.skip(12).fold(0, (value, byte) => value * 0x100 + byte),
    );
  }

  final isUniqueLocal = bytes[0] & 0xfe == 0xfc;
  final isLinkOrSiteLocal = bytes[0] == 0xfe && bytes[1] >= 0x80;
  return isUniqueLocal || isLinkOrSiteLocal
      ? HostScope.private
      : HostScope.public;
}
