/// Riverpod wiring for secure storage.
///
/// This is the only file in `core/storage` that imports Flutter or Riverpod.
/// Everything that decides HOW storage behaves - chunking, commit points,
/// retry, the meaning of an empty read - lives in `staged_secure_store.dart`
/// and `secure_slot_store_impl.dart`, both pure enough (or narrow enough) to
/// be reasoned about on their own. This file only assembles them.
library;

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show KeepAliveLink;
import 'package:tyre_pulse/core/network/supabase_client_provider.dart';
import 'package:tyre_pulse/core/storage/private_storage_reference_resolver.dart';
import 'package:tyre_pulse/core/storage/secure_key_value_store.dart';
import 'package:tyre_pulse/core/storage/secure_slot_store_impl.dart';
import 'package:tyre_pulse/core/storage/staged_secure_store.dart';

/// The application's encrypted key-value store: the session, the offline
/// queues, and captured work not yet reached the server.
///
/// Every consumer should depend on [SecureKeyValueStore], never on
/// [StagedSecureStore] or [FlutterSecureSlotStore] directly - that is what
/// keeps a test able to substitute a fake without touching this provider.
///
/// No override is required to use the app for real: this already builds the
/// genuine, durable implementation. A test that wants a fake overrides this
/// provider with one built over a controllable `SecureSlotStore` instead of
/// [FlutterSecureSlotStore].
final Provider<SecureKeyValueStore> secureStoreProvider =
    Provider<SecureKeyValueStore>(
  (ref) => StagedSecureStore(slots: FlutterSecureSlotStore()),
);

/// Authenticated, read-only resolution for private evidence references.
///
/// This never creates a public URL: Supabase mints a short-lived signed URL
/// after applying the signed-in user's Storage RLS policy.
final Provider<PrivateStorageReferenceResolver>
    privateStorageReferenceResolverProvider =
    Provider<PrivateStorageReferenceResolver>(
  (ref) => PrivateStorageReferenceResolver.supabase(
    ref.watch(supabaseClientProvider),
  ),
);

/// How long a minted photo link is kept, counted from the moment it was
/// minted (not from when the last screen showing it closed): one minute
/// short of the link's own lifetime, so a kept link is never handed out
/// after it has expired.
const Duration privateStorageImageUrlReuse =
    Duration(seconds: privateStorageSignedUrlTtlSeconds - 60);

/// A signed link for one private photo.
///
/// The link is kept for [privateStorageImageUrlReuse] once minted. Without
/// that, every reopen of a list - or a thumbnail scrolled away and back -
/// asked the server for a NEW link, and a new link is a new image to the
/// app's image cache, so the same photo was signed and downloaded again
/// each time. A failed signing is not kept: the next view asks again.
///
/// Signed links belong to the person who minted them: sign-out invalidates
/// the whole family (`afterSignOutProvider` in `main.dart`), so the next
/// account on the same phone never reuses them.
final privateStorageImageUrlProvider =
    FutureProvider.autoDispose.family<String, String>(
  (ref, reference) async {
    final PrivateStorageReferenceResolver resolver =
        ref.watch(privateStorageReferenceResolverProvider);
    final String url = await resolver.resolve(reference);
    final KeepAliveLink link = ref.keepAlive();
    final Timer expiry = Timer(privateStorageImageUrlReuse, link.close);
    ref.onDispose(expiry.cancel);
    return url;
  },
  retry: (int retryCount, Object error) => null,
);
