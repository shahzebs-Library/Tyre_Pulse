import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/workspace/workspace_providers.dart';
import 'package:tyre_pulse/features/management/data/management_repository.dart';
import 'package:tyre_pulse/features/management/domain/management_models.dart';
import 'package:tyre_pulse/features/management/management_providers.dart';
import 'package:tyre_pulse/features/management/presentation/management_screens.dart';

import 'shot_harness.dart';

void main() {
  setUpAll(loadShotFonts);

  testWidgets('management screens', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    final _ManagementRepository repository = _ManagementRepository();
    final List<Override> o = <Override>[
      managementRepositoryProvider.overrideWithValue(repository),
      activeCountryProvider.overrideWithValue('Saudi Arabia'),
      activeCurrencyProvider.overrideWithValue('SAR'),
    ];
    await shoot(
      tester,
      name: 'management_overview',
      overrides: o,
      home: () => const OverviewScreen(route: OverviewRoute()),
    );
    await shoot(
      tester,
      name: 'management_analytics',
      overrides: o,
      home: () => const AnalyticsScreen(route: AnalyticsRoute()),
    );
    await shoot(
      tester,
      name: 'management_reports',
      overrides: o,
      home: () => const ReportsScreen(route: ReportsRoute()),
    );
    await shoot(
      tester,
      name: 'management_team',
      overrides: o,
      home: () => const TeamScreen(route: TeamRoute()),
    );
  });
}

final class _ManagementRepository implements ManagementRepository {
  final List<int> analyticsPeriods = <int>[];
  final List<String?> analyticsSites = <String?>[];
  final List<int> reportPeriods = <int>[];

  @override
  Future<FleetAnalytics> analytics({
    String? country,
    String? site,
    DateTime? from,
    DateTime? to,
  }) async {
    analyticsPeriods.add(to!.difference(from!).inDays);
    analyticsSites.add(site);
    return const FleetAnalytics(
      tyresTotal: 18,
      tyresCritical: 2,
      tyresHigh: 4,
      vehiclesTotal: 6,
      inspections30d: 11,
      openActions: 3,
      tyreSpend: 42000,
      byRisk: <MetricSlice>[
        MetricSlice(label: 'Critical', count: 2),
        MetricSlice(label: 'High', count: 4),
        MetricSlice(label: 'Healthy', count: 12),
      ],
      bySite: <MetricSlice>[
        MetricSlice(label: 'Qiddiya', count: 12),
        MetricSlice(label: 'Diriyah', count: 6),
      ],
      byBrand: <MetricSlice>[
        MetricSlice(label: 'Michelin', count: 10),
        MetricSlice(label: 'Bridgestone', count: 8),
      ],
      sites: <String>['Qiddiya', 'Diriyah'],
    );
  }

  @override
  Future<ExecutiveSnapshot> report({
    String? country,
    String? site,
    required DateTime from,
    required DateTime to,
  }) async {
    reportPeriods.add(to.difference(from).inDays);
    return ExecutiveSnapshot(
      available: true,
      company: 'TyrePulse Saudi Arabia',
      generatedAt: DateTime(2026, 8, 31),
      kpis: const <String, num>{'fleet': 6, 'open_accidents': 2},
      cost: const <String, num?>{
        'tyre_cost': 42000,
        'maintenance_cost': 8400,
        'cost_per_m3': null,
      },
      breakdowns: const <String, List<MetricSlice>>{
        'accidents_by_site': <MetricSlice>[
          MetricSlice(label: 'Qiddiya', count: 2),
        ],
      },
    );
  }

  @override
  Future<List<TeamMember>> team() async => const <TeamMember>[
        TeamMember(
          id: 'fatima',
          fullName: 'Fatima Ali',
          role: 'Insurance',
          site: 'Head Office',
          approved: true,
        ),
        TeamMember(
          id: 'vinay',
          fullName: 'Vinay Kumar',
          role: 'Workshop Engineer',
          site: 'Qiddiya',
          approved: false,
        ),
      ];
}
