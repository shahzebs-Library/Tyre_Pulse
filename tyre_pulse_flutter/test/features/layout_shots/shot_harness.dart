// Shared review-screenshot harness for the layout pass (not a golden:
// nothing is compared). A screen is rendered at 360x800, English light and
// Arabic dark, and written as a PNG to TP_LAYOUT_SHOTS, named
// `<screen>_<TP_SHOT_PHASE>_<en_light|ar_dark>.png` (phase defaults to
// `after`). Skipped unless TP_LAYOUT_SHOTS is set, because it needs real
// host fonts:
//
//   TP_LAYOUT_SHOTS=/abs/out TP_SHOT_PHASE=before flutter test \
//     test/features/<feature>/<feature>_layout_shots_test.dart
//
// Text font: macOS "Arial Unicode" (Latin + Arabic) or TP_SCREENSHOT_FONT,
// registered as Roboto; Material Icons from the Flutter SDK.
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

String? _textFont() {
  final String? env = Platform.environment['TP_SCREENSHOT_FONT'];
  if (env != null && File(env).existsSync()) return env;
  const String mac = '/System/Library/Fonts/Supplemental/Arial Unicode.ttf';
  return File(mac).existsSync() ? mac : null;
}

/// Output folder, or null when screenshots are not asked for.
String? get layoutShotsDir {
  final String? out = Platform.environment['TP_LAYOUT_SHOTS'];
  return (out == null || out.isEmpty || _textFont() == null) ? null : out;
}

/// True when the screenshot tests should run.
bool get layoutShotsEnabled => layoutShotsDir != null;

String get _phase {
  final String? p = Platform.environment['TP_SHOT_PHASE'];
  return (p == null || p.isEmpty) ? 'after' : p;
}

Future<void> _load(String family, String path) async {
  final ByteData bytes =
      ByteData.view(Uint8List.fromList(File(path).readAsBytesSync()).buffer);
  await (FontLoader(family)..addFont(Future<ByteData>.value(bytes))).load();
}

/// Registers the host fonts and fakes connectivity as online. Call from
/// `setUpAll`.
Future<void> loadLayoutShotFonts() async {
  if (!layoutShotsEnabled) return;
  final TestDefaultBinaryMessenger messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  messenger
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

/// The two variants every screen is rendered in.
const List<(String, Brightness, Locale)> layoutShotVariants =
    <(String, Brightness, Locale)>[
  ('en_light', Brightness.light, Locale('en')),
  ('ar_dark', Brightness.dark, Locale('ar')),
];

/// Sizes the test view as a phone (360x800, 1x).
void layoutShotPhone(WidgetTester tester, {double height = 800}) {
  tester.view
    ..physicalSize = Size(360, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Wraps [home] in a themed, localised app inside a repaint boundary.
Widget layoutShotApp({
  required GlobalKey shot,
  required List<Override> overrides,
  required Brightness brightness,
  required Locale locale,
  required Widget home,
}) =>
    RepaintBoundary(
      key: shot,
      child: ProviderScope(
        overrides: overrides,
        child: MaterialApp(
          debugShowCheckedModeBanner: false,
          locale: locale,
          theme: brightness == Brightness.dark ? TpTheme.dark : TpTheme.light,
          localizationsDelegates: TpLocalizations.delegates,
          supportedLocales: TpLocalizations.supportedLocales,
          home: home,
        ),
      ),
    );

/// Lets async providers resolve and animations finish.
Future<void> layoutShotSettle(WidgetTester tester) async {
  for (int i = 0; i < 6; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 60)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}

/// Writes the boundary [shot] as `<name>_<phase>_<tag>.png`.
Future<void> layoutShotSave(
  WidgetTester tester,
  GlobalKey shot,
  String name,
  String tag,
) async {
  final RenderRepaintBoundary b =
      shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
  await tester.runAsync(() async {
    final ui.Image image = await b.toImage(pixelRatio: 2);
    final ByteData? png =
        await image.toByteData(format: ui.ImageByteFormat.png);
    Directory(layoutShotsDir!).createSync(recursive: true);
    File('${layoutShotsDir!}/${name}_${_phase}_$tag.png')
        .writeAsBytesSync(png!.buffer.asUint8List());
  });
}

/// Registers one screenshot test per variant for [name].
void layoutShot(
  String name, {
  required List<Override> Function() overrides,
  required Widget Function() home,
  double height = 800,
  Future<void> Function(WidgetTester tester)? before,
}) {
  for (final (String tag, Brightness b, Locale l) in layoutShotVariants) {
    testWidgets('$name $tag', skip: !layoutShotsEnabled,
        (WidgetTester tester) async {
      layoutShotPhone(tester, height: height);
      // flutter_test draws every shadow as a solid black outline unless this
      // is off; a phone draws a soft shadow. Restored before the test ends
      // (the framework checks it at the end of the test body).
      debugDisableShadows = false;
      try {
        final GlobalKey shot = GlobalKey();
        await tester.pumpWidget(
          layoutShotApp(
            shot: shot,
            overrides: overrides(),
            brightness: b,
            locale: l,
            home: home(),
          ),
        );
        await layoutShotSettle(tester);
        if (before != null) {
          await before(tester);
          await layoutShotSettle(tester);
        }
        await layoutShotSave(tester, shot, name, tag);
      } finally {
        debugDisableShadows = true;
      }
    });
  }
}
