import 'package:flutter_test/flutter_test.dart';
import 'package:tyre_pulse/features/tyre_diagram/data/tyre_service_event_repository.dart';

RecordTyreRotationInput _input({
  String from = 'LHF1',
  String to = 'RHF1',
  String? serial = 'SER1',
  String? asset,
}) =>
    RecordTyreRotationInput(
      fromPosition: from,
      toPosition: to,
      eventDate: DateTime(2026, 11, 29),
      tyreSerial: serial,
      assetNo: asset,
    );

void main() {
  test('rotation issues are codes the screen maps to ARB text', () {
    expect(tyreRotationIssueFor(_input()), isNull);
    expect(
      tyreRotationIssueFor(_input(to: ' ')),
      TyreRotationIssue.missingTarget,
    );
    expect(
      tyreRotationIssueFor(_input(to: 'lhf1')),
      TyreRotationIssue.samePosition,
    );
    expect(
      tyreRotationIssueFor(_input(serial: ' ')),
      TyreRotationIssue.missingIdentity,
    );
    expect(tyreRotationIssueFor(_input(serial: null, asset: 'TM1')), isNull);
  });
}
