/// Runs independent reads at the same time without changing what a caller
/// sees when one of them fails.
///
/// A screen that loads several independent tables one after another pays one
/// network round trip per table. Starting them together pays roughly one.
/// The catch is error behaviour: the old sequential code surfaced the FIRST
/// failure in source order and never even issued the later reads.
///
/// [settleAll] waits for every future to finish and swallows the failure, so
/// no read is left with an unhandled error. The caller then `await`s each
/// future again, in its original order - an already-finished future answers
/// at once, and the first failure in that order is the one rethrown, exactly
/// as before.
///
/// ```dart
/// final Future<A> a = readA();
/// final Future<B> b = readB();
/// await settleAll(<Future<Object?>>[a, b]);
/// final A first = await a; // rethrows a's failure first, as the old code did
/// final B second = await b;
/// ```
library;

/// Waits for every future in [futures] to complete, ignoring failures.
///
/// Each failure is still delivered to whoever awaits that future afterwards.
Future<void> settleAll(Iterable<Future<Object?>> futures) async {
  try {
    await Future.wait<Object?>(futures);
  } on Object {
    // Deliberate: every future is awaited again by the caller, in order, and
    // that is where its failure is surfaced.
  }
}
