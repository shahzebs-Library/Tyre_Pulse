// Review screenshots of the Driver Workspace (driver list, one driver with
// charges / fines / assignments) and a charge detail, EN light and AR dark at
// 360dp. Not a golden. Runs only with TP_LAYOUT_SHOTS set.
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/core/permissions/access_resolver.dart';
import 'package:tyre_pulse/core/permissions/roles.dart';
import 'package:tyre_pulse/core/storage/storage_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/core/workspace/workspace_scope.dart';
import 'package:tyre_pulse/features/driver_workspace/data/driver_charge_repository.dart';
import 'package:tyre_pulse/features/driver_workspace/data/driver_workspace_repository.dart';
import 'package:tyre_pulse/features/driver_workspace/domain/driver_charge.dart';
import 'package:tyre_pulse/features/driver_workspace/domain/driver_workspace.dart';
import 'package:tyre_pulse/features/driver_workspace/presentation/driver_charges_panel.dart';
import 'package:tyre_pulse/features/driver_workspace/presentation/driver_workspace_panel.dart';

import '../layout_shots/shot_harness.dart';

const WorkspaceContext _ws = WorkspaceContext(
  userId: 'user-1',
  role: UserRole.known(RoleId.manager),
  effectivePermissions: AccessState(role: UserRole.known(RoleId.manager)),
  countryScope: CountryScope.none,
  siteScope: SiteScope.none,
  tenantId: 'org-1',
  companyId: 'org-1',
  activeCountry: 'KSA',
  fullName: 'Demo Manager',
);

const List<DriverRow> _drivers = <DriverRow>[
  <String, Object?>{
    'id': 'd1',
    'driver_name': 'Imran Khan',
    'driver_id': 'DRV-1042',
    'site': 'DEMO YARD',
    'open_fines': 2,
    'awaiting_response': 1,
  },
  <String, Object?>{
    'id': 'd2',
    'driver_name': 'Rashid Ali',
    'driver_id': 'DRV-0977',
    'site': 'NORTH PLANT',
    'open_fines': 0,
    'awaiting_response': 0,
  },
  <String, Object?>{
    'id': 'd3',
    'driver_name': 'Samuel Okoro',
    'driver_id': 'DRV-1110',
    'site': 'DEMO YARD',
    'open_fines': 1,
    'awaiting_response': 0,
  },
];

const DriverRow _driverData = <String, Object?>{
  'can_manage': true,
  'can_review': true,
  'driver': <String, Object?>{
    'id': 'd1',
    'driver_name': 'Imran Khan',
    'driver_id': 'DRV-1042',
    'country': 'KSA',
    'site': 'DEMO YARD',
  },
  'balances': <DriverRow>[
    <String, Object?>{'outstanding': 750, 'currency': 'SAR'},
  ],
  'fines': <DriverRow>[
    <String, Object?>{
      'id': 'f1',
      'version': 1,
      'notice_reference': 'RTA-55120',
      'amount': 500,
      'currency': 'SAR',
      'status': 'open',
      'response_status': 'awaiting_response',
      'paid_amount': 0,
      'authority': 'Traffic police',
      'asset_no': 'TM514',
      'incident_at': '2026-11-20',
      'evidence': <DriverRow>[],
      'responses': <DriverRow>[],
    },
  ],
  'assignments': <DriverRow>[
    <String, Object?>{
      'asset_no': 'TM514',
      'supervisor_name': 'Ahmed Saleh',
      'manager_name': 'Demo Manager',
      'starts_at': '2026-09-01',
      'ends_at': null,
    },
    <String, Object?>{
      'asset_no': 'TM402',
      'supervisor_name': 'Ahmed Saleh',
      'manager_name': null,
      'starts_at': '2026-03-01',
      'ends_at': '2026-08-31',
      'reason': 'Vehicle moved to the north plant',
    },
  ],
  'work': <DriverRow>[
    <String, Object?>{'title': 'Daily walk-around check', 'status': 'open'},
  ],
  'records': <DriverRow>[],
  'events': <DriverRow>[],
};

final class _WsRepo implements DriverWorkspaceRepository {
  @override
  Future<DriverWorkspaceSnapshot> load(String owner, String? driverId) async =>
      DriverWorkspaceSnapshot(
        data: driverId == null
            ? const <String, Object?>{
                'can_manage': true,
                'can_review': true,
                'drivers': _drivers,
              }
            : _driverData,
      );
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

DriverRow _charge(
  String id,
  String no,
  String category,
  num amount,
  String status,
  String asset,
) =>
    <String, Object?>{
      'id': id,
      'charge_no': no,
      'category': category,
      'amount': amount,
      'currency': 'SAR',
      'deducted_amount': 0,
      'status': status,
      'asset_no': asset,
    };

final DriverRow _detail = <String, Object?>{
  'access': 'driver',
  'actions': <String>['charge_respond'],
  'charge': <String, Object?>{
    'id': 'c1',
    'driver_id': 'd1',
    'charge_no': 'DC-2026-00001',
    'version': 3,
    'category': 'traffic_fine',
    'source_type': 'driver_fine',
    'source_summary': <String, Object?>{'label': 'RTA-55120'},
    'amount': 250,
    'currency': 'SAR',
    'deducted_amount': 0,
    'status': 'notified',
    'basis': 'Speeding fine while assigned to TM514.',
    'asset_no': 'TM514',
    'incident_at': '2026-11-20T08:15:00Z',
    'created_at': '2026-11-21T10:00:00Z',
    'notified_at': '2026-11-21T10:05:00Z',
    'country': 'KSA',
  },
  'driver': <String, Object?>{'driver_name': 'Imran Khan'},
  'evidence': <DriverRow>[
    <String, Object?>{
      'id': 'e1',
      'kind': 'notice',
      'label': 'Traffic notice',
      'created_at': '2026-11-21T10:00:00Z',
    },
  ],
  'signatures': <DriverRow>[],
  'decisions': <DriverRow>[],
  'appeal': null,
  'instalments': <DriverRow>[],
  'events': <DriverRow>[],
  'statements': <String, Object?>{},
  'settings': <String, Object?>{'cap_pct': 20, 'appeal_window_days': 7},
};

final class _ChargeRepo implements DriverChargeRepository {
  @override
  Future<DriverChargePage> list({
    required String driverId,
    int offset = 0,
  }) async =>
      DriverChargePage(
        rows: <DriverRow>[
          _charge(
            'c1',
            'DC-2026-00001',
            'traffic_fine',
            250,
            'notified',
            'TM514',
          ),
          _charge(
            'c2',
            'DC-2026-00007',
            'accident_damage',
            500,
            'scheduled',
            'TM514',
          ),
          _charge(
            'c3',
            'DC-2025-00140',
            'traffic_fine',
            150,
            'deducted',
            'TM402',
          ),
        ],
        hasMore: false,
      );
  @override
  Future<DriverChargeDetail> detail(String chargeId) async =>
      DriverChargeDetail(_detail);
  @override
  Future<DriverRow> command(
    String action,
    DriverRow payload,
    String requestId,
  ) async =>
      <String, Object?>{};
}

List<Override> _overrides() => <Override>[
      workspaceContextProvider.overrideWithValue(_ws),
      driverWorkspaceRepositoryProvider.overrideWithValue(_WsRepo()),
      driverChargeRepositoryProvider.overrideWithValue(_ChargeRepo()),
      privateStorageImageUrlProvider.overrideWith(
        (Ref ref, String reference) async => throw StateError('offline'),
      ),
    ];

void main() {
  setUpAll(loadLayoutShotFonts);

  layoutShot(
    'driver_workspace_drivers',
    overrides: _overrides,
    home: () => const DriverWorkspacePanel(),
  );
  layoutShot(
    'driver_workspace_driver',
    overrides: _overrides,
    home: () => const DriverWorkspacePanel(),
    height: 1800,
    before: (WidgetTester tester) async {
      await tester.tap(find.textContaining('Imran Khan').first);
    },
  );
  layoutShot(
    'driver_charge_detail',
    overrides: _overrides,
    home: () => const DriverChargeDetailScreen(chargeId: 'c1'),
    height: 1500,
  );
}
