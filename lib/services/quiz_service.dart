import 'dart:math';

import '../models/course.dart';
import '../models/quiz_attempt.dart';
import '../models/quiz_question.dart';
import '../models/quiz_session.dart';

/// Result of building a quiz question set. [requestedCount] may be larger
/// than [questions.length] if the course pack didn't have enough matching
/// questions - the UI is expected to explain this gracefully rather than
/// treat it as an error.
class QuizBuildResult {
  final List<QuizQuestion> questions;
  final int requestedCount;

  const QuizBuildResult({required this.questions, required this.requestedCount});

  bool get hasFewerThanRequested => questions.length < requestedCount;
}

/// Builds question sets for each quiz mode. Pure/stateless: given a course
/// and whatever context (chapter/topic/weak-topic ids/attempt history) it
/// needs, it returns a shuffled, capped list of questions.
class QuizService {
  final Random _random;

  QuizService({Random? random}) : _random = random ?? Random();

  QuizBuildResult build({
    required Course course,
    required QuizMode mode,
    required int count,
    String? chapterId,
    String? topicId,
    Set<String> weakTopicIds = const {},
    List<QuizAttempt> allAttempts = const [],
    QuestionDifficulty? difficulty,
  }) {
    List<QuizQuestion> pool;
    switch (mode) {
      case QuizMode.random:
        pool = course.allQuestions;
        break;
      case QuizMode.chapter:
        final chapter = chapterId != null ? course.chapterById(chapterId) : null;
        pool = chapter?.topics.expand((t) => t.questions).toList() ?? const [];
        break;
      case QuizMode.topic:
        final topic = topicId != null ? course.topicById(topicId) : null;
        pool = topic?.questions ?? const [];
        break;
      case QuizMode.weakTopics:
        pool = course.allQuestions.where((q) => weakTopicIds.contains(q.topicId)).toList();
        break;
      case QuizMode.missedQuestions:
        pool = _missedQuestions(course, allAttempts);
        break;
    }

    if (difficulty != null) {
      pool = pool.where((q) => q.difficulty == difficulty).toList();
    }

    final shuffled = List<QuizQuestion>.from(pool)..shuffle(_random);
    final selected = shuffled.take(count).toList();
    return QuizBuildResult(questions: selected, requestedCount: count);
  }

  /// A question is "missed" if the user's most recent attempt at it was
  /// incorrect (so re-answering it correctly removes it from this list).
  List<QuizQuestion> _missedQuestions(Course course, List<QuizAttempt> allAttempts) {
    final mostRecentByQuestion = <String, QuizAttempt>{};
    for (final attempt in allAttempts) {
      final existing = mostRecentByQuestion[attempt.questionId];
      if (existing == null || attempt.attemptedAt.isAfter(existing.attemptedAt)) {
        mostRecentByQuestion[attempt.questionId] = attempt;
      }
    }
    final missedIds = mostRecentByQuestion.values
        .where((a) => !a.wasCorrect)
        .map((a) => a.questionId)
        .toSet();
    return course.allQuestions.where((q) => missedIds.contains(q.id)).toList();
  }
}
