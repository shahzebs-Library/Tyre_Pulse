import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:tyre_pulse/core/network/supabase_error_mapper.dart';
import 'package:tyre_pulse/features/washing/data/wash_repository.dart';

void main() {
  const String full = 'id,status,verification_status';
  const String base = 'id,status';

  test('falls back to base columns on a missing-column refusal', () async {
    final List<String> asked = <String>[];
    final result = await readWithWashColumnFallback<List<int>>(
      (String columns) async {
        asked.add(columns);
        if (columns == full) {
          throw classifySupabaseError(
            const PostgrestException(message: 'column missing', code: '42703'),
          );
        }
        return <int>[1, 2];
      },
      full: full,
      base: base,
    );
    expect(asked, <String>[full, base]);
    expect(result.columns, base);
    expect(result.rows, <int>[1, 2]);
  });

  test('PGRST204 also falls back', () async {
    final result = await readWithWashColumnFallback<int>(
      (String columns) async {
        if (columns == full) {
          throw const PostgrestException(message: 'x', code: 'PGRST204');
        }
        return 7;
      },
      full: full,
      base: base,
    );
    expect(result.columns, base);
  });

  test('any other failure is rethrown, never hidden', () async {
    final List<String> asked = <String>[];
    final SupabaseFailure failure = classifySupabaseError(
      const PostgrestException(message: 'denied', code: '42501'),
    );
    await expectLater(
      readWithWashColumnFallback<int>(
        (String columns) async {
          asked.add(columns);
          throw failure;
        },
        full: full,
        base: base,
      ),
      throwsA(same(failure)),
    );
    expect(asked, <String>[full]);
  });

  test('a missing table is not treated as a missing column', () {
    expect(
      isWashMissingColumn(
        const PostgrestException(message: 'x', code: '42P01'),
      ),
      isFalse,
    );
    expect(isWashMissingColumn(StateError('offline')), isFalse);
  });
}
