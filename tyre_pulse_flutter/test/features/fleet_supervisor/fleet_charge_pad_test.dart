// A money amount typed on the in-app number pad on a small phone is the amount
// the charge sends.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/fleet_supervisor/fleet_supervisor_providers.dart';
import 'package:tyre_pulse/features/fleet_supervisor/presentation/issue_charge_screen.dart';

import 'fake_fleet_team_repository.dart';

void main() {
  testWidgets('the amount typed on the pad is what the charge sends', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 690)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final FakeFleetTeamRepository repo = FakeFleetTeamRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          numberInputModeStoreProvider
              .overrideWithValue(InMemoryNumberInputModeStore()),
          fleetTeamRepositoryProvider.overrideWithValue(repo),
          fleetPhotoPickerProvider.overrideWithValue(
            ({required bool camera}) async => '/tmp/photo.jpg',
          ),
        ],
        child: MaterialApp(
          theme: TpTheme.light,
          localizationsDelegates: TpLocalizations.delegates,
          supportedLocales: TpLocalizations.supportedLocales,
          home: IssueChargeScreen(
            driver: adil,
            mode: FleetIssueMode.charge,
            now: DateTime(2026, 11, 27, 12),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final Finder amount = find.descendant(
      of: find.byKey(IssueChargeKeys.amount).first,
      matching: find.byType(EditableText),
    );
    await tester.ensureVisible(amount);
    await tester.pumpAndSettle();
    await tester.tap(amount);
    await tester.pumpAndSettle();
    expect(find.byKey(TpNumberPadKeys.sheet), findsOneWidget);
    for (final Key key in <Key>[
      TpNumberPadKeys.digit(4),
      TpNumberPadKeys.digit(5),
      TpNumberPadKeys.digit(0),
      TpNumberPadKeys.decimal,
      TpNumberPadKeys.digit(5),
      TpNumberPadKeys.done,
    ]) {
      await tester.tap(find.byKey(key));
      await tester.pump();
    }
    await tester.pumpAndSettle();
    expect(find.byKey(TpNumberPadKeys.sheet), findsNothing);
    expect(find.text('450.5'), findsOneWidget);

    await tester.enterText(
      find.byKey(IssueChargeKeys.basis).first,
      'Sidewall cut after kerb strike at the plant gate',
    );
    await tester.scrollUntilVisible(
      find.byKey(IssueChargeKeys.camera),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(IssueChargeKeys.camera));
    await tester.pumpAndSettle();
    final Finder fault = find.byType(TpDropdown<String>).last;
    await tester.scrollUntilVisible(
      fault,
      -200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(fault);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Driver fault').last);
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(IssueChargeKeys.send));
    await tester.pumpAndSettle();

    expect(repo.charges.single['amount'].toString(), '450.5');
    expect(repo.charges.single['currency'], 'SAR');
    expect(tester.takeException(), isNull);
  });
}
