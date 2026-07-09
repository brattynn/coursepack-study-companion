import 'package:hive_flutter/hive_flutter.dart';

import '../data/hive_boxes.dart';
import '../models/quiz_attempt.dart';
import '../models/quiz_session.dart';
import '../models/topic_progress.dart';

/// Owns all locally-persisted user progress: topic status/confidence/notes,
/// quiz attempts, and quiz sessions. The original course pack JSON is never
/// touched by anything in this class.
class ProgressRepository {
  Box<Map> get _progressBox => Hive.box<Map>(HiveBoxes.topicProgress);
  Box<Map> get _attemptsBox => Hive.box<Map>(HiveBoxes.quizAttempts);
  Box<Map> get _sessionsBox => Hive.box<Map>(HiveBoxes.quizSessions);

  // ---- Topic progress ----

  TopicProgress getTopicProgress(String topicId) {
    final raw = _progressBox.get(topicId);
    if (raw == null) return TopicProgress.initial(topicId);
    return TopicProgress.fromJson(Map<String, dynamic>.from(raw));
  }

  Map<String, TopicProgress> getAllTopicProgress() {
    final result = <String, TopicProgress>{};
    for (final key in _progressBox.keys) {
      final raw = _progressBox.get(key);
      if (raw != null) {
        result[key as String] = TopicProgress.fromJson(Map<String, dynamic>.from(raw));
      }
    }
    return result;
  }

  Future<void> saveTopicProgress(TopicProgress progress) async {
    await _progressBox.put(progress.topicId, progress.toJson());
  }

  Future<void> resetAllProgress() async {
    await _progressBox.clear();
  }

  Future<void> resetNotes() async {
    for (final key in _progressBox.keys.toList()) {
      final existing = getTopicProgress(key as String);
      await saveTopicProgress(existing.copyWith(
        whatIUnderstand: '',
        whatIsConfusing: '',
        whatINeedToReview: '',
        explanationInMyOwnWords: '',
        whatKeepsTrippingMeUp: '',
      ));
    }
  }

  // ---- Quiz attempts ----

  List<QuizAttempt> getAllAttempts() {
    return _attemptsBox.values
        .map((raw) => QuizAttempt.fromJson(Map<String, dynamic>.from(raw)))
        .toList()
      ..sort((a, b) => b.attemptedAt.compareTo(a.attemptedAt));
  }

  List<QuizAttempt> getAttemptsForTopic(String topicId) {
    return getAllAttempts().where((a) => a.topicId == topicId).toList();
  }

  Future<void> saveAttempt(QuizAttempt attempt) async {
    await _attemptsBox.put(attempt.id, attempt.toJson());
  }

  Future<void> resetQuizHistory() async {
    await _attemptsBox.clear();
    await _sessionsBox.clear();
  }

  // ---- Quiz sessions ----

  List<QuizSession> getAllSessions() {
    return _sessionsBox.values
        .map((raw) => QuizSession.fromJson(Map<String, dynamic>.from(raw)))
        .toList()
      ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
  }

  Future<void> saveSession(QuizSession session) async {
    await _sessionsBox.put(session.id, session.toJson());
  }
}
