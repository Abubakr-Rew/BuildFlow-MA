import 'package:buildflow/core/config.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const publishable = 'sb_publishable_ACJWlzQHlZjBrEguHvfOxg_3BJgxAaH';

  BackendConfig parse({
    String backend = '',
    String url = '',
    String key = '',
    bool release = false,
  }) =>
      BackendConfig.parse(
        backend: backend,
        supabaseUrl: url,
        supabasePublishableKey: key,
        release: release,
      );

  group('BackendConfig.parse', () {
    test('unset BACKEND is fake in debug, profile and tests', () {
      expect(parse().backend, Backend.fake);
    });

    test('a release build without BACKEND fails instead of using fake', () {
      expect(
        () => parse(release: true),
        throwsA(isA<BackendConfigError>()),
      );
    });

    test('a release build may be an explicit demo', () {
      expect(parse(backend: 'fake', release: true).backend, Backend.fake);
    });

    test('supabase takes the URL and the publishable key', () {
      final config = parse(
        backend: 'supabase',
        url: ' http://127.0.0.1:54321 ',
        key: ' $publishable ',
        release: true,
      );
      expect(config.backend, Backend.supabase);
      expect(config.supabaseUrl, 'http://127.0.0.1:54321');
      expect(config.supabasePublishableKey, publishable);
    });

    test('supabase without a URL or a key fails in any build', () {
      for (final release in [false, true]) {
        expect(
          () => parse(backend: 'supabase', key: publishable, release: release),
          throwsA(isA<BackendConfigError>()),
        );
        expect(
          () => parse(
            backend: 'supabase',
            url: 'http://127.0.0.1:54321',
            release: release,
          ),
          throwsA(isA<BackendConfigError>()),
        );
      }
    });

    test('a secret key is refused, and the message does not repeat it', () {
      const secret = 'sb_secret_not-a-real-key';
      for (final release in [false, true]) {
        expect(
          () => parse(
            backend: 'supabase',
            url: 'https://example.supabase.co',
            key: secret,
            release: release,
          ),
          throwsA(
            isA<BackendConfigError>()
                .having((e) => e.message, 'message', contains('secret key'))
                .having((e) => e.message, 'message', isNot(contains(secret))),
          ),
        );
      }
    });

    test('a legacy anon JWT is refused', () {
      expect(
        () => parse(
          backend: 'supabase',
          url: 'http://127.0.0.1:54321',
          key: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJyb2xlIjoiYW5vbiJ9.x',
        ),
        throwsA(
          isA<BackendConfigError>()
              .having((e) => e.message, 'message', contains('publishable')),
        ),
      );
    });

    test('an unknown backend or a malformed URL fails', () {
      expect(() => parse(backend: 'api'), throwsA(isA<BackendConfigError>()));
      expect(
        () => parse(backend: 'supabase', url: '127.0.0.1', key: publishable),
        throwsA(isA<BackendConfigError>()),
      );
    });
  });
}
