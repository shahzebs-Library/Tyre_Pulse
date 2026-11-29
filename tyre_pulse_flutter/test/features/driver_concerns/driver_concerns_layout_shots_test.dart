// Review screenshots of the Driver Concerns screens (my concerns list, raise
// form, case detail), EN light and AR dark at 360dp. Not a golden. Runs only
// with TP_LAYOUT_SHOTS set (see ../layout_shots/shot_harness.dart).
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/driver_concerns/data/driver_concern_repository.dart';
import 'package:tyre_pulse/features/driver_concerns/domain/driver_concern_rules.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/concern_detail_screen.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/my_concerns_screen.dart';
import 'package:tyre_pulse/features/driver_concerns/presentation/raise_concern_screen.dart';

import '../layout_shots/shot_harness.dart';

final DateTime _now = DateTime.now();

final List<DriverConcern> _rows = <DriverConcern>[
  DriverConcern(
    id: 'c1',
    caseNo: 'DC-2026-0041',
    category: 'pay',
    subtype: 'salary_late',
    status: 'in_review',
    level: 'supervisor',
    sensitive: false,
    version: 2,
    createdAt: _now.subtract(const Duration(days: 2)),
    acknowledgedAt: _now.subtract(const Duration(days: 1)),
    dueAt: _now.subtract(const Duration(hours: 3)),
  ),
  DriverConcern(
    id: 'c2',
    caseNo: 'DC-2026-0038',
    category: 'housing',
    subtype: 'accommodation',
    status: 'outcome_shared',
    level: 'incharge',
    sensitive: false,
    version: 4,
    createdAt: _now.subtract(const Duration(days: 6)),
    acknowledgedAt: _now.subtract(const Duration(days: 5)),
    dueAt: _now.add(const Duration(hours: 6)),
  ),
  DriverConcern(
    id: 'c3',
    caseNo: 'DC-2026-0020',
    category: 'leave',
    subtype: 'annual_leave',
    status: 'accepted',
    level: 'supervisor',
    sensitive: false,
    version: 6,
    createdAt: _now.subtract(const Duration(days: 20)),
  ),
];

final ConcernDetail _detail = ConcernDetail(
  concern: DriverConcern(
    id: 'c2',
    caseNo: 'DC-2026-0038',
    category: 'housing',
    subtype: 'accommodation',
    status: 'outcome_shared',
    level: 'incharge',
    sensitive: false,
    version: 4,
    originalText:
        'The air conditioner in room 12 has not worked for a week. It is too '
        'hot to sleep after the night shift.',
    outcomeText:
        'A technician will replace the unit on Thursday. Until then you can '
        'use room 15.',
    outcomeSeenAt: _now.subtract(const Duration(hours: 2)),
    createdAt: _now.subtract(const Duration(days: 6)),
    dueAt: _now.add(const Duration(hours: 6)),
  ),
  events: <ConcernEvent>[
    ConcernEvent(
      seq: 1,
      type: 'raised',
      at: _now.subtract(const Duration(days: 6)),
    ),
    ConcernEvent(
      seq: 2,
      type: 'acknowledged',
      at: _now.subtract(const Duration(days: 5)),
    ),
    ConcernEvent(
      seq: 3,
      type: 'escalated',
      note: 'No answer in time',
      at: _now.subtract(const Duration(days: 3)),
    ),
    ConcernEvent(
      seq: 4,
      type: 'approved',
      at: _now.subtract(const Duration(days: 1)),
    ),
  ],
  isDriver: true,
  myRank: 0,
);

final class _Repo implements DriverConcernRepository {
  @override
  Future<List<DriverConcern>> list() async => _rows;
  @override
  Future<ConcernDetail> get(String id) async => _detail;
  @override
  Future<List<ConcernDraft>> pending() async => <ConcernDraft>[
        ConcernDraft(
          category: 'safety',
          subtype: 'unsafe_vehicle',
          text: 'Brakes pull to the left',
          lang: 'en',
          clientUuid: 'p1',
        ),
      ];
  @override
  Future<int> flushOutbox() async => 0;
  @override
  Future<String?> signedPhotoUrl(String path) async => null;
  @override
  dynamic noSuchMethod(Invocation invocation) => Future<void>.value();
}

List<Override> _overrides() => <Override>[
      driverConcernRepositoryProvider.overrideWithValue(_Repo()),
    ];

void main() {
  setUpAll(loadLayoutShotFonts);

  layoutShot(
    'driver_concerns_list',
    overrides: _overrides,
    home: () => const MyConcernsScreen(),
  );
  layoutShot(
    'driver_concerns_raise',
    overrides: _overrides,
    home: () => const RaiseConcernScreen(),
    height: 1100,
    before: (WidgetTester tester) async {
      await tester.tap(find.byKey(RaiseConcernKeys.category('treatment')));
    },
  );
  layoutShot(
    'driver_concerns_detail',
    overrides: _overrides,
    home: () => const ConcernDetailScreen(concernId: 'c2'),
    height: 1400,
  );
}
