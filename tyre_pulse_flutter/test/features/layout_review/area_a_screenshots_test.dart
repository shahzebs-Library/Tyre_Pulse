// Review screenshots of Home, My tasks, Field plan (calendar), Notifications,
// Tyre alerts, Profile, Sync queue, Drafts and Search at 360x800, English
// light and Arabic dark. Not a golden: nothing is compared. Runs only when
// asked, because it needs real host fonts:
//
//   TP_AREA_A_SHOTS=/abs/out/dir TP_AREA_A_TAG=after flutter test \
//     test/features/layout_review/area_a_screenshots_test.dart
//
// Text font: macOS "Arial Unicode" (Latin + Arabic) or TP_SCREENSHOT_FONT,
// registered as Roboto; Material Icons from the Flutter SDK.
import 'dart:async';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/localization/tp_localizations.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/app/theme/tp_theme.dart';
import 'package:tyre_pulse/core/auth/auth_dependency_providers.dart';
import 'package:tyre_pulse/core/auth/auth_profile_repository.dart';
import 'package:tyre_pulse/core/auth/auth_repository.dart';
import 'package:tyre_pulse/core/database/app_database.dart';
import 'package:tyre_pulse/core/database/app_database_provider.dart';
import 'package:tyre_pulse/core/database/query_scope.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/module_registry.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/sync/command_registry.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/alerts/alerts_providers.dart';
import 'package:tyre_pulse/features/alerts/data/alerts_repository.dart';
import 'package:tyre_pulse/features/alerts/domain/tyre_alert.dart';
import 'package:tyre_pulse/features/alerts/presentation/alerts_screen.dart';
import 'package:tyre_pulse/features/calendar/presentation/calendar_screen.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_draft_repository.dart';
import 'package:tyre_pulse/features/checklists/data/checklist_remote_models.dart';
import 'package:tyre_pulse/features/home/domain/home_work.dart';
import 'package:tyre_pulse/features/home/home_providers.dart';
import 'package:tyre_pulse/features/home/presentation/home_screen.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_draft_summary.dart';
import 'package:tyre_pulse/features/inspections/domain/inspection_plan.dart';
import 'package:tyre_pulse/features/my_work/data/my_work_loader.dart';
import 'package:tyre_pulse/features/my_work/domain/my_work_item.dart';
import 'package:tyre_pulse/features/my_work/my_work_providers.dart';
import 'package:tyre_pulse/features/notifications/data/notifications_repository.dart';
import 'package:tyre_pulse/features/notifications/domain/app_notification.dart';
import 'package:tyre_pulse/features/notifications/notifications_providers.dart';
import 'package:tyre_pulse/features/notifications/presentation/notifications_screen.dart';
import 'package:tyre_pulse/features/profile/data/saved_signature_repository.dart';
import 'package:tyre_pulse/features/profile/presentation/profile_screen.dart';
import 'package:tyre_pulse/features/profile/presentation/sync_queue_screen.dart';
import 'package:tyre_pulse/features/profile/profile_providers.dart';
import 'package:tyre_pulse/features/profile/sync_queue_providers.dart';
import 'package:tyre_pulse/features/search/data/global_search_repository.dart';
import 'package:tyre_pulse/features/search/domain/search_result.dart';
import 'package:tyre_pulse/features/search/presentation/global_search_deps.dart';
import 'package:tyre_pulse/features/search/presentation/global_search_screen.dart';
import 'package:tyre_pulse/features/stock_count/domain/stock_item.dart';
import 'package:tyre_pulse/features/stock_count/stock_count_providers.dart';
import 'package:tyre_pulse/features/tasks/data/task_item.dart';
import 'package:tyre_pulse/features/tasks/presentation/tasks_screen.dart';
import 'package:tyre_pulse/features/workshop/data/workshop_repository.dart';

import '../../core/auth/auth_test_support.dart';
import '../../core/database/database_test_support.dart';

final DateTime _now = DateTime(2026, 8, 28, 9, 30);

const AccessState _admin = AccessState(
  role: UserRole.known(RoleId.director),
  isSuperAdmin: true,
);

const WorkspaceContext _ws = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.director),
  effectivePermissions: _admin,
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  companyId: 'org-1',
  tenantId: 'org-1',
  activeCountry: 'UAE',
  currency: 'AED',
  legacySite: 'NHC',
  fullName: 'Mohammed A.',
);

MyWorkGateway _gateway() => MyWorkGateway(
      checklists: () async => const MyWorkChecklistData(
        assignments: <ChecklistAssignmentRecord>[
          ChecklistAssignmentRecord(
            id: 'wash',
            templateId: 't',
            templateName: 'Vehicle washing verification',
            assetNo: 'TM-118',
            site: 'Al Quoz Yard',
            dueDate: '2026-08-26',
          ),
          ChecklistAssignmentRecord(
            id: 'odo',
            templateId: 't',
            templateName: 'Record odometer and hours',
            assetNo: 'BUS-062',
            site: 'Al Quoz Yard',
            dueDate: '2026-08-28',
          ),
          ChecklistAssignmentRecord(
            id: 'later',
            templateId: 't',
            templateName: 'Weekly generator checklist',
            assetNo: 'GEN-021',
            site: 'Jebel Ali',
            dueDate: '2026-08-29',
          ),
          ChecklistAssignmentRecord(
            id: 'done',
            templateId: 't',
            templateName: 'Finished checklist',
            dueDate: '2026-08-28',
            status: 'completed',
          ),
        ],
      ),
      drafts: () async => <ChecklistDraftHeader>[
        ChecklistDraftHeader(
          draftKey: 'draft-1',
          templateId: 't-daily',
          templateName: 'Daily plant and vehicle checklist',
          templateVersion: 1,
          assetNo: 'CP-045',
          filled: 8,
          total: 18,
          updatedAt: DateTime(2026, 8, 28, 9),
        ),
      ],
      workOrders: () async => const <WorkshopJob>[
        WorkshopJob(
          id: 'wo-1',
          workOrderNo: 'WO-2026-1184',
          assetNo: 'WL-027',
          priority: 'High',
        ),
      ],
      correctiveActions: () async => const MyWorkPage<TaskItem>(<TaskItem>[]),
      inspectionPlans: () async => MyWorkPage<InspectionPlan>(
        <InspectionPlan>[
          InspectionPlan(
            id: 'p1',
            assetNo: 'PUMP-014',
            site: 'Al Quoz Yard',
            scheduledDate: DateTime.utc(2026, 8, 28),
            state: InspectionPlanState.due,
            inspectionTime: '13:00',
          ),
        ],
      ),
      checklistApprovals: () async => const MyWorkQueueCount(2),
      inspectionApprovals: () async => const MyWorkQueueCount(5),
    );

final class _Alerts implements AlertsRepository {
  @override
  Future<List<TyreAlert>> listActiveRiskAlerts({String? country}) async =>
      const <TyreAlert>[
        TyreAlert(
          id: 'critical',
          riskLevel: 'Critical',
          assetNo: 'Mixer 2841',
          position: 'R3 O',
          treadDepthMm: 2.8,
          issueDate: '2026-08-28',
        ),
        TyreAlert(
          id: 'high',
          riskLevel: 'High',
          assetNo: 'Wheel Loader 509',
          site: 'Qiddiya G2',
          position: 'FL',
          issueDate: '2026-08-27',
        ),
        TyreAlert(
          id: 'medium',
          riskLevel: 'Medium',
          assetNo: 'TM-118',
          site: 'NHC',
          position: 'R1 I',
          treadDepthMm: 5.1,
          issueDate: '2026-08-25',
        ),
      ];

  @override
  Future<void> acknowledge({
    required TyreAlert alert,
    required String? userId,
    required String? country,
  }) async {}
}

final class _Inbox implements NotificationsRepository {
  @override
  Stream<List<AppNotification>> watchInbox(String userId, {int limit = 100}) =>
      Stream<List<AppNotification>>.value(<AppNotification>[
        AppNotification(
          id: 'n1',
          userId: 'user-1',
          type: 'broadcast',
          title: 'Workshop shift update',
          body: 'Bay 3 is available from 14:00.',
          isRead: false,
          createdAt: DateTime(2026, 8, 28, 8, 30),
        ),
        AppNotification(
          id: 'n2',
          userId: 'user-1',
          type: 'closure_request',
          title: 'Accident closure requested',
          entityType: 'accident',
          entityId: 'accident-2',
          isRead: false,
          createdAt: DateTime(2026, 8, 28, 7, 10),
        ),
        AppNotification(
          id: 'n3',
          userId: 'user-1',
          type: 'approval',
          title: 'Inspection approved',
          body: 'TM-118 inspection was approved.',
          isRead: true,
          createdAt: DateTime(2026, 8, 27, 16, 5),
        ),
      ]);

  @override
  Future<void> markRead(String notificationId) async {}

  @override
  Future<void> markAllRead(String userId) async {}
}

final class _Search implements GlobalSearchRepository {
  @override
  Future<List<AssetSearchResult>> searchAssets(
    String term, {
    required WorkspaceScopeFilter? scope,
  }) async =>
      const <AssetSearchResult>[
        AssetSearchResult(
          assetNo: 'TM514',
          vehicleType: 'Transit mixer',
          site: 'NHC',
        ),
        AssetSearchResult(
          assetNo: 'TM5140',
          vehicleType: 'Transit mixer',
          site: 'DIRIYAH',
        ),
      ];

  @override
  Future<List<TyreSearchResult>> searchTyres(String term) async =>
      const <TyreSearchResult>[];

  @override
  Future<List<WorkOrderSearchResult>> searchWorkOrders(String term) async =>
      const <WorkOrderSearchResult>[];

  @override
  Future<List<InspectionSearchResult>> searchInspections(String term) async =>
      const <InspectionSearchResult>[];
}

final class _Signature implements SavedSignatureRepository {
  @override
  Future<SavedSignatureLookup> lookup() async =>
      const SavedSignatureLookup.none();
  @override
  Future<SavedSignature?> mine() async => null;
  @override
  Future<SavedSignature> save(String signature) async =>
      SavedSignature(value: signature);
  @override
  Future<void> clear() async {}
}

SyncQueueEntry _queued(String id, CommandType type, {String? error}) =>
    SyncQueueEntry(
      id: id,
      wireType: type.wireName,
      commandType: type,
      state: error == null
          ? SyncQueueItemState.waiting
          : SyncQueueItemState.needsAttention,
      queuedAt: DateTime.utc(2026, 8, 28, 6, 30),
      attempts: error == null ? 0 : 3,
      lastError: error,
    );

double _scale = 1;

String? _textFont() {
  final String? env = Platform.environment['TP_SCREENSHOT_FONT'];
  if (env != null && File(env).existsSync()) return env;
  const String mac = '/System/Library/Fonts/Supplemental/Arial Unicode.ttf';
  return File(mac).existsSync() ? mac : null;
}

Future<void> _load(String family, String path) async {
  final ByteData bytes =
      ByteData.view(Uint8List.fromList(File(path).readAsBytesSync()).buffer);
  await (FontLoader(family)..addFont(Future<ByteData>.value(bytes))).load();
}

void main() {
  final String? out = Platform.environment['TP_AREA_A_SHOTS'];
  final String tag = Platform.environment['TP_AREA_A_TAG'] ?? 'after';
  final bool enabled = out != null && out.isNotEmpty && _textFont() != null;

  setUpAll(() async {
    if (!enabled) return;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity'),
        (MethodCall call) async => <String>['wifi'],
      )
      ..setMockMethodCallHandler(
        const MethodChannel('dev.fluttercommunity.plus/connectivity_status'),
        (MethodCall call) async => null,
      );
    final String root = Platform.environment['FLUTTER_ROOT'] ?? '';
    await _load('Roboto', _textFont()!);
    await _load(
      'MaterialIcons',
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
    );
  });

  Future<void> save(WidgetTester tester, GlobalKey shot, String name) async {
    final RenderRepaintBoundary b =
        shot.currentContext!.findRenderObject()! as RenderRepaintBoundary;
    await tester.runAsync(() async {
      final ui.Image image = await b.toImage(pixelRatio: 2);
      final ByteData? png =
          await image.toByteData(format: ui.ImageByteFormat.png);
      Directory(out!).createSync(recursive: true);
      File('$out/${name}_${tag}_$_variant.png')
          .writeAsBytesSync(png!.buffer.asUint8List());
    });
  }

  Future<void> settle(WidgetTester tester) async {
    for (int i = 0; i < 8; i++) {
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 60)),
      );
      await tester.pump(const Duration(milliseconds: 200));
    }
  }

  void phone(WidgetTester tester, {double height = 800}) {
    tester.view
      ..physicalSize = Size(360, height)
      ..devicePixelRatio = 1;
    addTearDown(tester.view.reset);
  }

  List<Override> data() {
    final AppDatabase db = newMemoryDatabase();
    addTearDown(db.close);
    return <Override>[
      appDatabaseProvider.overrideWithValue(db),
      myWorkGatewayProvider.overrideWithValue(_gateway()),
      myWorkClockProvider.overrideWithValue(() => _now),
      myWorkPendingSyncProvider.overrideWith((Ref ref) async => 0),
      unreadNotificationsCountProvider.overrideWithValue(
        const AsyncData<int>(2),
      ),
      alertsRepositoryProvider.overrideWithValue(_Alerts()),
      notificationsRepositoryProvider.overrideWithValue(_Inbox()),
      syncQueueEntriesProvider.overrideWith(
        (Ref ref) => Stream<List<SyncQueueEntry>>.value(<SyncQueueEntry>[
          _queued('q1', CommandType.checklistSubmission),
          _queued(
            'q2',
            CommandType.checklistSubmission,
            error: 'The server refused this record.',
          ),
        ]),
      ),
      syncRunStateProvider.overrideWith(
        (Ref ref) => Stream<SyncRunState>.value(const SyncRunState()),
      ),
      syncQueueOnlineProvider
          .overrideWith((Ref ref) => Stream<bool>.value(true)),
      profileDraftEntriesProvider.overrideWith(
        (Ref ref) async => <ProfileDraftEntry>[
          ProfileDraftEntry(
            kind: ProfileDraftKind.checklist,
            draftKey: 'user-1|tpl-1|TM514',
            assetNo: 'TM514',
            filled: 3,
            total: 10,
            updatedAt: DateTime.utc(2026, 8, 27, 9),
            templateId: 'tpl-1',
            templateName: 'Workshop Daily Checklist',
            site: 'NHC',
          ),
          ProfileDraftEntry(
            kind: ProfileDraftKind.inspection,
            draftKey: 'user-1|MP081',
            assetNo: 'MP081',
            filled: 4,
            total: 14,
            updatedAt: DateTime.utc(2026, 8, 26, 9),
            site: 'DIRIYAH',
            vehicleType: 'PUMPS',
          ),
        ],
      ),
    ];
  }

  List<Override> common() => <Override>[
        accessStateProvider.overrideWithValue(_admin),
        workspaceContextProvider.overrideWithValue(_ws),
        activeCountryProvider.overrideWithValue('UAE'),
        ...data(),
      ];

  Widget wrap(GlobalKey shot, List<Override> overrides, Widget home) =>
      RepaintBoundary(
        key: shot,
        child: ProviderScope(
          overrides: overrides,
          child: MaterialApp(
            debugShowCheckedModeBanner: false,
            locale: _locale,
            theme:
                _brightness == Brightness.dark ? TpTheme.dark : TpTheme.light,
            localizationsDelegates: TpLocalizations.delegates,
            supportedLocales: TpLocalizations.supportedLocales,
            builder: (BuildContext context, Widget? child) => MediaQuery(
              data: MediaQuery.of(context)
                  .copyWith(textScaler: TextScaler.linear(_scale)),
              child: child!,
            ),
            home: home,
          ),
        ),
      );

  Future<void> scrollShot(
    WidgetTester tester,
    GlobalKey shot,
    String name,
  ) async {
    await save(tester, shot, name);
    final Finder list = find.byType(Scrollable).first;
    await tester.drag(list, const Offset(0, -600));
    await settle(tester);
    await save(tester, shot, '${name}_2');
  }

  for (final (String variant, Brightness b, Locale l, double scale)
      in <(String, Brightness, Locale, double)>[
    ('en_light', Brightness.light, const Locale('en'), 1),
    ('ar_dark', Brightness.dark, const Locale('ar'), 1),
    ('en_light_2x', Brightness.light, const Locale('en'), 2),
  ]) {
    void use() {
      _scale = scale;
      _variant = variant;
      _brightness = b;
      _locale = l;
    }

    testWidgets('home $variant', skip: !enabled, (WidgetTester tester) async {
      use();
      phone(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(
          shot,
          <Override>[
            ...common(),
            homeHeaderClockProvider.overrideWithValue(() => _now),
            homePendingSyncCountProvider.overrideWith((Ref ref) async => 2),
            homeLatestInspectionDraftProvider.overrideWith(
              (Ref ref) => Stream<InspectionDraftSummary?>.value(
                InspectionDraftSummary(
                  draftKey: 'user-1::CP045',
                  assetNo: 'CP045',
                  vehicleType: 'Concrete Pump',
                  site: 'NHC',
                  filled: 8,
                  total: 10,
                  updatedAt: _now.subtract(const Duration(minutes: 10)),
                ),
              ),
            ),
            tyreAlertsProvider.overrideWith(
              (Ref ref) async => const <TyreAlert>[
                TyreAlert(
                  id: 'alert-1',
                  riskLevel: 'critical',
                  assetNo: 'CP045',
                  position: 'R1R',
                  site: 'NHC',
                  treadDepthMm: 4.8,
                  issueDate: '2026-08-27',
                ),
              ],
            ),
            homePendingInspectionApprovalsProvider.overrideWith(
              (Ref ref) async => HomePendingApprovals(
                count: 3,
                newestAt: _now.subtract(const Duration(minutes: 25)),
              ),
            ),
            myWorkSnapshotProvider.overrideWith(
              (Ref ref) async =>
                  MyWorkSnapshot(items: const <MyWorkItem>[], loadedAt: _now),
            ),
            stockItemsProvider.overrideWith(
              (Ref ref) async => const <StockItem>[],
            ),
            homeRecentAssetsProvider.overrideWith(
              (Ref ref) async => const <HomeRecentAsset>[],
            ),
          ],
          const HomeScreen(route: HomeRoute()),
        ),
      );
      await settle(tester);
      await scrollShot(tester, shot, 'home');
      // The "All services" menu the hamburger opens.
      await tester.drag(
        find.byType(Scrollable).first,
        const Offset(0, 2000),
      );
      await settle(tester);
      await tester.tap(find.byKey(HomeScreenKeys.action('menu')));
      await settle(tester);
      await scrollShot(tester, shot, 'services');
    });

    testWidgets('tasks $variant', skip: !enabled, (WidgetTester tester) async {
      use();
      phone(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, common(), const TasksScreen(route: TasksRoute())),
      );
      await settle(tester);
      await scrollShot(tester, shot, 'tasks');
    });

    testWidgets('calendar $variant', skip: !enabled,
        (WidgetTester tester) async {
      use();
      phone(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, common(), const CalendarScreen(route: CalendarRoute())),
      );
      await settle(tester);
      await scrollShot(tester, shot, 'calendar');
    });

    testWidgets('notifications $variant', skip: !enabled,
        (WidgetTester tester) async {
      use();
      phone(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, common(), const NotificationsScreen(backFallback: '/')),
      );
      await settle(tester);
      await save(tester, shot, 'notifications');
    });

    testWidgets('alerts $variant', skip: !enabled, (WidgetTester tester) async {
      use();
      phone(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(
        wrap(shot, common(), const AlertsScreen(backFallback: '/')),
      );
      await settle(tester);
      await save(tester, shot, 'alerts');
    });

    testWidgets('sync queue $variant', skip: !enabled,
        (WidgetTester tester) async {
      use();
      phone(tester);
      final GlobalKey shot = GlobalKey();
      await tester.pumpWidget(wrap(shot, common(), const SyncQueueScreen()));
      // No runAsync here: the queue screen's run-state polling never lets a
      // real-time wait return, so it is pumped on the fake clock only.
      for (int i = 0; i < 10; i++) {
        await tester.pump(const Duration(milliseconds: 200));
      }
      await save(tester, shot, 'sync_queue');
    });

    testWidgets('search $variant', skip: !enabled, (WidgetTester tester) async {
      use();
      phone(tester);
      final GlobalKey shot = GlobalKey();
      final AppDatabase db = newMemoryDatabase();
      addTearDown(db.close);
      await tester.pumpWidget(
        wrap(
          shot,
          <Override>[
            ...common(),
            globalSearchRepositoryProvider.overrideWithValue(_Search()),
            cacheDaoProvider.overrideWithValue(db.cacheDao),
          ],
          const GlobalSearchScreen(route: GlobalSearchRoute()),
        ),
      );
      await settle(tester);
      await save(tester, shot, 'search');
      await tester.enterText(find.byType(TextField).first, 'TM514');
      await tester.testTextInput.receiveAction(TextInputAction.search);
      await settle(tester);
      await save(tester, shot, 'search_results');
    });

    testWidgets('profile $variant', skip: !enabled,
        (WidgetTester tester) async {
      use();
      phone(tester);
      final GlobalKey shot = GlobalKey();
      final FakeAuthRepository auth = FakeAuthRepository();
      final FakeProfileRepository profiles = FakeProfileRepository();
      profiles.outcomeByUserId['user-1'] = ProfileFetchSucceeded(
        WorkspaceProfile.fromRow(<String, Object?>{
          'id': 'user-1',
          'role': 'Manager',
          'country': const <String>['ALL'],
          'sites': const <String>['ALL'],
          'org_id': 'org-1',
          'organisation_id': 'org-1',
          'is_super_admin': false,
          'approved': true,
          'locked': false,
          'site': 'NHC',
          'full_name': 'Amina Yusuf',
          'employee_id': 'EMP-1048',
        }),
      );
      final ProviderContainer c = ProviderContainer(
        overrides: <Override>[
          ...authTestOverrides(
            auth: auth,
            profiles: profiles,
            versionGate: FakeVersionGateRepository(),
            secureStore: FakeSecureStore(),
            foreground: FakeForegroundSignal(),
            restoreTimeout: const Duration(seconds: 5),
          ),
          ...data(),
          profilePendingSyncCountProvider.overrideWith(
            (Ref ref) => Stream<int>.value(2),
          ),
          currentAppVersionProvider.overrideWithValue('2.0.0'),
          profileDraftCountProvider.overrideWith((Ref ref) async => 2),
          savedSignatureRepositoryProvider.overrideWithValue(_Signature()),
          allowedModulesProvider.overrideWithValue(const <ModuleKey>{
            ModuleKey.inspect,
            ModuleKey.checklists,
          }),
          myWorkSnapshotProvider.overrideWith(
            (Ref ref) async =>
                MyWorkSnapshot(items: const <MyWorkItem>[], loadedAt: _now),
          ),
        ],
      );
      addTearDown(c.dispose);
      auth.emit(const AuthSessionSignal(userId: 'user-1'));
      await tester.pumpWidget(
        RepaintBoundary(
          key: shot,
          child: UncontrolledProviderScope(
            container: c,
            child: MaterialApp(
              debugShowCheckedModeBanner: false,
              locale: _locale,
              theme:
                  _brightness == Brightness.dark ? TpTheme.dark : TpTheme.light,
              localizationsDelegates: TpLocalizations.delegates,
              supportedLocales: TpLocalizations.supportedLocales,
              home: const ProfileScreen(route: ProfileRoute()),
            ),
          ),
        ),
      );
      await settle(tester);
      await scrollShot(tester, shot, 'profile');
    });
  }
}

String _variant = 'en_light';
Brightness _brightness = Brightness.light;
Locale _locale = const Locale('en');
