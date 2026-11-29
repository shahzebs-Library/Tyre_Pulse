import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/workshop_status/data/workshop_intake_repository.dart';
import 'package:tyre_pulse/features/workshop_status/domain/workshop_intake.dart';
import 'package:tyre_pulse/features/workshop_status/presentation/workshop_intake_copy.dart';
import 'package:tyre_pulse/features/workshop_status/presentation/workshop_intake_screen.dart';
import 'package:tyre_pulse/features/workshop_status/workshop_status_providers.dart';
import 'package:tyre_pulse/l10n/generated/app_localizations_ar.dart';
import 'package:tyre_pulse/l10n/generated/app_localizations_en.dart';
import 'package:tyre_pulse/l10n/generated/app_localizations_ur.dart';

final class _FakeIntake implements WorkshopIntakeRepository {
  _FakeIntake({
    this.perms =
        const WorkshopIntakePermissions(intake: true, intakeConfirm: true),
  });

  final WorkshopIntakePermissions perms;
  final List<List<String>> confirmed = <List<String>>[];
  final List<String> returned = <String>[];
  final List<Map<String, String>> added = <Map<String, String>>[];

  List<WorkshopIntakeRecord> rows = <WorkshopIntakeRecord>[
    WorkshopIntakeRecord.fromRow(const <String, dynamic>{
      'id': 'a',
      'asset_no': 'TM701',
      'site': 'NHC',
      'confirm_status': 'pending_confirm',
      'intake_source': 'sheet',
      'routed_to': <String>['me'],
      'current_active': true,
      'submitted_by': 'other',
      'submitted_by_name': 'Ali',
      'priority': 'High',
      'complaint': 'Brake noise',
    }),
    WorkshopIntakeRecord.fromRow(const <String, dynamic>{
      'id': 'b',
      'asset_no': 'TM628',
      'confirm_status': 'pending_confirm',
      'intake_source': 'phone',
      'routed_to': <String>['me'],
      'current_active': true,
      'submitted_by': 'me',
      'submitted_by_name': 'Me',
    }),
  ];

  @override
  Future<WorkshopIntakePermissions> myPermissions() async => perms;

  @override
  Future<List<WorkshopIntakeRecord>> listWaiting({
    required String userId,
    String? country,
  }) async =>
      rows;

  @override
  Future<Object?> addVehicle({
    required String country,
    required Map<String, String> fields,
    required String clientKey,
  }) async {
    added
        .add(<String, String>{...fields, 'country': country, 'key': clientKey});
    return <String, Object?>{
      'rows': <Object?>[
        <String, Object?>{'outcome': 'new'},
      ],
    };
  }

  @override
  Future<IntakeVehicleLookup> lookupVehicle({
    required String country,
    required String assetNo,
  }) async {
    if (assetNo == 'TM514') {
      return const IntakeVehicleLookup(
        vehicle: IntakeFleetVehicle(
          assetNo: 'TM514',
          plate: '4217 HRA',
          type: 'TR-MIXER',
          make: 'Sany',
          site: 'NHC',
        ),
        sites: <String>['NHC'],
      );
    }
    if (assetNo != 'TM701') {
      return const IntakeVehicleLookup(sites: <String>['NHC', 'DHAHBAN']);
    }
    return IntakeVehicleLookup(
      vehicle: const IntakeFleetVehicle(
        assetNo: 'TM701',
        type: 'TR-MIXER',
        make: 'Sany',
        site: 'NHC',
      ),
      items: intakeOpenItems(
        workOrders: <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 'w1',
            'asset_no': 'TM701',
            'work_order_no': 'GCKR/JC/1819/1126',
            'work_type': 'Repair',
            'priority': 'Medium',
            'status': 'In Progress',
            'description': 'Mixer Accelerator cable',
            'opened_at': '2026-11-16T00:00:00Z',
          },
        ],
      ),
      sites: const <String>['NHC', 'DHAHBAN'],
    );
  }

  @override
  Future<Object?> confirm(List<String> ids) async {
    confirmed.add(ids);
    return <String, Object?>{
      'results': <Object?>[
        for (final String id in ids)
          <String, Object?>{'id': id, 'outcome': 'confirmed'},
      ],
    };
  }

  @override
  Future<void> returnToSender({
    required String id,
    required String reason,
  }) async =>
      returned.add('$id:$reason');
}

Future<void> _pump(
  WidgetTester tester,
  _FakeIntake repo, {
  Locale locale = const Locale('en'),
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        workshopIntakeRepositoryProvider.overrideWithValue(repo),
        workshopStatusUserIdProvider.overrideWithValue('me'),
        activeCountryProvider.overrideWithValue('KSA'),
      ],
      child: MaterialApp(
        theme: TpTheme.light,
        locale: locale,
        supportedLocales: TpLocalizations.supportedLocales,
        localizationsDelegates: TpLocalizations.delegates,
        home: const WorkshopIntakeScreen(),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  group('domain', () {
    test('permissions fail closed', () {
      expect(WorkshopIntakePermissions.fromJson(null).any, isFalse);
      final WorkshopIntakePermissions p = WorkshopIntakePermissions.fromJson(
        <String, Object?>{'intake': true, 'intake_confirm': 'true'},
      );
      expect(p.intake, isTrue);
      expect(p.intakeConfirm, isFalse);
    });

    test('nobody confirms their own entry', () {
      final WorkshopIntakeRecord r =
          WorkshopIntakeRecord.fromRow(const <String, dynamic>{
        'id': 'x',
        'asset_no': 'TM1',
        'confirm_status': 'pending_confirm',
        'routed_to': <String>['me'],
        'current_active': true,
        'submitted_by': 'me',
      });
      expect(r.isWaitingFor('me'), isTrue);
      expect(r.canConfirm('me'), isFalse);
      expect(intakeAssetKey(' tm 70 1'), 'TM701');
      expect(intakeReasonOk('abcd'), isFalse);
      expect(intakeReasonOk('abcde'), isTrue);
    });

    test('reads server outcomes', () {
      expect(
        intakeOutcomeOf(<String, Object?>{
          'rows': <Object?>[
            <String, Object?>{'outcome': 'already_listed'},
          ],
        }),
        IntakeOutcome.alreadyListed,
      );
      expect(intakeOutcomeOf(null), IntakeOutcome.unknown);
      expect(
        intakeConfirmOutcome(
          <String, Object?>{
            'results': <Object?>[
              <String, Object?>{'id': 'a', 'outcome': 'refused'},
            ],
          },
          'a',
        ),
        'refused',
      );
    });

    test('copy catalogs carry the same keys in en, ar and ur', () {
      final Set<String> en = WorkshopIntakeCopy.parse(
        AppLocalizationsEn().workshopIntakeCopyCatalog,
      ).values.keys.toSet();
      expect(en, contains('ownEntry'));
      expect(
        WorkshopIntakeCopy.parse(
          AppLocalizationsAr().workshopIntakeCopyCatalog,
        ).values.keys.toSet(),
        en,
      );
      expect(
        WorkshopIntakeCopy.parse(
          AppLocalizationsUr().workshopIntakeCopyCatalog,
        ).values.keys.toSet(),
        en,
      );
    });
  });

  testWidgets('waiting list: confirm mine-to-check, own entry disabled',
      (WidgetTester tester) async {
    final _FakeIntake repo = _FakeIntake();
    await _pump(tester, repo);
    expect(find.text('2 vehicles waiting for you to confirm'), findsOneWidget);
    expect(
      find.text('You entered this one. Another supervisor confirms it.'),
      findsOneWidget,
    );
    expect(find.byKey(WorkshopIntakeKeys.confirm('b')), findsNothing);
    expect(repo.confirmed, isEmpty);
    await tester.tap(find.byKey(WorkshopIntakeKeys.confirm('a')));
    await tester.pumpAndSettle();
    expect(repo.confirmed, <List<String>>[
      <String>['a'],
    ]);
    expect(find.text('Vehicle confirmed.'), findsOneWidget);
  });

  testWidgets('return needs a reason', (WidgetTester tester) async {
    final _FakeIntake repo = _FakeIntake();
    await _pump(tester, repo);
    await tester.tap(find.byKey(WorkshopIntakeKeys.returnButton('a')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Return').last);
    await tester.pumpAndSettle();
    expect(repo.returned, isEmpty);
    expect(find.text('Write at least 5 characters.'), findsOneWidget);
    await tester.enterText(
      find.descendant(
        of: find.byKey(WorkshopIntakeKeys.reason),
        matching: find.byType(TextField),
      ),
      'Wrong site entered',
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Return').last);
    await tester.pumpAndSettle();
    expect(repo.returned, <String>['a:Wrong site entered']);
  });

  testWidgets('a plate keeps its own order inside an Arabic line',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    await _pump(
      tester,
      _FakeIntake(perms: const WorkshopIntakePermissions(intake: true)),
    );
    await tester.enterText(
      find.descendant(
        of: find.byKey(WorkshopIntakeKeys.asset),
        matching: find.byType(TextField),
      ),
      'TM514',
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    // U+2066 / U+2069 isolate the plate so "4217 HRA" is never drawn as
    // "HRA 4217" in a right-to-left line.
    expect(find.text('Plate: \u20664217 HRA\u2069'), findsOneWidget);
    expect(find.text('Type: \u2066TR-MIXER\u2069'), findsOneWidget);
  });

  testWidgets('add vehicle sends from the phone with a normalised asset code',
      (WidgetTester tester) async {
    tester.view.physicalSize = const Size(1080, 2600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final _FakeIntake repo =
        _FakeIntake(perms: const WorkshopIntakePermissions(intake: true));
    await _pump(tester, repo);
    await tester.scrollUntilVisible(
      find.byKey(WorkshopIntakeKeys.send),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(WorkshopIntakeKeys.send));
    await tester.pumpAndSettle();
    expect(find.text('Enter the asset code.'), findsOneWidget);
    expect(repo.added, isEmpty);
    await tester.enterText(
      find.descendant(
        of: find.byKey(WorkshopIntakeKeys.asset),
        matching: find.byType(TextField),
      ),
      'tm 701',
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Plate: Plate missing in fleet register'), findsOneWidget);
    expect(find.text('Work order GCKR/JC/1819/1126'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byKey(WorkshopIntakeKeys.send),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.byKey(WorkshopIntakeKeys.send));
    await tester.pumpAndSettle();
    expect(repo.added.single['asset_no'], 'TM701');
    expect(repo.added.single['country'], 'KSA');
    expect(repo.added.single['key'], startsWith('phone-'));
    // Filled from the open work order, not typed; the register site is left
    // for the server to fill.
    expect(repo.added.single['complaint'], 'Mixer Accelerator cable');
    expect(repo.added.single['job_card_ref'], 'GCKR/JC/1819/1126');
    expect(repo.added.single['priority'], 'Medium');
    expect(repo.added.single.containsKey('site'), isFalse);
  });

  testWidgets('a code not in the fleet register is refused on the phone', (
    WidgetTester tester,
  ) async {
    final _FakeIntake repo = _FakeIntake(
      perms: const WorkshopIntakePermissions(intake: true),
    );
    await _pump(tester, repo);
    await tester.enterText(
      find.descendant(
        of: find.byKey(WorkshopIntakeKeys.asset),
        matching: find.byType(TextField),
      ),
      'ZZ999',
    );
    await tester.pump(const Duration(milliseconds: 600));
    await tester.pumpAndSettle();
    expect(find.text('Not in the fleet register'), findsOneWidget);
    await tester.tap(find.byKey(WorkshopIntakeKeys.send));
    await tester.pumpAndSettle();
    expect(repo.added, isEmpty);
  });

  test('open items: newest first, converted repair request shown once', () {
    final List<IntakeOpenItem> items = intakeOpenItems(
      repairs: <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 1,
          'rfr_no': 'RFR-1',
          'status': 'submitted',
          'fault_category': 'Brakes',
          'description': 'noise',
          'priority': 'high',
          'reported_at': '2026-11-20',
        },
        <String, dynamic>{
          'id': 2,
          'rfr_no': 'RFR-2',
          'status': 'acknowledged',
          'work_order_no': 'JC-9',
          'reported_at': '2026-11-27',
        },
        <String, dynamic>{
          'id': 3,
          'status': 'rejected',
          'reported_at': '2026-11-28',
        },
      ],
      workOrders: <Map<String, dynamic>>[
        <String, dynamic>{
          'id': 'w',
          'work_order_no': 'JC-9',
          'status': 'In Progress',
          'work_type': 'Repair',
          'opened_at': '2026-11-16',
        },
        <String, dynamic>{
          'id': 'x',
          'work_order_no': 'JC-1',
          'status': 'Closed',
          'opened_at': '2026-11-28',
        },
      ],
    );
    expect(items.map((IntakeOpenItem i) => i.id).toList(), <String>[
      'rr:1',
      'wo:w',
    ]);
    expect(items.first.complaint, 'Brakes: noise');
    expect(items.first.priority, 'High');
  });

  testWidgets('no permission shows the denied state',
      (WidgetTester tester) async {
    await _pump(tester, _FakeIntake(perms: const WorkshopIntakePermissions()));
    expect(
      find.textContaining('Confirm workshop vehicles permission'),
      findsOneWidget,
    );
  });

  testWidgets('renders in Arabic right to left', (WidgetTester tester) async {
    await _pump(tester, _FakeIntake(), locale: const Locale('ar'));
    expect(find.text('بانتظاري'), findsOneWidget);
    expect(
      Directionality.of(tester.element(find.byType(WorkshopIntakeScreen))),
      TextDirection.rtl,
    );
  });
}
