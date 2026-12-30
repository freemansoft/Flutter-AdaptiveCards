import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_policy.dart';
import 'package:flutter_adaptive_cards_fs/src/security/adaptive_uri_validation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const policy = AdaptiveUriPolicy.standard;

  group('AdaptiveUriPolicy.standard', () {
    test('allows https public host', () {
      final result = policy.validate('https://example.com/path');
      expect(result, isA<AdaptiveUriAllowed>());
      expect((result as AdaptiveUriAllowed).uri.host, 'example.com');
    });

    test('denies javascript scheme', () {
      final result = policy.validate('javascript:alert(1)');
      expect(result, isA<AdaptiveUriDenied>());
      expect((result as AdaptiveUriDenied).reason, contains('scheme'));
    });

    test('denies file scheme', () {
      final result = policy.validate('file:///etc/passwd');
      expect(result, isA<AdaptiveUriDenied>());
    });

    test('denies loopback when disabled', () {
      final result = policy.validate('http://127.0.0.1/admin');
      expect(result, isA<AdaptiveUriDenied>());
      expect((result as AdaptiveUriDenied).reason, contains('loopback'));
    });

    test('denies RFC1918 private IPv4', () {
      final result = policy.validate('http://192.168.1.1/internal');
      expect(result, isA<AdaptiveUriDenied>());
      expect((result as AdaptiveUriDenied).reason, contains('private'));
    });

    test('denies empty url', () {
      final result = policy.validate('');
      expect(result, isA<AdaptiveUriDenied>());
    });

    test('permits loopback when policy allows', () {
      const devPolicy = AdaptiveUriPolicy(
        allowedSchemes: {'http', 'https'},
        allowLoopback: true,
        allowPrivateHosts: true,
      );
      final result = devPolicy.validate('http://127.0.0.1:8080');
      expect(result, isA<AdaptiveUriAllowed>());
    });

    test('permits mailto and tel schemes when added to allowedSchemes', () {
      const customPolicy = AdaptiveUriPolicy(
        allowedSchemes: {'https', 'http', 'mailto', 'tel'},
      );
      final mailtoResult = customPolicy.validate('mailto:someone@example.com');
      expect(mailtoResult, isA<AdaptiveUriAllowed>());

      final telResult = customPolicy.validate('tel:123-456-7890');
      expect(telResult, isA<AdaptiveUriAllowed>());
    });

    test('permits relative URLs when allowedSchemes has an empty string', () {
      const relative = AdaptiveUriPolicy(allowedSchemes: {'https', ''});
      expect(policy.validate('/images/a.png'), isA<AdaptiveUriDenied>());
      expect(relative.validate('/images/a.png'), isA<AdaptiveUriAllowed>());
      expect(
        relative.validate('//192.168.1.1/a.png'),
        isA<AdaptiveUriDenied>(),
      );
    });

    test('denies mailto when not in allowedSchemes', () {
      const policy = AdaptiveUriPolicy.standard;
      final result = policy.validate('mailto:someone@example.com');
      expect(result, isA<AdaptiveUriDenied>());
      expect((result as AdaptiveUriDenied).reason, contains('scheme'));
    });
  });

  group('literal addresses in other notations', () {
    const loopback = [
      'localhost.',
      'LOCALHOST',
      'app.localhost',
      '127.0.0.1.',
      '0.0.0.0',
      '127.1',
      '2130706433',
      '0x7f000001',
      '0x7f.0.0.1',
      '0177.0.0.1',
      '[::]',
      '[0:0:0:0:0:0:0:1]',
      '[::ffff:127.0.0.1]',
      '[::ffff:7f00:1]',
      '[64:ff9b::7f00:1]',
    ];
    const private = [
      '10.1',
      '3232235777', // 192.168.1.1
      '192.168.1.1.',
      '100.64.0.1',
      '[fd00::1]',
      '[fe80::1]',
      '[::ffff:192.168.1.1]',
    ];

    for (final host in loopback) {
      test('denies $host as loopback', () {
        final url = 'http://$host/a.png';
        expect(
          policy.validate(url),
          isA<AdaptiveUriDenied>().having(
            (denied) => denied.reason,
            'reason',
            contains('loopback'),
          ),
        );
        expect(
          const AdaptiveUriPolicy(allowLoopback: true).validate(url),
          isA<AdaptiveUriAllowed>(),
        );
      });
    }

    for (final host in private) {
      test('denies $host as private', () {
        final url = 'http://$host/a.png';
        expect(
          policy.validate(url),
          isA<AdaptiveUriDenied>().having(
            (denied) => denied.reason,
            'reason',
            contains('private'),
          ),
        );
        expect(
          const AdaptiveUriPolicy(allowPrivateHosts: true).validate(url),
          isA<AdaptiveUriAllowed>(),
        );
      });
    }

    for (final host in [
      '8.8.8.8',
      '100.128.0.1',
      '172.32.0.1',
      '[2606:4700::1111]',
      'example.com.',
      '127.example.com',
      'localhost.example.com',
      '10.0.0.1.example.com',
      'fd00.example.com',
    ]) {
      test('allows the public host $host', () {
        expect(
          policy.validate('https://$host/a.png'),
          isA<AdaptiveUriAllowed>(),
        );
      });
    }

    test('matches allowedHosts with or without a trailing dot', () {
      const listed = AdaptiveUriPolicy(allowedHosts: {'example.com'});
      expect(
        listed.validate('https://example.com./a.png'),
        isA<AdaptiveUriAllowed>(),
      );
    });
  });

  group('URLs that a browser rewrites', () {
    const relative = AdaptiveUriPolicy(allowedSchemes: {'https', 'http', ''});

    // Each of these reaches 127.0.0.1 or localhost in a browser.
    for (final (name, url) in [
      ('full-width digits', 'http://\uff11\uff12\uff17.0.0.1/a.png'),
      ('percent-encoded', 'http://%EF%BC%91%EF%BC%92%EF%BC%97.0.0.1/a.png'),
      ('circled digits', 'http://\u2460\u2461\u2466.0.0.1/a.png'),
      ('mathematical digits', 'http://\u{1d7cf}\u{1d7d0}\u{1d7d5}.0.0.1/a.png'),
      ('ideographic full stops', 'http://127\u30020\u30020\u30021/a.png'),
      ('a soft hyphen', 'http://127.0.0.1\u00ad/a.png'),
      ('a circled letter', 'http://\u24dbocalhost/a.png'),
      ('a long s', 'http://localho\u017ft/a.png'),
    ]) {
      test('denies a host written with $name', () {
        expect(
          policy.validate(url),
          isA<AdaptiveUriDenied>().having(
            (denied) => denied.reason,
            'reason',
            contains('look-alike'),
          ),
        );
        expect(
          const AdaptiveUriPolicy(allowLoopback: true).validate(url),
          isA<AdaptiveUriDenied>(),
        );
        expect(
          AdaptiveUriPolicy.development.validate(url),
          isA<AdaptiveUriAllowed>(),
        );
      });
    }

    for (final host in [
      'b\u00fccher.example',
      '\u4f8b\u3048.jp',
      '\u043f\u0440\u0438\u043c\u0435\u0440.\u0440\u0444',
      'x.verm\u00f6gensberater',
      '\u2603.example',
    ]) {
      test('allows the international host $host', () {
        expect(
          policy.validate('https://$host/a.png'),
          isA<AdaptiveUriAllowed>(),
        );
      });
    }

    for (final url in [
      'http://127\t.0.0.1/a.png',
      'http://127\n.0.0.1/a.png',
      '/\t/127.0.0.1/a.png',
      '\u0001//127.0.0.1/a.png',
    ]) {
      test('denies control characters in ${Uri.encodeFull(url)}', () {
        expect(policy.validate(url), isA<AdaptiveUriDenied>());
        expect(relative.validate(url), isA<AdaptiveUriDenied>());
      });
    }

    for (final url in [
      '///127.0.0.1/a.png',
      '////127.0.0.1/a.png',
      r'/\/127.0.0.1/a.png',
      r'\\\127.0.0.1/a.png',
    ]) {
      test('does not treat $url as relative', () {
        expect(relative.validate(url), isA<AdaptiveUriDenied>());
      });
    }

    test('allows relative paths that stay on the page host', () {
      for (final url in ['/a.png', 'a//b.png', './a.png', '../a.png?x=//y']) {
        expect(relative.validate(url), isA<AdaptiveUriAllowed>(), reason: url);
      }
    });
  });
}
