import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/storage/private_storage_reference_resolver.dart';
import 'package:tyre_pulse/core/storage/storage_providers.dart';

void main() {
  const String reference = 'tp-storage://tyre-photos/org-a/wash/w1/before.jpg';

  test(
      'a minted photo link is reused after the screen closes, so reopening '
      'does not sign and download the same photo again', () async {
    int signed = 0;
    final ProviderContainer container = ProviderContainer(
      overrides: [
        privateStorageReferenceResolverProvider.overrideWithValue(
          PrivateStorageReferenceResolver(
            (String bucket, String path, int expiresIn) async =>
                'https://signed.test/$path?n=${++signed}',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    Future<String> open() async {
      final ProviderSubscription<AsyncValue<String>> view = container.listen(
        privateStorageImageUrlProvider(reference),
        (_, __) {},
      );
      final String url = await container
          .read(privateStorageImageUrlProvider(reference).future);
      view.close();
      // Let an autoDispose provider with no listeners be collected.
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return url;
    }

    final String first = await open();
    final String second = await open();

    expect(signed, 1);
    expect(second, first);
  });

  test('a failed signing is not kept: the next view asks again', () async {
    int attempts = 0;
    final ProviderContainer container = ProviderContainer(
      overrides: [
        privateStorageReferenceResolverProvider.overrideWithValue(
          PrivateStorageReferenceResolver(
            (String bucket, String path, int expiresIn) async {
              attempts++;
              throw StateError('offline');
            },
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    for (int i = 0; i < 2; i++) {
      final ProviderSubscription<AsyncValue<String>> view = container.listen(
        privateStorageImageUrlProvider(reference),
        (_, __) {},
      );
      await expectLater(
        container.read(privateStorageImageUrlProvider(reference).future),
        throwsA(anything),
      );
      view.close();
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }

    expect(attempts, 2);
  });

  test(
      'invalidating the family (as sign-out does) drops kept links, so '
      'the next person mints their own', () async {
    int signed = 0;
    final ProviderContainer container = ProviderContainer(
      overrides: [
        privateStorageReferenceResolverProvider.overrideWithValue(
          PrivateStorageReferenceResolver(
            (String bucket, String path, int expiresIn) async =>
                'https://signed.test/$path?n=${++signed}',
          ),
        ),
      ],
    );
    addTearDown(container.dispose);

    Future<String> open() async {
      final ProviderSubscription<AsyncValue<String>> view = container.listen(
        privateStorageImageUrlProvider(reference),
        (_, __) {},
      );
      final String url = await container
          .read(privateStorageImageUrlProvider(reference).future);
      view.close();
      await Future<void>.delayed(const Duration(milliseconds: 20));
      return url;
    }

    final String first = await open();
    container.invalidate(privateStorageImageUrlProvider);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    final String second = await open();

    expect(signed, 2);
    expect(second, isNot(first));
  });

  test('the reuse window ends before the link itself expires', () {
    expect(
      privateStorageImageUrlReuse.inSeconds,
      lessThan(privateStorageSignedUrlTtlSeconds),
    );
  });
}
