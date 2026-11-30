// The number pad used through real screens on a small phone: a part quantity
// and a meter reading typed on the pad are what the job sends, and the pad on a
// mixed search filters the list.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/design_system/design_system.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_completion_service.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_photo_capture.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_repository.dart';
import 'package:tyre_pulse/features/workshop/domain/workshop_completion.dart';
import 'package:tyre_pulse/features/workshop/presentation/workshop_completion_sheet.dart';
import 'package:tyre_pulse/features/workshop/presentation/workshop_copy.dart';
import 'package:tyre_pulse/features/workshop_status/data/workshop_status_repository.dart';
import 'package:tyre_pulse/features/workshop_status/domain/workshop_status_record.dart';
import 'package:tyre_pulse/features/workshop_status/presentation/workshop_status_list_screen.dart';
import 'package:tyre_pulse/features/workshop_status/workshop_status_providers.dart';

const String _sig = 'data:image/png;base64,'
    'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==';

final class _Picker implements WorkshopPhotoPicker {
  @override
  Future<String?> capture(WorkshopPhotoSource source) async => '/tmp/a.jpg';

  @override
  Future<void> discard(String localPath) async {}
}

final class _StatusRepo implements WorkshopStatusRepository {
  @override
  Future<WorkshopStatusList> listActive({String? country}) async =>
      WorkshopStatusList(
        records: <WorkshopStatusRecord>[
          WorkshopStatusRecord.fromRow(const <String, dynamic>{
            'id': 'r1',
            'asset_no': 'TM514',
            'site': 'NHC',
            'responsible_user_id': 'me',
            'updated_at': '2026-10-07T08:12:33+00:00',
          }),
          WorkshopStatusRecord.fromRow(const <String, dynamic>{
            'id': 'r2',
            'asset_no': 'MP200',
            'site': 'RUMAH',
            'responsible_user_id': 'me',
            'updated_at': '2026-10-07T08:00:00+00:00',
          }),
        ],
        truncated: false,
      );

  @override
  Future<WorkshopStatusRecord?> fetch(String id) async => null;

  @override
  Future<WorkshopStatusPermissions> myPermissions() async =>
      const WorkshopStatusPermissions(view: true, update: true);

  @override
  Future<void> update({
    required String recordId,
    required Map<String, String?> patch,
    required String? expectedUpdatedAt,
  }) async {}
}

Widget _app(Widget home) => MaterialApp(
      theme: TpTheme.light,
      locale: const Locale('en'),
      supportedLocales: TpLocalizations.supportedLocales,
      localizationsDelegates: TpLocalizations.delegates,
      home: home,
    );

void _smallPhone(WidgetTester tester) {
  tester.view
    ..physicalSize = const Size(360, 690)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _type(WidgetTester tester, String digits) async {
  for (final String d in digits.split('')) {
    await tester.tap(find.byKey(TpNumberPadKeys.digit(int.parse(d))));
    await tester.pump();
  }
  await tester.tap(find.byKey(TpNumberPadKeys.done));
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder target) async {
  // The job sheet is a lazy list: bring the row into being before tapping it.
  if (target.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      target,
      200,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('quantity and hours typed on the pad are what the job sends', (
    WidgetTester tester,
  ) async {
    _smallPhone(tester);
    WorkshopCompletionDraft? sent;
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          numberInputModeStoreProvider
              .overrideWithValue(InMemoryNumberInputModeStore()),
        ],
        child: _app(
          Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () async {
                sent = await showWorkshopCompletionSheet(
                  context: context,
                  copy: WorkshopCopy.of(context),
                  job: const WorkshopJob(
                    id: 'wo-1',
                    workOrderNo: 'JC-1',
                    assetNo: 'TM514',
                  ),
                  picker: _Picker(),
                  requestedParts: Future<List<WorkshopPartUsed>>.value(
                    const <WorkshopPartUsed>[],
                  ),
                  meters: Future<WorkshopAssetMeters>.value(
                    const WorkshopAssetMeters(hasKm: true, hasHours: true),
                  ),
                  initial: const WorkshopCompletionDraft(signature: _sig),
                  onDraftChanged: (_) {},
                );
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();

    await _tap(
      tester,
      find.byKey(WorkshopCompletionKeys.quickPick('replaced')),
    );
    await _tap(tester, find.byKey(WorkshopCompletionKeys.partName));
    await tester.enterText(
      find.byKey(WorkshopCompletionKeys.partName),
      'Seal',
    );
    await _tap(tester, find.byKey(WorkshopCompletionKeys.partQty));
    expect(find.byKey(TpNumberPadKeys.sheet), findsOneWidget);
    // The box starts at 1, so it is deleted first, as with a keyboard.
    await tester.tap(find.byKey(TpNumberPadKeys.backspace));
    await tester.pump();
    await _type(tester, '3');
    await _tap(tester, find.byKey(WorkshopCompletionKeys.addPart));

    await _tap(tester, find.byKey(WorkshopCompletionKeys.afterCamera));
    await _tap(tester, find.byKey(WorkshopCompletionKeys.hours));
    expect(find.byKey(TpNumberPadKeys.sheet), findsOneWidget);
    await _type(tester, '4130');
    expect(find.byKey(TpNumberPadKeys.sheet), findsNothing);
    expect(find.text('4130'), findsOneWidget);

    await _tap(tester, find.byKey(WorkshopCompletionKeys.submit));
    expect(sent?.engineHours, 4130);
    expect(sent?.parts.single.name, 'Seal');
    expect(sent?.parts.single.qty, 3);
    // The reading that was not entered stays blank, never zero.
    expect(sent?.km, isNull);
    expect(tester.takeException(), isNull);
  });

  testWidgets('the pad on the vehicle search filters the list', (
    WidgetTester tester,
  ) async {
    _smallPhone(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          searchInputModeStoreProvider
              .overrideWithValue(InMemoryNumberInputModeStore()),
          workshopStatusRepositoryProvider.overrideWithValue(_StatusRepo()),
          workshopStatusUserIdProvider.overrideWithValue('me'),
          workshopStatusClockProvider
              .overrideWithValue(() => DateTime(2026, 10, 7, 15)),
        ],
        child: _app(
          const WorkshopStatusListScreen(route: WorkshopStatusRoute()),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byKey(WorkshopStatusKeys.row('r1')), findsOneWidget);

    await _tap(
      tester,
      find.descendant(
        of: find.byKey(WorkshopStatusKeys.search),
        matching: find.byKey(TpNumberFieldKeys.openPad),
      ),
    );
    expect(find.byKey(TpNumberPadKeys.sheet), findsOneWidget);
    await _type(tester, '514');

    expect(find.byKey(TpNumberPadKeys.sheet), findsNothing);
    expect(
      find.descendant(
        of: find.byKey(WorkshopStatusKeys.search),
        matching: find.text('514'),
      ),
      findsOneWidget,
    );
    expect(find.byKey(WorkshopStatusKeys.row('r1')), findsOneWidget);
    expect(find.byKey(WorkshopStatusKeys.row('r2')), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
