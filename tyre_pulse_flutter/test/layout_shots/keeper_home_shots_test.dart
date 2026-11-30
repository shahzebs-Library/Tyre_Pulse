// Review screenshots of the Store Keeper Home and Stock Count (package 2.25)
// at 360 wide. Runs only when asked (see shot_harness.dart).
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/features/stock_count/presentation/stock_count_screen.dart';
import 'package:tyre_pulse/features/stock_count/store_item_providers.dart';

import '../features/home/presentation/store_keeper_home_support.dart';
import 'shot_harness.dart';

void main() {
  setUpAll(loadShotFonts);

  final Map<String, (bool, bool)> homes = <String, (bool, bool)>{
    'keeper_home': (false, false),
    'keeper_home_approver': (true, false),
    'keeper_home_no_stock_access': (false, true),
  };

  for (final MapEntry<String, (bool, bool)> e in homes.entries) {
    testWidgets('${e.key} whole page', skip: !shotsEnabled,
        (WidgetTester tester) async {
      final (bool approver, bool locked) = e.value;
      await shoot(
        tester,
        name: '${e.key}_full',
        size: const Size(360, 1400),
        overrides: keeperOverrides(
          access: locked ? keeperNoStock : keeper,
          approver: approver,
        ),
        home: keeperHome,
      );
    });
  }

  testWidgets('keeper home when the review check failed', skip: !shotsEnabled,
      (WidgetTester tester) async {
    await shoot(
      tester,
      name: 'keeper_home_review_unchecked',
      size: const Size(360, 800),
      overrides: keeperOverrides(permissionsFail: true),
      home: keeperHome,
      interact: (WidgetTester t) async {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      },
    );
  });

  testWidgets('keeper home on a small phone, scrolled to the end',
      skip: !shotsEnabled, (WidgetTester tester) async {
    await shoot(
      tester,
      name: 'keeper_home_phone_end',
      size: const Size(360, 800),
      overrides: keeperOverrides(),
      home: keeperHome,
      interact: (WidgetTester t) async {
        await t.drag(find.byType(Scrollable).first, const Offset(0, -2000));
      },
    );
  });

  testWidgets('stock count on a small phone', skip: !shotsEnabled,
      (WidgetTester tester) async {
    await shoot(
      tester,
      name: 'stock_count',
      size: const Size(360, 800),
      overrides: <Override>[
        ...keeperOverrides(),
        stockItemFacesProvider
            .overrideWith((ref, String key) async => const {}),
      ],
      home: () => const StockCountScreen(route: StockCountRoute()),
    );
  });
}
