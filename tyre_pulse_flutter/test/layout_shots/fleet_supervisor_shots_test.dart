import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/fleet_supervisor/fleet_supervisor_providers.dart';
import 'package:tyre_pulse/features/fleet_supervisor/presentation/my_drivers_screen.dart';

import '../features/fleet_supervisor/fake_fleet_team_repository.dart';
import 'shot_harness.dart';

void main() {
  setUpAll(loadShotFonts);

  testWidgets('my drivers', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'fleet_supervisor_drivers',
      overrides: [
        fleetTeamRepositoryProvider
            .overrideWithValue(FakeFleetTeamRepository()),
      ],
      home: () => const MyDriversScreen(),
    );
  });
}
