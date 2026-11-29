/// The phone's outbox for "Correct stock here" requests and their photos.
///
/// A request can be made without signal: it is saved here (encrypted, per
/// user: `inventory_corr_outbox_v1:<userId>`) with its photos kept in an
/// app-owned folder, and sent when the connection returns, with the SAME
/// client_uuid every time so the server records it once
/// (`inv_entry_correction_request` replays a known client_uuid).
///
/// Same guarantees as the physical inventory outbox
/// (`physical_capture_outbox.dart`), in a smaller shape:
/// * every write is one locked read-modify-write that re-reads the slot, and
///   goes through `updateValue`, which refuses when the read failed;
/// * a request is removed ONLY after the server confirmed it; a refusal is
///   kept with its reason ([PendingStockCorrection.lastError]) for the person
///   to see and dismiss, never silently dropped;
/// * a photo already uploaded is not uploaded again (its storage path is
///   deterministic, and an object already there counts as uploaded).
library;

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/foundation.dart' show immutable;
import 'package:path_provider/path_provider.dart';
import 'package:tyre_pulse/core/storage/secure_key_value_store.dart';
import 'package:tyre_pulse/features/inventory/data/entry_correction_repository.dart';
import 'package:tyre_pulse/features/inventory/data/outbox_lock.dart';
import 'package:tyre_pulse/features/inventory/data/physical_capture_outbox.dart'
    show PhotoBytes, PhotoMissing, PhotoRead, PhotoReadError;
import 'package:tyre_pulse/features/inventory/domain/stock_correction.dart';

/// One request waiting on this phone.
@immutable
final class PendingStockCorrection {
  const PendingStockCorrection({
    required this.clientUuid,
    required this.userId,
    required this.draft,
    required this.subject,
    required this.localPhotos,
    required this.createdAt,
    this.uploaded = const <int>{},
    this.lastError,
  });

  factory PendingStockCorrection.fromJson(Map<String, Object?> j) =>
      PendingStockCorrection(
        clientUuid: '${j['client_uuid']}',
        userId: '${j['user_id']}',
        draft: StockCorrectionDraft.fromJson(
          Map<String, Object?>.from(j['draft']! as Map),
        ),
        subject: '${j['subject'] ?? ''}',
        localPhotos: <String>[
          for (final Object? p in (j['photos'] as List?) ?? const <Object?>[])
            '$p',
        ],
        uploaded: <int>{
          for (final Object? i in (j['uploaded'] as List?) ?? const <Object?>[])
            if (i is int) i,
        },
        createdAt: DateTime.tryParse('${j['created_at']}') ?? DateTime.now(),
        lastError: j['last_error'] as String?,
      );

  final String clientUuid;
  final String userId;
  final StockCorrectionDraft draft;

  /// What the person corrected (item and location), for the pending list.
  final String subject;

  /// Photo files on this phone, in order (photo n = index n-1).
  final List<String> localPhotos;

  /// Indexes of photos the server already holds.
  final Set<int> uploaded;
  final DateTime createdAt;

  /// A copy key when the server refused it (the person must act).
  final String? lastError;

  bool get refused => lastError != null;

  PendingStockCorrection copyWith({
    Set<int>? uploaded,
    String? lastError,
    bool clearError = false,
  }) =>
      PendingStockCorrection(
        clientUuid: clientUuid,
        userId: userId,
        draft: draft,
        subject: subject,
        localPhotos: localPhotos,
        createdAt: createdAt,
        uploaded: uploaded ?? this.uploaded,
        lastError: clearError ? null : (lastError ?? this.lastError),
      );

  Map<String, Object?> toJson() => <String, Object?>{
        'client_uuid': clientUuid,
        'user_id': userId,
        'draft': draft.toJson(),
        'subject': subject,
        'photos': localPhotos,
        'uploaded': uploaded.toList()..sort(),
        'created_at': createdAt.toIso8601String(),
        if (lastError != null) 'last_error': lastError,
      };
}

/// What one flush did.
@immutable
final class StockCorrectionFlushResult {
  const StockCorrectionFlushResult({
    required this.sent,
    required this.remaining,
    required this.refused,
    required this.stoppedOffline,
  });

  final int sent;
  final int remaining;
  final int refused;
  final bool stoppedOffline;
}

final class StockCorrectionOutbox {
  StockCorrectionOutbox(
    this._store, {
    required Future<PhotoRead> Function(String path) readBytes,
    Future<void> Function(String path)? deleteFile,
    OutboxLock? lock,
  })  : _readBytes = readBytes,
        _deleteFile = deleteFile,
        _lock = lock ?? IsolateOutboxLock();

  final SecureKeyValueStore _store;
  final Future<PhotoRead> Function(String path) _readBytes;
  final Future<void> Function(String path)? _deleteFile;
  final OutboxLock _lock;
  bool _flushing = false;

  final StreamController<void> _changes = StreamController<void>.broadcast();
  Stream<void> get changes => _changes.stream;

  static String slotFor(String userId) => 'inventory_corr_outbox_v1:$userId';

  /// Every request still waiting for [userId]. Throws [StorageReadFailure]
  /// when the store could not be read.
  Future<List<PendingStockCorrection>> pending(String userId) async {
    final read = await _store.read(slotFor(userId));
    if (read.failed) {
      throw StorageReadFailure(key: slotFor(userId), status: read.status);
    }
    return _decode(read.value, userId);
  }

  List<PendingStockCorrection> _decode(String? raw, String userId) {
    if (raw == null || raw.isEmpty) return <PendingStockCorrection>[];
    final Object? v = jsonDecode(raw);
    if (v is! List) return <PendingStockCorrection>[];
    return <PendingStockCorrection>[
      for (final Object? e in v)
        if (e is Map)
          PendingStockCorrection.fromJson(Map<String, Object?>.from(e)),
    ].where((PendingStockCorrection p) => p.userId == userId).toList();
  }

  Future<void> _mutate(
    String userId,
    List<PendingStockCorrection> Function(List<PendingStockCorrection> current)
        change,
  ) =>
      _lock
          .run(
        () => _store.updateValue(slotFor(userId), (String? raw) {
          final List<PendingStockCorrection> next =
              change(_decode(raw, userId));
          return next.isEmpty
              ? null
              : jsonEncode(<Object?>[
                  for (final PendingStockCorrection p in next) p.toJson(),
                ]);
        }),
      )
          .whenComplete(() {
        if (!_changes.isClosed) _changes.add(null);
      });

  /// Saves [request]; the same client_uuid is never stored twice.
  Future<void> add(PendingStockCorrection request) =>
      _mutate(request.userId, (List<PendingStockCorrection> all) {
        if (all.any(
          (PendingStockCorrection c) => c.clientUuid == request.clientUuid,
        )) {
          return all;
        }
        return <PendingStockCorrection>[...all, request];
      });

  Future<void> _patch(
    String userId,
    String clientUuid,
    PendingStockCorrection Function(PendingStockCorrection c) change,
  ) =>
      _mutate(
        userId,
        (List<PendingStockCorrection> all) => <PendingStockCorrection>[
          for (final PendingStockCorrection c in all)
            if (c.clientUuid == clientUuid) change(c) else c,
        ],
      );

  Future<void> _remove(String userId, String clientUuid) => _mutate(
        userId,
        (List<PendingStockCorrection> all) => <PendingStockCorrection>[
          for (final PendingStockCorrection c in all)
            if (c.clientUuid != clientUuid) c,
        ],
      );

  /// Removes a request the server refused, once the person has read why.
  /// Its photos stay on the phone only until then. Returns true when removed.
  Future<bool> dismissRefused(String userId, String clientUuid) async {
    bool removed = false;
    PendingStockCorrection? gone;
    await _mutate(userId, (List<PendingStockCorrection> all) {
      final List<PendingStockCorrection> keep = <PendingStockCorrection>[];
      for (final PendingStockCorrection c in all) {
        if (c.clientUuid == clientUuid && c.refused) {
          gone = c;
          removed = true;
        } else {
          keep.add(c);
        }
      }
      return keep;
    });
    if (gone != null) await _discardPhotos(gone!);
    return removed;
  }

  Future<void> _discardPhotos(PendingStockCorrection c) async {
    final Future<void> Function(String)? del = _deleteFile;
    if (del == null) return;
    for (final String p in c.localPhotos) {
      try {
        await del(p);
      } on Object {
        // A leftover file is harmless.
      }
    }
  }

  /// Sends every waiting request of [userId]: photos first, then the
  /// request. Stops at the first connectivity failure (the rest wait).
  Future<StockCorrectionFlushResult> flush({
    required String userId,
    required String orgId,
    required EntryCorrectionRepository repository,
  }) async {
    if (_flushing) {
      final List<PendingStockCorrection> all = await pending(userId);
      return StockCorrectionFlushResult(
        sent: 0,
        remaining: all.length,
        refused: all.where((PendingStockCorrection c) => c.refused).length,
        stoppedOffline: false,
      );
    }
    _flushing = true;
    int sent = 0;
    bool offline = false;
    try {
      final List<PendingStockCorrection> all = await pending(userId);
      for (final PendingStockCorrection c in all) {
        if (c.refused) continue;
        final _Step step = await _sendOne(c, orgId, repository);
        if (step == _Step.sent) {
          sent++;
        } else if (step == _Step.offline) {
          offline = true;
          break;
        }
      }
      final List<PendingStockCorrection> left = await pending(userId);
      return StockCorrectionFlushResult(
        sent: sent,
        remaining: left.length,
        refused: left.where((PendingStockCorrection c) => c.refused).length,
        stoppedOffline: offline,
      );
    } finally {
      _flushing = false;
    }
  }

  Future<_Step> _sendOne(
    PendingStockCorrection c,
    String orgId,
    EntryCorrectionRepository repository,
  ) async {
    final Set<int> uploaded = <int>{...c.uploaded};
    for (int i = 0; i < c.localPhotos.length; i++) {
      if (uploaded.contains(i)) continue;
      final PhotoRead read = await _readBytes(c.localPhotos[i]);
      if (read is PhotoMissing) {
        await _patch(
          c.userId,
          c.clientUuid,
          (PendingStockCorrection x) => x.copyWith(lastError: 'corr_photoLost'),
        );
        return _Step.refused;
      }
      if (read is PhotoReadError) return _Step.waiting;
      final Uint8List bytes = (read as PhotoBytes).bytes;
      try {
        await repository.uploadPhoto(
          stockCorrectionPhotoPath(orgId, c.clientUuid, i + 1),
          bytes,
        );
      } on Object catch (e) {
        if (entryCorrectionIsRetryable(e)) return _Step.offline;
        return _Step.waiting;
      }
      uploaded.add(i);
      await _patch(
        c.userId,
        c.clientUuid,
        (PendingStockCorrection x) => x.copyWith(uploaded: <int>{...uploaded}),
      );
    }
    final List<String> paths = <String>[
      for (int i = 0; i < c.localPhotos.length; i++)
        stockCorrectionPhotoPath(orgId, c.clientUuid, i + 1),
    ];
    try {
      await repository.request(c.draft.toPayload(c.clientUuid, paths));
    } on Object catch (e) {
      if (entryCorrectionIsRetryable(e)) return _Step.offline;
      final String key = entryCorrectionFailureKey(e);
      await _patch(
        c.userId,
        c.clientUuid,
        (PendingStockCorrection x) => x.copyWith(lastError: key),
      );
      return _Step.refused;
    }
    await _remove(c.userId, c.clientUuid);
    await _discardPhotos(c);
    return _Step.sent;
  }
}

enum _Step { sent, offline, refused, waiting }

/// The one lock file every isolate on this device uses for this outbox.
final OutboxLock stockCorrectionOutboxDeviceLock = FileOutboxLock(() async {
  final Directory dir = await getApplicationSupportDirectory();
  return '${dir.path}${Platform.pathSeparator}inventory_corr_outbox.lock';
});

/// Copies a picked correction photo into an app-owned folder so it survives
/// until the request is sent (the picker's cache can be cleared by the OS).
Future<String> keepCorrectionPhotoOnPhone(
  String pickedPath,
  String clientUuid,
  int n,
) async {
  final Directory base = await getApplicationDocumentsDirectory();
  final Directory folder = Directory(
    '${base.path}${Platform.pathSeparator}inventory_corrections',
  );
  await folder.create(recursive: true);
  final String safe = clientUuid.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
  final File target = File(
    '${folder.path}${Platform.pathSeparator}${safe}_${n}_'
    '${DateTime.now().millisecondsSinceEpoch}.jpg',
  );
  await File(pickedPath).copy(target.path);
  return target.path;
}
