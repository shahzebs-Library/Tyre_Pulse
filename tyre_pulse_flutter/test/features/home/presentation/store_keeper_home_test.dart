/// The Store Keeper's Home store tools (package 2.25): Physical inventory,
/// Transfers and Stock corrections to review, below the quick actions.
///
/// What is protected: each tile shows only to a person who can open its
/// screen, opens that screen, the disabled state says why, and no existing
/// tile moves.
library;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/features/home/presentation/home_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/physical_inventory_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/stock_correction_review_screen.dart';
import 'package:tyre_pulse/features/inventory/presentation/transfers_screen.dart';

import 'store_keeper_home_support.dart';

const List<String> _newTiles = <String>[
  'physicalInventory',
  'transfers',
  'reviewCorrections',
];

Finder _tile(String id) => find.byKey(HomeScreenKeys.action(id));

void _phone(WidgetTester tester, {double height = 2000}) {
  tester.view
    ..physicalSize = Size(360, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

/// Home inside a shell branch, as the app mounts it, so the pushed screens'
/// Back control behaves as it does on a phone.
GoRouter _router() => GoRouter(
      initialLocation: TpRoutePaths.home,
      routes: <RouteBase>[
        StatefulShellRoute.indexedStack(
          builder: (_, __, StatefulNavigationShell shell) => shell,
          branches: <StatefulShellBranch>[
            StatefulShellBranch(
              routes: <RouteBase>[
                GoRoute(
                  path: TpRoutePaths.home,
                  builder: (_, __) => keeperHome(),
                ),
              ],
            ),
          ],
        ),
      ],
    );

Future<void> _pump(
  WidgetTester tester,
  List<Override> overrides, {
  Locale locale = const Locale('en'),
  double textScale = 1,
}) async {
  final GoRouter router = _router();
  addTearDown(router.dispose);
  await tester.pumpWidget(
    ProviderScope(
      key: UniqueKey(),
      overrides: overrides,
      child: MaterialApp.router(
        routerConfig: router,
        locale: locale,
        localizationsDelegates: TpLocalizations.delegates,
        supportedLocales: TpLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(textScale)),
          child: child!,
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('a Store Keeper gets Physical inventory and Transfers on Home', (
    WidgetTester tester,
  ) async {
    _phone(tester);
    await _pump(tester, keeperOverrides());

    expect(_tile('physicalInventory'), findsOneWidget);
    expect(_tile('transfers'), findsOneWidget);
    // Not an approver: no review tile.
    expect(_tile('reviewCorrections'), findsNothing);
    expect(find.byKey(HomeScreenKeys.storeToolsNote), findsNothing);
    // The tools Home already had are still there.
    for (final String id in <String>[
      'stockCount',
      'receiveGoods',
      'storeHistory',
      'more',
    ]) {
      expect(_tile(id), findsOneWidget, reason: id);
    }
    // No tile for a screen that has no usable entry.
    for (final String id in <String>['myCounts', 'issue', 'return', 'add']) {
      expect(_tile(id), findsNothing, reason: id);
    }
    // The new block sits below every quick action, so none of them moved.
    expect(
      tester.getTopLeft(_tile('physicalInventory')).dy,
      greaterThan(tester.getBottomLeft(_tile('more')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('an approver also gets Stock corrections to review', (
    WidgetTester tester,
  ) async {
    _phone(tester);
    await _pump(tester, keeperOverrides(approver: true));
    expect(_tile('reviewCorrections'), findsOneWidget);
    expect(find.text('Stock corrections to review'), findsOneWidget);
  });

  testWidgets(
      'a failed review permission read is said, can be retried, and counting '
      'stays reachable', (WidgetTester tester) async {
    _phone(tester);
    final KeeperPermissionsRepo repo =
        KeeperPermissionsRepo(approver: true, fail: true);
    await _pump(tester, keeperOverrides(permissions: repo));

    expect(_tile('physicalInventory'), findsOneWidget);
    expect(_tile('transfers'), findsOneWidget);
    expect(_tile('reviewCorrections'), findsNothing);
    expect(find.byKey(HomeScreenKeys.storeToolsNote), findsNothing);
    expect(
      find.text('Stock corrections to review: Could not check'),
      findsOneWidget,
    );

    repo.fail = false;
    await tester.ensureVisible(
      find.byKey(HomeScreenKeys.storeToolsReviewRetry),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(HomeScreenKeys.storeToolsReviewRetry));
    await tester.pumpAndSettle();

    expect(_tile('reviewCorrections'), findsOneWidget);
    expect(
      find.byKey(HomeScreenKeys.storeToolsReviewUnchecked),
      findsNothing,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('a person who may not review is not told a check failed', (
    WidgetTester tester,
  ) async {
    _phone(tester);
    await _pump(tester, keeperOverrides());
    expect(
      find.byKey(HomeScreenKeys.storeToolsReviewUnchecked),
      findsNothing,
    );
  });

  for (final (String id, Type screen) in <(String, Type)>[
    ('physicalInventory', PhysicalInventoryScreen),
    ('transfers', TransfersScreen),
    ('reviewCorrections', StockCorrectionReviewScreen),
  ]) {
    testWidgets('the $id tile opens its screen and Back returns Home', (
      WidgetTester tester,
    ) async {
      _phone(tester, height: 800);
      await _pump(tester, keeperOverrides(approver: true));
      await tester.ensureVisible(_tile(id));
      await tester.pumpAndSettle();
      await tester.tap(_tile(id));
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(screen), findsNothing);
      expect(find.byType(HomeScreen), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets(
      'a Store Keeper without Stock Count access sees a disabled Physical '
      'inventory tile and why', (WidgetTester tester) async {
    _phone(tester);
    await _pump(tester, keeperOverrides(access: keeperNoStock));

    expect(_tile('physicalInventory'), findsOneWidget);
    expect(find.byKey(HomeScreenKeys.storeToolsNote), findsOneWidget);
    expect(find.textContaining('Stock Count access is off'), findsOneWidget);
    for (final String id in <String>[
      'transfers',
      'reviewCorrections',
      'stockCount',
      'receiveGoods',
      'storeHistory',
    ]) {
      expect(_tile(id), findsNothing, reason: id);
    }
    expect(
      tester
          .widget<InkWell>(
            find.descendant(
              of: _tile('physicalInventory'),
              matching: find.byType(InkWell),
            ),
          )
          .onTap,
      isNull,
    );
    await tester.tap(_tile('physicalInventory'));
    await tester.pumpAndSettle();
    expect(find.byType(PhysicalInventoryScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a failed access read is not reported as a refusal', (
    WidgetTester tester,
  ) async {
    _phone(tester);
    await _pump(
      tester,
      keeperOverrides(access: keeperNoStock, accessFailed: true),
    );
    expect(find.byKey(HomeScreenKeys.storeToolsNote), findsNothing);
    expect(_tile('physicalInventory'), findsNothing);
  });

  testWidgets(
      'a Store Keeper who also inspects gets the store tools below the field '
      'Home', (WidgetTester tester) async {
    _phone(tester);
    await _pump(
      tester,
      keeperOverrides(access: keeperWhoInspects, approver: true),
    );
    for (final String id in _newTiles) {
      expect(_tile(id), findsOneWidget, reason: id);
    }
    // The field Home above it is the one they had.
    expect(find.byKey(HomeScreenKeys.newInspection), findsOneWidget);
    expect(_tile('stockCount'), findsNothing);
    expect(
      tester.getTopLeft(_tile('physicalInventory')).dy,
      greaterThan(tester.getBottomLeft(_tile('more')).dy),
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets(
      'a Store Keeper who inspects but lost Stock Count access is told why', (
    WidgetTester tester,
  ) async {
    _phone(tester);
    await _pump(
      tester,
      keeperOverrides(access: keeperWhoInspectsNoStock, approver: true),
    );
    expect(_tile('physicalInventory'), findsOneWidget);
    expect(find.byKey(HomeScreenKeys.storeToolsNote), findsOneWidget);
    expect(_tile('transfers'), findsNothing);
    expect(_tile('reviewCorrections'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('another role whose job is the store gets the same tools', (
    WidgetTester tester,
  ) async {
    _phone(tester);
    await _pump(tester, keeperOverrides(access: otherStoreRole));
    expect(_tile('stockCount'), findsOneWidget);
    expect(_tile('physicalInventory'), findsOneWidget);
    expect(_tile('transfers'), findsOneWidget);
  });

  testWidgets('another role without Stock Count access gets nothing new', (
    WidgetTester tester,
  ) async {
    _phone(tester);
    await _pump(tester, keeperOverrides(access: otherRoleNoStock));
    for (final String id in _newTiles) {
      expect(_tile(id), findsNothing, reason: id);
    }
    expect(find.byKey(HomeScreenKeys.storeToolsNote), findsNothing);
  });

  for (final MapEntry<String, Object> who in <String, Object>{
    'a super admin': superAdmin,
    'a role with its own Home plan': managerRole,
    'a tyre man': tyreMan,
  }.entries) {
    testWidgets('${who.key} keeps the Home they had', (
      WidgetTester tester,
    ) async {
      _phone(tester);
      await _pump(
        tester,
        keeperOverrides(access: asAccess(who.value), approver: true),
      );
      for (final String id in _newTiles) {
        expect(_tile(id), findsNothing, reason: id);
      }
      expect(find.byKey(HomeScreenKeys.storeToolsNote), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  for (final String lang in <String>['en', 'ar', 'ur']) {
    for (final double scale in <double>[1, 2]) {
      testWidgets('360 wide, $lang at ${scale}x text: no overflow', (
        WidgetTester tester,
      ) async {
        _phone(tester, height: 800);
        for (final List<Override> overrides in <List<Override>>[
          keeperOverrides(approver: true),
          keeperOverrides(permissionsFail: true),
          keeperOverrides(access: keeperNoStock),
        ]) {
          await _pump(
            tester,
            overrides,
            locale: Locale(lang),
            textScale: scale,
          );
          await tester.scrollUntilVisible(
            _tile('physicalInventory'),
            300,
            scrollable: find.byType(Scrollable).first,
          );
          await tester.pumpAndSettle();
          // The packed catalog carries the new sentences in this language.
          expect(find.textContaining('home_storeTools'), findsNothing);
          expect(find.textContaining('pi_noAccess'), findsNothing);
          expect(tester.takeException(), isNull);
        }
      });
    }
  }
}
