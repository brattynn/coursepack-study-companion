import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:uuid/uuid.dart';

import '../models/quiz_attempt.dart';
import '../models/quiz_question.dart';
import '../models/quiz_session.dart';
import 'core_providers.dart';
import 'mastery_providers.dart';
import 'progress_providers.dart';

const _uuid = Uuid();

/// The state of a quiz currently in progress (or null when no quiz is
/// active). One question is shown at a time; [attempts] accumulates as the
/// user answers, and [finish] turns that into a saved [QuizSession].
class QuizRunState {
  final String sessionId;
  final QuizMode mode;
  final String? chapterId;
  final String? topicId;
  final List<QuizQuestion> questions;
  final int requestedCount;
  final int currentIndex;
  final String? selectedAnswer;
  final bool submitted;
  final List<QuizAttempt> attempts;
  final DateTime startedAt;

  const QuizRunState({
    required this.sessionId,
    required this.mode,
    this.chapterId,
    this.topicId,
    required this.questions,
    required this.requestedCount,
    required this.currentIndex,
    required this.selectedAnswer,
    required this.submitted,
    required this.attempts,
    required this.startedAt,
  });

  QuizQuestion get currentQuestion => questions[currentIndex];
  bool get isLastQuestion => currentIndex >= questions.length - 1;
  int get correctCount => attempts.where((a) => a.wasCorrect).length;
  bool get hasFewerThanRequested => questions.length < requestedCount;
}

class QuizRunController extends StateNotifier<QuizRunState?> {
  final Ref ref;

  QuizRunController(this.ref) : super(null);

  /// Builds and starts a new quiz. Returns the number of questions actually
  /// available so the setup screen can warn the user if it's fewer than
  /// requested, per the "not enough questions" requirement.
  int start({
    required QuizMode mode,
    required int count,
    String? chapterId,
    String? topicId,
    QuestionDifficulty? difficulty,
  }) {
    final course = ref.read(courseProvider).value;
    if (course == null) {
      throw StateError('Course pack is not loaded yet.');
    }
    final quizService = ref.read(quizServiceProvider);
    final weakTopicIds = ref.read(weakTopicsProvider).map((t) => t.id).toSet();
    final allAttempts = ref.read(allAttemptsProvider);

    final result = quizService.build(
      course: course,
      mode: mode,
      count: count,
      chapterId: chapterId,
      topicId: topicId,
      weakTopicIds: weakTopicIds,
      allAttempts: allAttempts,
      difficulty: difficulty,
    );

    state = QuizRunState(
      sessionId: _uuid.v4(),
      mode: mode,
      chapterId: chapterId,
      topicId: topicId,
      questions: result.questions,
      requestedCount: count,
      currentIndex: 0,
      selectedAnswer: null,
      submitted: false,
      attempts: const [],
      startedAt: DateTime.now(),
    );
    return result.questions.length;
  }

  void selectAnswer(String choice) {
    final s = state;
    if (s == null || s.submitted) return;
    state = QuizRunState(
      sessionId: s.sessionId,
      mode: s.mode,
      chapterId: s.chapterId,
      topicId: s.topicId,
      questions: s.questions,
      requestedCount: s.requestedCount,
      currentIndex: s.currentIndex,
      selectedAnswer: choice,
      submitted: s.submitted,
      attempts: s.attempts,
      startedAt: s.startedAt,
    );
  }

  void submitAnswer() {
    final s = state;
    if (s == null || s.selectedAnswer == null || s.submitted) return;
    final question = s.currentQuestion;
    final wasCorrect = s.selectedAnswer == question.correctAnswer;
    final attempt = QuizAttempt(
      id: _uuid.v4(),
      questionId: question.id,
      topicId: question.topicId,
      chapterId: question.chapterId,
      selectedAnswer: s.selectedAnswer!,
      correctAnswer: question.correctAnswer,
      wasCorrect: wasCorrect,
      attemptedAt: DateTime.now(),
      quizSessionId: s.sessionId,
    );
    ref.read(progressActionsProvider).saveAttempt(attempt);
    state = QuizRunState(
      sessionId: s.sessionId,
      mode: s.mode,
      chapterId: s.chapterId,
      topicId: s.topicId,
      questions: s.questions,
      requestedCount: s.requestedCount,
      currentIndex: s.currentIndex,
      selectedAnswer: s.selectedAnswer,
      submitted: true,
      attempts: [...s.attempts, attempt],
      startedAt: s.startedAt,
    );
  }

  void nextQuestion() {
    final s = state;
    if (s == null || s.isLastQuestion) return;
    state = QuizRunState(
      sessionId: s.sessionId,
      mode: s.mode,
      chapterId: s.chapterId,
      topicId: s.topicId,
      questions: s.questions,
      requestedCount: s.requestedCount,
      currentIndex: s.currentIndex + 1,
      selectedAnswer: null,
      submitted: false,
      attempts: s.attempts,
      startedAt: s.startedAt,
    );
  }

  Future<QuizSession> finish() async {
    final s = state;
    if (s == null) throw StateError('No active quiz to finish.');
    final total = s.questions.length;
    final correct = s.correctCount;
    final scorePercentage = total == 0 ? 0.0 : (correct / total) * 100;
    final session = QuizSession(
      id: s.sessionId,
      mode: s.mode,
      chapterId: s.chapterId,
      topicId: s.topicId,
      startedAt: s.startedAt,
      completedAt: DateTime.now(),
      totalQuestions: total,
      correctAnswers: correct,
      scorePercentage: scorePercentage,
    );
    await ref.read(progressActionsProvider).saveSession(session);
    return session;
  }

  void clear() => state = null;
}

final quizRunControllerProvider =
    StateNotifierProvider<QuizRunController, QuizRunState?>((ref) => QuizRunController(ref));
