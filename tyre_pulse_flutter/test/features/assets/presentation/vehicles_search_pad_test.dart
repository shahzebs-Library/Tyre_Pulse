// The pad opened from the vehicle list's mixed search on a small phone filters
// the list, and the typed value stays in the box.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/assets/data/vehicle_fleet_repository.dart';
import 'package:tyre_pulse/features/assets/domain/vehicle_asset.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicle_fleet_providers.dart';
import 'package:tyre_pulse/features/assets/presentation/vehicles_list_screen.dart';

void main() {
  testWidgets('the pad on the vehicle list search filters the list', (
    WidgetTester tester,
  ) async {
    tester.view
      ..physicalSize = const Size(360, 690)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          searchInputModeStoreProvider
              .overrideWithValue(InMemoryNumberInputModeStore()),
          vehicleFleetListProvider.overrideWith(
            (Ref ref) async => const VehicleFleetListLoaded(
              assets: <VehicleAsset>[
                VehicleAsset(id: 'v1', assetNo: 'TM514', site: 'NHC'),
                VehicleAsset(id: 'v2', assetNo: 'MP093', site: 'NHC'),
              ],
              truncated: false,
            ),
          ),
        ],
        child: MaterialApp(
          theme: TpTheme.light,
          supportedLocales: TpLocalizations.supportedLocales,
          localizationsDelegates: TpLocalizations.delegates,
          home: const VehiclesListScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(VehiclesListScreenKeys.asset('v1')), findsOneWidget);

    await tester.tap(
      find.descendant(
        of: find.byKey(VehiclesListScreenKeys.search),
        matching: find.byKey(TpNumberFieldKeys.openPad),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(TpNumberPadKeys.sheet), findsOneWidget);
    for (final Key key in <Key>[
      TpNumberPadKeys.digit(5),
      TpNumberPadKeys.digit(1),
      TpNumberPadKeys.digit(4),
      TpNumberPadKeys.done,
    ]) {
      await tester.tap(find.byKey(key));
      await tester.pump();
    }
    await tester.pumpAndSettle();

    expect(find.byKey(TpNumberPadKeys.sheet), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(VehiclesListScreenKeys.search),
        matching: find.text('514'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(VehiclesListScreenKeys.asset('v1')), findsOneWidget);
    expect(find.byKey(VehiclesListScreenKeys.asset('v2')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
