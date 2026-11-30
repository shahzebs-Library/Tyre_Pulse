import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/features/handover/presentation/widgets/handover_wizard_parts.dart';

Widget _host(double width, List<(int, String, IconData?)> options) {
  return MaterialApp(
    theme: TpTheme.light,
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: HandoverChoice<int>(
            value: 0,
            options: options,
            onChanged: (_) {},
          ),
        ),
      ),
    ),
  );
}

/// Every option label is drawn in full: no paragraph was cut short.
void _expectNoLabelCut(WidgetTester tester, List<String> labels) {
  for (final String label in labels) {
    final RenderParagraph p = tester.renderObject<RenderParagraph>(
      find.text(label),
    );
    expect(p.didExceedMaxLines, isFalse, reason: '"$label" was cut');
  }
}

void main() {
  const List<(int, String, IconData?)> conditions = <(int, String, IconData?)>[
    (0, 'Excellent', null),
    (1, 'Good', null),
    (2, 'Fair', null),
    (3, 'Poor', null),
  ];
  const List<(int, String, IconData?)> decisions = <(int, String, IconData?)>[
    (0, 'Accept', Icons.check),
    (1, 'Accept with notes', Icons.edit_note),
    (2, 'Refuse', Icons.block),
  ];

  for (final double width in <double>[320, 358]) {
    testWidgets('condition labels are never cut at $width dp', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(width, conditions));
      _expectNoLabelCut(tester, <String>['Excellent', 'Good', 'Fair', 'Poor']);
    });

    testWidgets('receiver decisions are never cut at $width dp', (
      WidgetTester tester,
    ) async {
      await tester.pumpWidget(_host(width, decisions));
      _expectNoLabelCut(
        tester,
        <String>['Accept', 'Accept with notes', 'Refuse'],
      );
    });
  }

  testWidgets('options share one row when the screen is wide enough', (
    WidgetTester tester,
  ) async {
    await tester.pumpWidget(_host(700, conditions));
    final double y = tester.getTopLeft(find.text('Excellent')).dy;
    expect(tester.getTopLeft(find.text('Poor')).dy, y);
  });

  testWidgets('tapping a wrapped option still reports it', (
    WidgetTester tester,
  ) async {
    int? picked;
    await tester.pumpWidget(
      MaterialApp(
        theme: TpTheme.light,
        home: Scaffold(
          body: SizedBox(
            width: 320,
            child: HandoverChoice<int>(
              value: null,
              options: decisions,
              onChanged: (int v) => picked = v,
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Accept with notes'));
    expect(picked, 1);
  });
}
