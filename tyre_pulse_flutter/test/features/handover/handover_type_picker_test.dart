import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/features/handover/domain/handover_inspection.dart';
import 'package:tyre_pulse/features/handover/domain/handover_payload.dart';
import 'package:tyre_pulse/features/handover/presentation/widgets/handover_type_picker.dart';

Widget _host(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
      locale: locale,
      supportedLocales: TpLocalizations.supportedLocales,
      localizationsDelegates: TpLocalizations.delegates,
      home: Scaffold(body: SingleChildScrollView(child: child)),
    );

void main() {
  testWidgets('offers the seven handover types and reports a pick',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(360, 1400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    HandoverType? picked;
    await tester.pumpWidget(
      _host(
        HandoverTypePicker(
          value: HandoverType.reassignment,
          onTypeChanged: (HandoverType t) => picked = t,
          onShiftChanged: (_) {},
        ),
      ),
    );
    for (final HandoverType t in HandoverType.offered) {
      expect(find.byKey(Key('handover.type.${t.key}')), findsOneWidget);
    }
    expect(find.byKey(const Key('handover.type.checkout')), findsNothing);
    expect(find.text('Site transfer'), findsOneWidget);
    // No shift choice unless it is a shift change.
    expect(find.byKey(const Key('handover.shift')), findsNothing);

    await tester.tap(find.byKey(const Key('handover.type.yard_out')));
    expect(picked, HandoverType.yardOut);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shift change shows the day and night chips',
      (WidgetTester tester) async {
    HandoverShift? shift;
    await tester.pumpWidget(
      _host(
        HandoverTypePicker(
          value: HandoverType.shiftChange,
          onTypeChanged: (_) {},
          onShiftChanged: (HandoverShift s) => shift = s,
        ),
      ),
    );
    expect(find.byKey(const Key('handover.shift')), findsOneWidget);
    await tester.tap(find.text('Night'));
    expect(shift, HandoverShift.night);
  });

  testWidgets('an old check-out draft keeps its type visible, in Arabic',
      (WidgetTester tester) async {
    await tester.pumpWidget(
      _host(
        HandoverTypePicker(
          value: HandoverType.checkout,
          onTypeChanged: (_) {},
          onShiftChanged: (_) {},
        ),
        locale: const Locale('ar'),
      ),
    );
    expect(find.byKey(const Key('handover.type.checkout')), findsOneWidget);
    expect(find.text('تبديل الوردية'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
