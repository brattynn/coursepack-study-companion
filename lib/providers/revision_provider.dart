import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A simple counter bumped after any write to persisted progress data.
/// Providers that read from [ProgressRepository] watch this so they
/// recompute after saves/resets, without duplicating Hive's data in memory.
class RevisionNotifier extends StateNotifier<int> {
  RevisionNotifier() : super(0);

  void bump() => state++;
}

final progressRevisionProvider = StateNotifierProvider<RevisionNotifier, int>(
  (ref) => RevisionNotifier(),
);
