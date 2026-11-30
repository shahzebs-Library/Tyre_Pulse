import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/design_system/tp_thumbnail_cache.dart';

void main() {
  Future<int?> widthFor(WidgetTester tester, double w, [double? h]) async {
    int? result;
    await tester.pumpWidget(
      MediaQuery(
        data: const MediaQueryData(devicePixelRatio: 3),
        child: Builder(
          builder: (BuildContext context) {
            result = tpThumbnailCacheWidth(context, w, h);
            return const SizedBox();
          },
        ),
      ),
    );
    return result;
  }

  testWidgets('a square tile covers a 16:9 landscape photo', (tester) async {
    final int? w = await widthFor(tester, 72);
    // Decoded height = w / (16/9) must still fill 72 * 3 physical px.
    expect(w! / (16 / 9), greaterThanOrEqualTo(72 * 3 - 1));
    // And a portrait photo is still covered on width.
    expect(w, greaterThanOrEqualTo(72 * 3));
  });

  testWidgets('a wide 120x90 tile stays covered', (tester) async {
    final int? w = await widthFor(tester, 120, 90);
    expect(w, greaterThanOrEqualTo(120 * 3));
    expect(w! / (16 / 9), greaterThanOrEqualTo(90 * 3 - 1));
  });

  testWidgets('an unbounded size decodes as before', (tester) async {
    expect(await widthFor(tester, double.infinity), isNull);
    expect(await widthFor(tester, 0), isNull);
  });
}
