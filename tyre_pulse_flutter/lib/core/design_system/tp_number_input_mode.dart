/// How number fields take input: the in-app number pad, or the phone's own
/// keyboard. Two choices per device, remembered across restarts: one for
/// quantity and reading fields, and a separate one for item-code searches, so
/// switching in one never changes the other.
///
/// Same pattern as `tp_display_settings.dart` (theme and language): a
/// SYNCHRONOUS store interface, an in-memory default for tests, and a durable
/// `shared_preferences` store loaded once before `runApp` (`main.dart`), so
/// the first field already knows which input to use.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The two ways of typing a number.
enum TpNumberInputMode {
  /// The in-app number pad (the default).
  pad,

  /// The system numeric keyboard.
  keyboard;

  /// Null for a missing or unrecognised saved value.
  static TpNumberInputMode? decode(String? raw) {
    for (final TpNumberInputMode mode in values) {
      if (mode.name == raw) return mode;
    }
    return null;
  }
}

/// Whether the in-app number pad applies on this device at all.
///
/// The pad is for touch: phones and tablets. A desktop used with a mouse and
/// keyboard, natively or in a browser (Flutter reports the browser's own
/// operating system here), gets an ordinary text field, as on the web app.
/// On a phone or tablet a mouse also gets one: see [TpPointerUse].
bool get tpNumberPadAvailable => switch (defaultTargetPlatform) {
      TargetPlatform.android ||
      TargetPlatform.iOS ||
      TargetPlatform.fuchsia =>
        true,
      TargetPlatform.linux ||
      TargetPlatform.macOS ||
      TargetPlatform.windows =>
        false,
    };

/// Which kind of pointer was used last. A mouse or trackpad gets an ordinary
/// text field on every platform (an Android device in desktop mode, a tablet
/// with a mouse); a finger or a stylus brings the number pad back.
///
/// The reported platform alone cannot tell, so every pointer is watched.
abstract final class TpPointerUse {
  static final ValueNotifier<bool> _mouse = ValueNotifier<bool>(false);
  static bool _watching = false;
  static int _presses = 0;

  /// How many presses there have been, to tell whether one happened since.
  static int get presses => _presses;

  /// True while the pointer last used was a mouse or trackpad.
  static ValueListenable<bool> get mouse => _mouse;

  /// Starts watching, once. Called at start-up (so a click before the first
  /// number field counts) and by each field. Needs the widgets binding.
  static void ensureWatching() {
    if (_watching) return;
    _watching = true;
    GestureBinding.instance.pointerRouter.addGlobalRoute(_observe);
  }

  /// Forgets the last pointer, between tests.
  @visibleForTesting
  static void reset() => _mouse.value = false;

  static void _observe(PointerEvent event) {
    // Only use counts: a press, a hover or a trackpad gesture. A device that
    // is merely connected or removed does not.
    if (event is! PointerDownEvent &&
        event is! PointerHoverEvent &&
        event is! PointerPanZoomStartEvent) {
      return;
    }
    if (event is PointerDownEvent) _presses++;
    switch (event.kind) {
      case PointerDeviceKind.mouse || PointerDeviceKind.trackpad:
        _mouse.value = true;
      case PointerDeviceKind.touch ||
            PointerDeviceKind.stylus ||
            PointerDeviceKind.invertedStylus:
        _mouse.value = false;
      case PointerDeviceKind.unknown:
        break;
    }
  }
}

/// Reads and writes the chosen input mode.
abstract interface class TpNumberInputModeStore {
  /// The saved choice, or [TpNumberInputMode.pad] when none was made.
  TpNumberInputMode readMode();

  void writeMode(TpNumberInputMode mode);
}

/// The fallback store for tests. Holds the choice for this run and no longer.
class InMemoryNumberInputModeStore implements TpNumberInputModeStore {
  InMemoryNumberInputModeStore([this._mode = TpNumberInputMode.pad]);

  TpNumberInputMode _mode;

  @override
  TpNumberInputMode readMode() => _mode;

  @override
  void writeMode(TpNumberInputMode mode) => _mode = mode;
}

/// How a search box (or a typed code) uses the number pad.
enum TpSearchPad {
  /// Item and stock codes, mostly digits: on a phone or tablet the pad comes
  /// first, with a "Keyboard" button. The choice is remembered.
  code,

  /// Asset numbers, tyre serials and other mixed text: the ordinary keyboard
  /// comes first, with a small number-pad button. Opening the pad from there
  /// is a one-off and changes no saved choice.
  mixed,
}

/// Durable store on `shared_preferences`.
///
/// Storage is never allowed to break the app: an unreadable or slow read at
/// boot gives the number pad, and a failed write is reported through
/// [onWriteError] while the choice still applies for this run.
class SharedPreferencesNumberInputModeStore implements TpNumberInputModeStore {
  SharedPreferencesNumberInputModeStore._(
    this._preferences,
    this._key,
    this._mode,
    this._onWriteError,
  );

  /// Quantity and reading fields. The saved value is `pad` or `keyboard`.
  static const String modeKey = 'tp_number_input_mode';

  /// Item-code searches, remembered separately (same key as the web app).
  static const String searchModeKey = 'tp_search_input_mode';

  /// How long boot waits for storage before using the default.
  static const Duration loadTimeout = Duration(seconds: 2);

  /// Reads the saved choice once. Never throws.
  static Future<SharedPreferencesNumberInputModeStore> load({
    String key = modeKey,
    SharedPreferencesAsync? preferences,
    void Function(Object error, StackTrace stackTrace)? onWriteError,
    Duration timeout = loadTimeout,
  }) async {
    final SharedPreferencesAsync prefs =
        preferences ?? SharedPreferencesAsync();
    TpNumberInputMode? saved;
    try {
      saved = TpNumberInputMode.decode(
        await prefs.getString(key).timeout(timeout),
      );
    } on Object {
      // Unreadable storage must not stop the app opening; the default
      // (number pad) applies instead.
      saved = null;
    }
    return SharedPreferencesNumberInputModeStore._(
      prefs,
      key,
      saved ?? TpNumberInputMode.pad,
      onWriteError,
    );
  }

  final SharedPreferencesAsync _preferences;
  final String _key;
  final void Function(Object error, StackTrace stackTrace)? _onWriteError;
  TpNumberInputMode _mode;
  Future<void> _pendingWrite = Future<void>.value();

  /// Completes once every write issued so far has been attempted.
  Future<void> get flushed => _pendingWrite;

  @override
  TpNumberInputMode readMode() => _mode;

  @override
  void writeMode(TpNumberInputMode mode) {
    _mode = mode;
    _pendingWrite = _pendingWrite.then((_) async {
      try {
        await _preferences.setString(_key, mode.name);
      } on Object catch (error, stackTrace) {
        _onWriteError?.call(error, stackTrace);
      }
    });
  }
}

/// Overridden in the root `ProviderScope` with the durable store.
final Provider<TpNumberInputModeStore> numberInputModeStoreProvider =
    Provider<TpNumberInputModeStore>(
  (Ref ref) => InMemoryNumberInputModeStore(),
);

/// The active number input mode. Every number field watches this, so one
/// switch applies everywhere at once.
class TpNumberInputModeController extends Notifier<TpNumberInputMode> {
  @override
  TpNumberInputMode build() =>
      ref.read(numberInputModeStoreProvider).readMode();

  void setMode(TpNumberInputMode mode) {
    ref.read(numberInputModeStoreProvider).writeMode(mode);
    state = mode;
  }
}

final NotifierProvider<TpNumberInputModeController, TpNumberInputMode>
    numberInputModeProvider =
    NotifierProvider<TpNumberInputModeController, TpNumberInputMode>(
  TpNumberInputModeController.new,
);

/// Overridden in the root `ProviderScope` with the durable store.
final Provider<TpNumberInputModeStore> searchInputModeStoreProvider =
    Provider<TpNumberInputModeStore>(
  (Ref ref) => InMemoryNumberInputModeStore(),
);

/// The input mode of item-code searches.
class TpSearchInputModeController extends Notifier<TpNumberInputMode> {
  @override
  TpNumberInputMode build() =>
      ref.read(searchInputModeStoreProvider).readMode();

  void setMode(TpNumberInputMode mode) {
    ref.read(searchInputModeStoreProvider).writeMode(mode);
    state = mode;
  }
}

final NotifierProvider<TpSearchInputModeController, TpNumberInputMode>
    searchInputModeProvider =
    NotifierProvider<TpSearchInputModeController, TpNumberInputMode>(
  TpSearchInputModeController.new,
);
