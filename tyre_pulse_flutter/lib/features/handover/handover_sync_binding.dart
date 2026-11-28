/// Sends waiting handovers (and the photos of handovers already sent) from
/// anywhere in the app, not only while the handover list is open: on sign-in,
/// when the app returns to the foreground and when the network comes back.
/// Mounted once in `main.dart` next to `FleetVerificationSyncBinding`, whose
/// shape this copies.
library;

import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/handover/handover_providers.dart';

class HandoverSyncBinding extends ConsumerStatefulWidget {
  const HandoverSyncBinding({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<HandoverSyncBinding> createState() =>
      _HandoverSyncBindingState();
}

class _HandoverSyncBindingState extends ConsumerState<HandoverSyncBinding> {
  late final AppLifecycleListener _lifecycle;
  StreamSubscription<List<ConnectivityResult>>? _connectivity;
  bool _wasOffline = false;
  bool _flushing = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(_flush()));
    _connectivity = Connectivity().onConnectivityChanged.listen(
      (List<ConnectivityResult> results) {
        final bool online = results.any(
          (ConnectivityResult r) => r != ConnectivityResult.none,
        );
        if (online && _wasOffline) unawaited(_flush());
        _wasOffline = !online;
      },
    );
    ref.listenManual<String?>(
      workspaceContextProvider.select((ctx) => ctx?.userId),
      (String? previous, String? next) {
        if (next != null && next != previous) unawaited(_flush());
      },
      fireImmediately: true,
    );
  }

  Future<void> _flush() async {
    if (!mounted || _flushing) return;
    _flushing = true;
    try {
      final List<ConnectivityResult> net =
          await Connectivity().checkConnectivity();
      if (net.every((ConnectivityResult r) => r == ConnectivityResult.none)) {
        return; // Offline: the reconnect triggers the next flush.
      }
      if (ref.read(workspaceContextProvider)?.userId == null) return;
      final int pending =
          await ref.read(handoverSubmissionQueueProvider).pendingCount();
      if (pending == 0) return;
      await ref.read(handoverSyncEngineProvider).flushQueue();
      if (!mounted) return;
      ref
        ..invalidate(handoverPendingCountProvider)
        ..invalidate(handoverQueueSummaryProvider)
        ..invalidate(myHandoversProvider);
    } on Object {
      // Everything unsent stays on the phone; the handover list shows it.
    } finally {
      _flushing = false;
    }
  }

  @override
  void dispose() {
    unawaited(_connectivity?.cancel());
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
