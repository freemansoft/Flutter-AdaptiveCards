import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_validation.dart';
import 'package:flutter_adaptive_cards_fs/src/security/host_address.dart';

/// Validates card-controlled URLs before they are launched or fetched.
///
/// Adaptive Card JSON is untrusted input. A card can carry an
/// `Action.OpenUrl`, an image, a markdown link, an `Action.OpenUrlDialog`
/// source, or a remote card URL pointing at anything — including `javascript:`
/// payloads or private-network addresses that enable SSRF. [AdaptiveUriPolicy]
/// is the single chokepoint those URLs pass through: it enforces a scheme
/// allowlist and (for `http`/`https`) blocks loopback and private-network hosts
/// unless the host app explicitly opts in.
///
/// Use [standard] in production and [development] for local dev servers and
/// widget tests. Construct a custom instance to permit extra schemes (e.g.
/// `mailto`, `tel`) or to pin an [allowedHosts] allowlist.
///
/// The policy reads the host as written. It does not resolve names, so a public
/// name that points at a private address passes. A host written with characters
/// that browsers convert to ASCII, such as full-width digits, is rejected
/// unless both [allowLoopback] and [allowPrivateHosts] are set.
class const AdaptiveUriPolicy({
  /// Schemes permitted (compared case-insensitively).
  ///
  /// Include an empty string to permit relative URLs, which a browser resolves
  /// against the page that hosts a web app.
  final Set<String> allowedSchemes = const {'https', 'http'},

  /// Whether loopback hosts (`localhost`, `127.0.0.0/8`, `::1`, `0.0.0.0`) are
  /// permitted, including short, numeric, and IPv6-mapped forms.
  final bool allowLoopback = false,

  /// Whether private hosts are permitted: RFC 1918, link-local, carrier-grade
  /// NAT (`100.64.0.0/10`), and IPv6 unique local addresses.
  final bool allowPrivateHosts = false,

  /// When non-null, only these hosts (case-insensitive) are permitted.
  final Set<String>? allowedHosts,
}) {
  /// Creates a policy.
  ///
  /// By default only `https`/`http` are allowed and loopback/private hosts are
  /// rejected. Set [allowLoopback] / [allowPrivateHosts] for dev scenarios, add
  /// schemes to [allowedSchemes] to permit protocols like `mailto`/`tel`, or
  /// pass [allowedHosts] to restrict to an explicit host allowlist.
  this;

  /// Default production policy: `https`/`http` only, no private networks.
  static const standard = AdaptiveUriPolicy();

  /// Relaxed policy for local widget tests and dev servers (permits loopback
  /// and private hosts). Do not use in production.
  static const development = AdaptiveUriPolicy(
    allowLoopback: true,
    allowPrivateHosts: true,
  );

  /// Validates [url] against this policy.
  ///
  /// Returns [AdaptiveUriAllowed] with the parsed URI on success, or
  /// [AdaptiveUriDenied] with a safe-to-log reason on rejection. Never throws.
  AdaptiveUriValidationResult validate(String url) {
    final trimmed = url.trim();
    if (trimmed.isEmpty) {
      return const AdaptiveUriDenied('URL is empty');
    }

    // Browsers drop tabs and line breaks anywhere in a URL, which can turn a
    // path into a host.
    if (trimmed.contains(RegExp(r'[\x00-\x1f]'))) {
      return const AdaptiveUriDenied('URL contains a control character');
    }

    Uri uri;
    try {
      uri = Uri.parse(trimmed);
    } on Object {
      return const AdaptiveUriDenied('URL is not parseable');
    }

    final scheme = uri.scheme.toLowerCase();
    if (!allowedSchemes.contains(scheme)) {
      return AdaptiveUriDenied('URL scheme "$scheme" is not allowed');
    }

    // `localhost.` is the same host as `localhost`.
    final host = uri.host.toLowerCase().replaceFirst(RegExp(r'\.$'), '');
    final isHttpOrHttps = scheme == 'http' || scheme == 'https';
    if (isHttpOrHttps && host.isEmpty) {
      return const AdaptiveUriDenied('URL host is missing');
    }

    // Browsers read a host after any number of slashes, Dart only after two.
    if (host.isEmpty && trimmed.startsWith(RegExp(r'[/\\]{2}'))) {
      return const AdaptiveUriDenied('URL host is missing');
    }

    if (host.isNotEmpty) {
      if (allowedHosts != null && !allowedHosts!.contains(host)) {
        return AdaptiveUriDenied('Host "$host" is not in the allowlist');
      }

      final scope = classifyHost(host);
      if (scope == HostScope.lookAlike &&
          !(allowLoopback && allowPrivateHosts)) {
        return const AdaptiveUriDenied(
          'Host contains look-alike characters; blocked',
        );
      }

      if (!allowLoopback && scope == HostScope.loopback) {
        return const AdaptiveUriDenied('Host is a loopback address; blocked');
      }

      if (!allowPrivateHosts && scope == HostScope.private) {
        return const AdaptiveUriDenied(
          'Host is a private network address; blocked',
        );
      }
    }

    return AdaptiveUriAllowed(uri);
  }
}
