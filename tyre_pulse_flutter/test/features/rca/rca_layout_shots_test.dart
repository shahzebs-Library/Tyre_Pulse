// Review screenshots of the Root Cause Analysis screen (layout pass). Not a
// golden. Runs only with TP_LAYOUT_SHOTS set; see
// test/features/layout_shots/shot_harness.dart.
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/misc.dart' show Override;
import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/app/router/routes.dart';
import 'package:tyre_pulse/core/workspace/workspace_context.dart';
import 'package:tyre_pulse/features/rca/data/rca_repository.dart';
import 'package:tyre_pulse/features/rca/domain/rca_record.dart';
import 'package:tyre_pulse/features/rca/presentation/rca_screen.dart';
import 'package:tyre_pulse/features/rca/rca_providers.dart';

import '../layout_shots/shot_harness.dart';

final class _Repo implements RcaRepository {
  @override
  Future<List<RcaRecord>> listRecent({String? country}) async =>
      const <RcaRecord>[
        RcaRecord(
          id: 'r1',
          assetNo: 'TM514',
          tyreSerial: 'YLY59042',
          brand: 'Triangle',
          site: 'NHC',
          failureDate: '2026-11-24',
          kmAtFailure: 84990,
          rootCause:
              'Sidewall cut from rebar on the batching plant ramp; tyre ran '
              'under-inflated for two days before the driver reported it.',
          contributingFactors: <String>[
            'Under-inflation',
            'Road hazard',
            'Driver behaviour',
          ],
        ),
        RcaRecord(
          id: 'r2',
          assetNo: 'CP-3012',
          site: 'Diriyah',
          failureDate: '2026-11-18',
          rootCause: 'Irregular shoulder wear from misalignment.',
          contributingFactors: <String>['Misalignment'],
        ),
        RcaRecord(
          id: 'r3',
          assetNo: 'WL-0509',
          brand: 'Bridgestone',
          rootCause: 'Tread worn to the legal limit.',
        ),
      ];

  @override
  Future<void> submit({
    required WorkspaceContext workspace,
    required SubmitRcaInput input,
  }) async {}
}

List<Override> _overrides() => <Override>[
      rcaRepositoryProvider.overrideWithValue(_Repo()),
    ];

Widget _home() => const RcaScreen(route: RcaRoute());

void main() {
  setUpAll(loadLayoutShotFonts);

  layoutShot('rca_list', overrides: _overrides, home: _home);
  layoutShot(
    'rca_form',
    overrides: _overrides,
    home: _home,
    height: 1400,
    before: (WidgetTester tester) async {
      await tester.tap(find.byKey(const Key('rca.add')));
    },
  );
}
