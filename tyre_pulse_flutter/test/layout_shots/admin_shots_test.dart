import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/permissions/permission_providers.dart';
import 'package:tyre_pulse/features/admin/admin_providers.dart';
import 'package:tyre_pulse/features/admin/presentation/admin_access_screen.dart';
import 'package:tyre_pulse/features/admin/presentation/admin_ai_chat_screen.dart';
import 'package:tyre_pulse/features/admin/presentation/admin_hub_screen.dart';

import '../features/admin/admin_test_support.dart';
import 'shot_harness.dart';

List<Override> _o() => <Override>[
      adminRepositoryProvider.overrideWithValue(
        FakeAdminRepository(users: const [alice, bilal]),
      ),
      accessStateProvider.overrideWithValue(superAdmin),
    ];

void main() {
  setUpAll(loadShotFonts);
  testWidgets('admin hub', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'admin_hub',
      overrides: _o(),
      home: () => const AdminHubScreen(route: AdminConsoleRoute()),
    );
  });
  testWidgets('admin access', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'admin_access',
      size: const Size(390, 1200),
      overrides: _o(),
      home: () => const AdminAccessScreen(route: AdminAccessRoute()),
    );
  });
  testWidgets('admin ai chat', (WidgetTester tester) async {
    if (!shotsEnabled) return;
    await shoot(
      tester,
      name: 'admin_ai',
      overrides: _o(),
      home: () => const AdminAiChatScreen(route: AdminAiChatRoute()),
    );
  });
}
