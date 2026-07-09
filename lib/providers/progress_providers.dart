import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quiz_attempt.dart';
import '../models/quiz_session.dart';
import '../models/topic_progress.dart';
import 'core_providers.dart';
import 'revision_provider.dart';

final topicProgressMapProvider = Provider<Map<String, TopicProgress>>((ref) {
  ref.watch(progressRevisionProvider);
  return ref.watch(progressRepositoryProvider).getAllTopicProgress();
});

final topicProgressProvider = Provider.family<TopicProgress, String>((ref, topicId) {
  final map = ref.watch(topicProgressMapProvider);
  return map[topicId] ?? TopicProgress.initial(topicId);
});

final allAttemptsProvider = Provider<List<QuizAttempt>>((ref) {
  ref.watch(progressRevisionProvider);
  return ref.watch(progressRepositoryProvider).getAllAttempts();
});

final attemptsForTopicProvider = Provider.family<List<QuizAttempt>, String>((ref, topicId) {
  return ref.watch(allAttemptsProvider).where((a) => a.topicId == topicId).toList();
});

final allSessionsProvider = Provider<List<QuizSession>>((ref) {
  ref.watch(progressRevisionProvider);
  return ref.watch(progressRepositoryProvider).getAllSessions();
});

/// Write-side operations for progress data. Every mutation bumps
/// [progressRevisionProvider] so read-side providers refresh.
class ProgressActions {
  final Ref ref;
  const ProgressActions(this.ref);

  Future<void> saveTopicProgress(TopicProgress progress) async {
    await ref.read(progressRepositoryProvider).saveTopicProgress(progress);
    ref.read(progressRevisionProvider.notifier).bump();
  }

  Future<void> saveAttempt(QuizAttempt attempt) async {
    await ref.read(progressRepositoryProvider).saveAttempt(attempt);
    ref.read(progressRevisionProvider.notifier).bump();
  }

  Future<void> saveSession(QuizSession session) async {
    await ref.read(progressRepositoryProvider).saveSession(session);
    ref.read(progressRevisionProvider.notifier).bump();
  }

  Future<void> resetAllProgress() async {
    await ref.read(progressRepositoryProvider).resetAllProgress();
    ref.read(progressRevisionProvider.notifier).bump();
  }

  Future<void> resetQuizHistory() async {
    await ref.read(progressRepositoryProvider).resetQuizHistory();
    ref.read(progressRevisionProvider.notifier).bump();
  }

  Future<void> resetNotes() async {
    await ref.read(progressRepositoryProvider).resetNotes();
    ref.read(progressRevisionProvider.notifier).bump();
  }
}

final progressActionsProvider = Provider<ProgressActions>((ref) => ProgressActions(ref));
