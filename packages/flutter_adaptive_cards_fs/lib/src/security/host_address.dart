/// Where a URL host points, as far as its text alone shows.
enum HostScope {
  /// A name, or an address outside the ranges below.
  public,

  /// The device itself: `localhost`, `127.0.0.0/8`, `::1`, and `0.0.0.0`,
  /// which operating systems connect to loopback.
  loopback,

  /// A private, link-local, or carrier-grade NAT address.
  private,

  /// Contains characters that a browser replaces with ASCII or drops, so the
  /// request may go to a different host than the text shows.
  lookAlike,
}

/// Characters that browsers convert to ASCII, or drop, when they read a host.
///
/// Examples are full-width digits, circled letters, the ideographic full stop,
/// and the soft hyphen. The ranges cover every such character that the URL
/// standard (https://url.spec.whatwg.org/#concept-domain-to-ascii) maps, and
/// some neighbors that it rejects. Letters of international domain names are
/// not in them.
final RegExp _lookAlikes = RegExp(
  r'[\u00aa\u00ad\u00b2\u00b3\u00b9\u00ba\u0132\u0133\u017f\u01c7-\u01cc'
  r'\u01f1-\u01f3\u02b0-\u02b8\u02e0-\u02e4\u034f\u037e\u115f\u1160'
  r'\u17b4\u17b5\u180b-\u180f\u1d2c-\u1d6a\u1d9b-\u1dbf\u1fef\u200b'
  r'\u2024-\u2026\u203c\u2060-\u209c\u20a8\u2100-\u217f\u2460-\u24ff'
  r'\u2a74-\u2a76\u2c7c\u2c7d\u3002\u3164\u3250-\u325f\u32b1-\u32bf'
  r'\u32cc-\u32cf\u3371-\u33ff\ua7f1-\ua7f4\ufb00-\ufb06\ufb29'
  r'\ufe00-\ufe19\ufe30-\ufe6f\ufeff\uff01-\uff5e\uff61\uffa0\u{107a5}'
  r'\u{1bca0}-\u{1bca3}\u{1ccd6}-\u{1ccf9}\u{1d173}-\u{1d17a}'
  r'\u{1d400}-\u{1d7ff}\u{1f100}-\u{1f16c}\u{1f190}\u{1fbf0}-\u{1fbf9}'
  r'\u{e0000}-\u{e0fff}]',
  unicode: true,
);

/// Classifies [host], which must not have a trailing dot.
///
/// Reads the numeric notations that browsers and operating systems accept for
/// an IPv4 address, such as `127.1`, `2130706433`, and `0x7f.0.0.1`, because a
/// check that knows fewer notations than the network stack can be bypassed.
/// Names are not resolved.
HostScope classifyHost(String host) {
  if (_hasLookAlikes(host)) return HostScope.lookAlike;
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

bool _hasLookAlikes(String host) {
  // Uri percent-encodes characters outside ASCII. An IPv6 zone id also uses %.
  if (!host.contains('%') || host.contains(':')) return false;
  try {
    return _lookAlikes.hasMatch(Uri.decodeComponent(host));
  } on Object {
    return true; // Not valid UTF-8, so what it stands for is unknown.
  }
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
