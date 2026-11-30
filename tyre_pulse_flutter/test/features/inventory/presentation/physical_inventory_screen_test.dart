// Physical inventory capture screen: existing stores are picked (never typed
// or created), a TP:LOC label selects the bin, the big quantity stepper fills
// the quantity and Save and next sits in the bottom bar.
import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_colors.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/inventory/data/physical_inventory_repository.dart';
import 'package:tyre_pulse/features/inventory/domain/material_use.dart';
import 'package:tyre_pulse/features/inventory/domain/physical_capture.dart';
import 'package:tyre_pulse/features/inventory/physical_inventory_providers.dart';
import 'package:tyre_pulse/features/inventory/presentation/inventory_theme.dart';
import 'package:tyre_pulse/features/inventory/presentation/physical_inventory_screen.dart';

const InventoryPlace _storeA = InventoryPlace(
  id: 'wh-a',
  site: 'DEMO YARD',
  code: 'DEMO-WH-A',
  name: 'Store A',
  locationType: 'warehouse',
  country: 'KSA',
);
const InventoryPlace _storeB = InventoryPlace(
  id: 'wh-b',
  site: 'DEMO YARD',
  code: 'DEMO-WH-B',
  locationType: 'warehouse',
  country: 'KSA',
);

final class _Repo implements PhysicalInventoryRepository {
  String? startedLocation;

  @override
  Future<List<InventoryPlace>> stores() async =>
      const <InventoryPlace>[_storeA, _storeB];

  @override
  Future<InventoryPlace?> placeById(String id) async => id == 'bin-7'
      ? const InventoryPlace(
          id: 'bin-7',
          site: 'DEMO YARD',
          code: 'BIN-7',
          locationType: 'bin',
          country: 'KSA',
        )
      : null;

  @override
  Future<PhysicalSession> startSession({
    required String idempotencyKey,
    required String country,
    required String site,
    String? locationId,
  }) async {
    startedLocation = locationId;
    return PhysicalSession(
      id: 's1',
      reference: 'PI-1',
      site: site,
      status: 'open',
      country: country,
      locationId: locationId,
    );
  }

  @override
  Future<List<PhysicalSession>> openSessions() async =>
      const <PhysicalSession>[];

  List<MaterialPick> results = const <MaterialPick>[];

  /// A search whose answer the test releases by hand.
  final Map<String, Completer<List<MaterialPick>>> held =
      <String, Completer<List<MaterialPick>>>{};

  @override
  Future<List<MaterialPick>> search(String query) =>
      held[query]?.future ?? Future<List<MaterialPick>>.value(results);

  @override
  Future<Map<String, Object?>> capture(Map<String, Object?> payload) =>
      throw UnimplementedError();

  @override
  Future<void> upload(String path, Uint8List bytes) =>
      throw UnimplementedError();

  @override
  Future<void> attachPhoto(Map<String, Object?> payload) =>
      throw UnimplementedError();
}

Future<_Repo> _pumpCapture(
  WidgetTester tester, {
  Locale locale = const Locale('en'),
  double textScale = 1,
  ThemeData? theme,
}) async {
  final _Repo repo = _Repo();
  await tester.pumpWidget(
    ProviderScope(
      overrides: <Override>[
        workspaceContextProvider.overrideWithValue(null as WorkspaceContext?),
        physicalInventoryRepositoryProvider.overrideWithValue(repo),
        openPhysicalSessionsProvider
            .overrideWith((Ref ref) async => const <PhysicalSession>[]),
      ],
      child: MaterialApp(
        locale: locale,
        theme: theme,
        localizationsDelegates: TpLocalizations.delegates,
        supportedLocales: TpLocalizations.supportedLocales,
        builder: (BuildContext context, Widget? child) => MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: child!,
        ),
        home: const PhysicalInventoryScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
  return repo;
}

/// Scrolls the screen's list (either way) until [f] is built and on screen.
Future<void> _reveal(WidgetTester tester, Finder f) async {
  final Finder list = find
      .descendant(
        of: find.byType(ListView),
        matching: find.byType(Scrollable),
      )
      .first;
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(f, 200, scrollable: list);
  }
  await tester.ensureVisible(f);
  await tester.pumpAndSettle();
}

Future<void> _tapVisible(WidgetTester tester, Finder f) async {
  await _reveal(tester, f);
  await tester.tap(f);
  await tester.pumpAndSettle();
}

Future<void> _startStoreA(WidgetTester tester) async {
  await _tapVisible(tester, find.byKey(const Key('pi.store.wh-a')));
  await _tapVisible(tester, find.byKey(const Key('pi.start')));
  // Back to the top of the capture form.
  await tester.drag(find.byType(ListView), const Offset(0, 5000));
  await tester.pumpAndSettle();
}

/// Sends a search without waiting for its answer.
Future<void> _submit(WidgetTester tester, String query) async {
  final Finder scan = find.byKey(const Key('inventory.scan.field')).first;
  if (scan.evaluate().isEmpty) await _reveal(tester, scan);
  await tester.enterText(scan, query);
  await tester.testTextInput.receiveAction(TextInputAction.done);
  await tester.pump();
}

Future<void> _search(WidgetTester tester, String query) async {
  await _submit(tester, query);
  await tester.pumpAndSettle();
}

const String _noMatch =
    'No approved material matches. Describe the item and save it.';
const String _offlineSearch =
    'Offline: describe the item; it will be sent later.';
const String _notFoundTitle = 'Not found? Describe the item';

/// While a search is pending: the spinner, nothing that says "not found", and
/// no saving the item as unidentified.
void _expectPending(WidgetTester tester) {
  expect(find.byKey(const Key('pi.searching')), findsOneWidget);
  expect(find.byType(CircularProgressIndicator), findsOneWidget);
  expect(find.text(_noMatch), findsNothing);
  expect(find.text(_notFoundTitle), findsNothing);
  expect(_save(tester).onPressed, isNull);
}

TpButton _save(WidgetTester tester) =>
    tester.widget<TpButton>(find.byKey(const Key('pi.save')));

/// The "describe it" fields are showing.
final Finder _describeFields = find.text('Description');

void main() {
  testWidgets('stores are picked from the list; a bin label selects the bin',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Repo repo = await _pumpCapture(tester);

    // No free-text store field: existing stores only, and Start waits for one.
    expect(find.byKey(const Key('pi.store')), findsNothing);
    expect(find.byKey(const Key('pi.store.wh-a')), findsOneWidget);
    expect(find.byKey(const Key('pi.store.wh-b')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const Key('pi.store.wh-a'))).height,
      greaterThanOrEqualTo(48),
    );

    await _startStoreA(tester);
    expect(repo.startedLocation, 'wh-a');

    // Mockup layout: title + connection pill, location bar, search, fields.
    expect(find.text('Initial Physical Inventory'), findsOneWidget);
    expect(find.byKey(const Key('pi.connection')), findsOneWidget);
    expect(find.byKey(const Key('pi.location')), findsOneWidget);
    expect(find.textContaining('Store A'), findsWidgets);
    expect(find.byKey(const Key('pi.classification')), findsOneWidget);
    expect(find.byKey(const Key('pi.ownership')), findsOneWidget);
    for (final String c in <String>['new', 'used', 'repairable', 'damaged']) {
      expect(find.byKey(Key('pi.cond.$c')), findsOneWidget);
    }
    for (final String r in <String>['item', 'label', 'location']) {
      expect(find.byKey(Key('pi.photo.$r')), findsOneWidget);
    }
    expect(find.byKey(const Key('pi.photo.damage')), findsNothing);

    // Save & count next is in the bottom bar, at least 56dp tall.
    final Finder save = find.byKey(const Key('pi.save'));
    expect(save, findsOneWidget);
    expect(tester.getSize(save).height, greaterThanOrEqualTo(56));
    expect(
      tester.getBottomLeft(save).dy,
      greaterThan(
        tester.view.physicalSize.height / tester.view.devicePixelRatio * 0.8,
      ),
    );

    // The big stepper fills the quantity (tap = 1, hold = 10), never < 0.
    final Finder plus = find.byKey(const Key('pi.qty.plus'));
    await _reveal(tester, plus);
    expect(tester.getSize(plus).height, greaterThanOrEqualTo(56));
    await tester.longPress(plus);
    await tester.pump();
    await tester.tap(plus);
    await tester.pump();
    expect(
      tester
          .widget<TpNumberField>(find.byKey(const Key('pi.qty')))
          .controller!
          .text,
      '11',
    );
    for (int i = 0; i < 2; i++) {
      await tester.longPress(find.byKey(const Key('pi.qty.minus')));
      await tester.pump();
    }
    expect(
      tester
          .widget<TpNumberField>(find.byKey(const Key('pi.qty')))
          .controller!
          .text,
      '0',
    );

    // A damaged item opens the damage photo slot.
    await _tapVisible(tester, find.byKey(const Key('pi.cond.damaged')));
    expect(find.byKey(const Key('pi.photo.damage')), findsOneWidget);

    // Saving without a photo is refused with a clear message.
    await tester.tap(save);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pi.message')), findsOneWidget);
    expect(find.text('Take at least one photo before saving.'), findsOneWidget);

    // A TP:LOC label selects the bin (shown in the location bar).
    final Finder scan = find.byKey(const Key('inventory.scan.field')).first;
    await _reveal(tester, scan);
    // Labels, SKUs and part numbers carry letters: the keyboard comes first.
    expect(tester.widget<TpNumberField>(scan).search, TpSearchPad.mixed);
    await tester.enterText(scan, 'TP:LOC:bin-7');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pi.bin')), findsOneWidget);
    expect(find.textContaining('BIN-7'), findsOneWidget);
  });

  for (final Locale locale in const <Locale>[Locale('en'), Locale('ar')]) {
    testWidgets(
        'capture layout fits a small phone at 2x text (${locale.languageCode})',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 690);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await _pumpCapture(tester, locale: locale, textScale: 2);
      await _startStoreA(tester);
      if (locale.languageCode == 'ar') {
        expect(
          Directionality.of(tester.element(find.byKey(const Key('pi.save')))),
          TextDirection.rtl,
        );
      }
      // Scroll the whole form: every section must lay out without overflow.
      for (final String k in <String>[
        'pi.location',
        'pi.classification',
        'pi.qty.plus',
        'pi.details',
        'pi.brand',
        'pi.addBrand',
        'pi.cond.scrap',
        'pi.ownership',
        'pi.photo.location',
        'pi.remarks',
        'pi.describe',
      ]) {
        await _reveal(tester, find.byKey(Key(k)));
        expect(tester.takeException(), isNull, reason: k);
      }
      expect(
        tester.getSize(find.byKey(const Key('pi.save'))).height,
        greaterThanOrEqualTo(56),
      );
    });
  }

  for (final (String lang, String fits, String needed, String unread)
      in <(String, String, String, String)>[
    (
      'en',
      'Fits vehicle',
      'Needed at',
      'Vehicle and site details could not be loaded.',
    ),
    (
      'ar',
      'تناسب المركبة',
      'مطلوبة في',
      'تعذر تحميل تفاصيل المركبة والمواقع.',
    ),
    (
      'ur',
      'گاڑی پر لگتا ہے',
      'درکار مقام',
      'گاڑی اور مقام کی تفصیل لوڈ نہیں ہو سکی۔',
    ),
  ]) {
    testWidgets('search results and the picked card show the use ($lang)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      const MaterialUse use = MaterialUse(
        fitsVehicle: 'Mobile concrete pump',
        neededAt: <String>['Metro'],
      );
      final _Repo repo = await _pumpCapture(tester, locale: Locale(lang));
      repo.results = const <MaterialPick>[
        MaterialPick(canonicalId: 'c1', label: 'DEMO Seal', use: use),
        MaterialPick(canonicalId: 'c2', label: 'DEMO Hose'),
      ];
      // c2 was read and states nothing: no lines and no warning.
      await _startStoreA(tester);
      await _search(tester, 'seal');

      final String fitsLine = '$fits: ${use.fitsVehicleDisplay}';
      final String neededLine = '$needed: ${use.neededAtDisplay}';
      // Only the material that states them gets the two lines.
      expect(find.text(fitsLine), findsOneWidget);
      expect(find.text(neededLine), findsOneWidget);
      expect(find.textContaining(fits), findsOneWidget);
      expect(find.text(unread), findsNothing);

      await _tapVisible(tester, find.text('DEMO Seal'));
      expect(find.byKey(const Key('pi.picked')), findsOneWidget);
      expect(find.text(fitsLine), findsOneWidget);
      expect(find.text(neededLine), findsOneWidget);
    });

    testWidgets('a failed use read is said, results stay ($lang)',
        (WidgetTester tester) async {
      tester.view.physicalSize = const Size(800, 3200);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final _Repo repo = await _pumpCapture(tester, locale: Locale(lang));
      repo.results = MaterialPick.withUse(
        const <MaterialPick>[
          MaterialPick(canonicalId: 'c1', label: 'DEMO Seal'),
        ],
        null,
      );
      await _startStoreA(tester);
      await _search(tester, 'seal');
      expect(find.text('DEMO Seal'), findsOneWidget);
      expect(find.text(unread), findsOneWidget);
      expect(find.textContaining(fits), findsNothing);

      await _tapVisible(tester, find.text('DEMO Seal'));
      expect(find.text(unread), findsOneWidget);
    });
  }

  testWidgets('a slower earlier search never replaces a newer one',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Repo repo = await _pumpCapture(tester);
    final Completer<List<MaterialPick>> first = Completer<List<MaterialPick>>();
    repo.held['first'] = first;
    repo.results = const <MaterialPick>[
      MaterialPick(canonicalId: 'c2', label: 'DEMO Newer'),
    ];
    await _startStoreA(tester);
    await _submit(tester, 'first');
    await _search(tester, 'second');
    expect(find.text('DEMO Newer'), findsOneWidget);

    first.complete(const <MaterialPick>[
      MaterialPick(canonicalId: 'c1', label: 'DEMO Older'),
    ]);
    await tester.pumpAndSettle();
    expect(find.text('DEMO Newer'), findsOneWidget);
    expect(find.text('DEMO Older'), findsNothing);
    expect(find.byKey(const Key('pi.searching')), findsNothing);
  });

  testWidgets('a pending search shows loading, then its results',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Repo repo = await _pumpCapture(tester);
    final Completer<List<MaterialPick>> held = Completer<List<MaterialPick>>();
    repo.held['seal'] = held;
    await _startStoreA(tester);
    await _submit(tester, 'seal');
    _expectPending(tester);
    // The follow-up read may take seconds: still only loading.
    await tester.pump(const Duration(seconds: 5));
    _expectPending(tester);

    held.complete(const <MaterialPick>[
      MaterialPick(canonicalId: 'c1', label: 'DEMO Seal'),
    ]);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pi.searching')), findsNothing);
    expect(find.text('DEMO Seal'), findsOneWidget);
    expect(find.text(_noMatch), findsNothing);
    expect(find.text(_notFoundTitle), findsNothing);
    expect(_describeFields, findsNothing);
    expect(_save(tester).onPressed, isNotNull);
  });

  testWidgets('not found is said only after the search answers empty',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Repo repo = await _pumpCapture(tester);
    final Completer<List<MaterialPick>> older = Completer<List<MaterialPick>>();
    final Completer<List<MaterialPick>> newer = Completer<List<MaterialPick>>();
    repo.held['older'] = older;
    repo.held['newer'] = newer;
    await _startStoreA(tester);
    await _submit(tester, 'older');
    await _submit(tester, 'newer');

    // The earlier answer neither ends the wait nor says anything.
    older.complete(const <MaterialPick>[]);
    await tester.pump();
    _expectPending(tester);

    newer.complete(const <MaterialPick>[]);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pi.searching')), findsNothing);
    expect(find.text(_noMatch), findsOneWidget);
    expect(find.text(_notFoundTitle), findsOneWidget);
    expect(_describeFields, findsOneWidget);
    expect(_save(tester).onPressed, isNotNull);
  });

  testWidgets('a search that fails offline ends the loading state',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Repo repo = await _pumpCapture(tester);
    final Completer<List<MaterialPick>> held = Completer<List<MaterialPick>>();
    repo.held['seal'] = held;
    await _startStoreA(tester);
    await _submit(tester, 'seal');
    _expectPending(tester);

    held.completeError(classifySupabaseError(TimeoutException('no answer')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pi.searching')), findsNothing);
    expect(find.text(_offlineSearch), findsOneWidget);
    expect(find.text(_noMatch), findsNothing);
    // Not an empty answer, but the item can still be described and saved.
    expect(find.text(_notFoundTitle), findsNothing);
    expect(_describeFields, findsOneWidget);
    expect(_save(tester).onPressed, isNotNull);
  });

  testWidgets('a refused search says why, not "not found"',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Repo repo = await _pumpCapture(tester);
    final Completer<List<MaterialPick>> held = Completer<List<MaterialPick>>();
    repo.held['seal'] = held;
    await _startStoreA(tester);
    await _submit(tester, 'seal');

    final SupabaseFailure refused = classifySupabaseError(
      const PostgrestException(message: 'permission denied', code: '42501'),
    );
    expect(refused.isConnectivity, isFalse);
    held.completeError(refused);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('pi.searching')), findsNothing);
    expect(find.text(refused.error.message), findsOneWidget);
    expect(find.text(_noMatch), findsNothing);
    expect(find.text(_notFoundTitle), findsNothing);
    expect(_save(tester).onPressed, isNotNull);
  });

  testWidgets('leaving the session drops a pending search',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final _Repo repo = await _pumpCapture(tester);
    final Completer<List<MaterialPick>> held = Completer<List<MaterialPick>>();
    repo.held['seal'] = held;
    await _startStoreA(tester);
    await _submit(tester, 'seal');

    final Finder leave = find.byKey(const Key('pi.leave'));
    await tester.ensureVisible(leave);
    await tester.pump(const Duration(milliseconds: 400));
    await tester.tap(leave);
    await tester.pumpAndSettle();
    held.complete(const <MaterialPick>[
      MaterialPick(canonicalId: 'c1', label: 'DEMO Left behind'),
    ]);
    await tester.pumpAndSettle();

    await _startStoreA(tester);
    expect(find.text('DEMO Left behind'), findsNothing);
    expect(find.byKey(const Key('pi.searching')), findsNothing);
    expect(find.textContaining('seal'), findsNothing);
    expect(find.text(_notFoundTitle), findsNothing);
    expect(_save(tester).onPressed, isNotNull);
  });

  for (final Locale locale in const <Locale>[Locale('en'), Locale('ar')]) {
    testWidgets(
        'long where-used lines fit a small phone at 2x text '
        '(${locale.languageCode})', (WidgetTester tester) async {
      tester.view.physicalSize = const Size(360, 690);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final _Repo repo =
          await _pumpCapture(tester, locale: locale, textScale: 2);
      repo.results = const <MaterialPick>[
        MaterialPick(
          canonicalId: 'c1',
          label: 'DEMO Seal',
          use: MaterialUse(
            fitsVehicle: 'Transit mixer, 3rd generation; Mobile concrete pump',
            neededAt: <String>[
              'DEMO Northern Region Central Workshop Store',
              'Qiddiya (Upper Plateau)',
            ],
          ),
        ),
      ];
      await _startStoreA(tester);
      await _search(tester, 'seal');
      await _tapVisible(tester, find.text('DEMO Seal'));
      await _reveal(tester, find.byKey(const Key('pi.picked')));
      expect(tester.takeException(), isNull);
    });
  }

  test('inventory uses the app palettes, which meet WCAG AA', () {
    for (final TpPalette p in <TpPalette>[TpPalette.light, TpPalette.dark]) {
      final String b = p.brightness.name;
      // Text on the green fill (buttons, selected chips, badges).
      expect(
        contrastRatio(p.onPrimary, p.primary),
        greaterThan(4.5),
        reason: b,
      );
      for (final Color bg in <Color>[p.background, p.surface, p.surfaceAlt]) {
        expect(contrastRatio(p.text, bg), greaterThan(4.5), reason: b);
        expect(contrastRatio(p.controlBorder, bg), greaterThan(3), reason: b);
        expect(
          contrastRatio(inventoryAccentInk(p), bg),
          greaterThan(3),
          reason: b,
        );
      }
    }
  });

  testWidgets(
      'light theme: the capture screen uses the app green, no own '
      'palette', (WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await _pumpCapture(tester, theme: TpTheme.light);
    await _startStoreA(tester);

    final TpPalette inside =
        TpPalette.of(tester.element(find.byKey(const Key('pi.save'))));
    expect(inside, same(TpPalette.light));
    // Selected condition chip is a green fill.
    expect(
      tester.widget<Material>(find.byKey(const Key('pi.cond.new'))).color,
      TpPalette.light.primary,
    );
  });
}
