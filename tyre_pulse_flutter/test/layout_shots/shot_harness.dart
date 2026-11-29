// Shared harness for layout review screenshots. Not a golden: nothing is
// compared. Runs only when asked, because it needs a host font:
//
//   TP_LAYOUT_SHOTS=/abs/out/dir flutter test test/layout_shots
//
// ignore_for_file: only_throw_errors
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';

final String? shotsOut = Platform.environment['TP_LAYOUT_SHOTS'];

/// `before` / `after`, written into the file name.
final String shotsPhase = Platform.environment['TP_LAYOUT_PHASE'] ?? 'after';

String? _textFont() {
  final String? env = Platform.environment['TP_SCREENSHOT_FONT'];
  if (env != null && File(env).existsSync()) return env;
  const String mac = '/System/Library/Fonts/Supplemental/Arial Unicode.ttf';
  return File(mac).existsSync() ? mac : null;
}

bool get shotsEnabled =>
    shotsOut != null && shotsOut!.isNotEmpty && _textFont() != null;

Future<void> _load(String family, String path) async {
  final ByteData bytes =
      ByteData.view(Uint8List.fromList(File(path).readAsBytesSync()).buffer);
  await (FontLoader(family)..addFont(Future<ByteData>.value(bytes))).load();
}

/// Call from `setUpAll`.
Future<void> loadShotFonts() async {
  if (!shotsEnabled) return;
  TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
    ..setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity'),
      (MethodCall call) async => <String>['wifi'],
    )
    ..setMockMethodCallHandler(
      const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
      (MethodCall call) async => null,
    );
  final String root = Platform.environment['FLUTTER_ROOT'] ?? '';
  await _load('Roboto', _textFont()!);
  await _load(
    'MaterialIcons',
    '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  );
}

const List<(String, Brightness, Locale)> shotVariants =
    <(String, Brightness, Locale)>[
  ('en_light', Brightness.light, Locale('en')),
  ('ar_dark', Brightness.dark, Locale('ar')),
];

/// Pumps [home] at phone size, settles, and writes `<name>_<variant>.png`.
Future<void> shoot(
  WidgetTester tester, {
  required String name,
  required List<Override> overrides,
  required Widget Function() home,
  Size size = const Size(390, 844),
  Future<void> Function(WidgetTester tester)? interact,
}) async {
  for (final (String tag, Brightness b, Locale l) in shotVariants) {
    tester.view.physicalSize = size * 2;
    tester.view.devicePixelRatio = 2;
    final GlobalKey shot = GlobalKey();
    await tester.pumpWidget(
      RepaintBoundary(
        key: shot,
        child: ProviderScope(
          key: UniqueKey(),
          overrides: overrides,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: l,
            theme: b == Brightness.dark ? TpTheme.dark : TpTheme.light,
            localizationsDelegates: TpLocalizations.delegates,
            supportedLocales: TpLocalizations.supportedLocales,
            home: home(),
          ),
        ),
      ),
    );
    await settleShot(tester);
    if (interact != null) {
      await interact(tester);
      await settleShot(tester);
    }
    final RenderRepaintBoundary boundary =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final ui.Image image = await boundary.toImage(pixelRatio: 2);
      final ByteData? png =
          await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(shotsOut!).createSync(recursive: true);
      File('$shotsOut/${name}_${shotsPhase}_$tag.png')
          .writeAsBytesSync(png!.buffer.asUint8List());
    });
  }
  tester.view.reset();
}

Future<void> settleShot(WidgetTester tester) async {
  for (int i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 120)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
