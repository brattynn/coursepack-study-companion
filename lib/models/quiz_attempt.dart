/// A single answered question, saved permanently for history and the
/// "missed questions" quiz mode.
class QuizAttempt {
  final String id;
  final String questionId;
  final String topicId;
  final String chapterId;
  final String selectedAnswer;
  final String correctAnswer;
  final bool wasCorrect;
  final DateTime attemptedAt;
  final String quizSessionId;

  const QuizAttempt({
    required this.id,
    required this.questionId,
    required this.topicId,
    required this.chapterId,
    required this.selectedAnswer,
    required this.correctAnswer,
    required this.wasCorrect,
    required this.attemptedAt,
    required this.quizSessionId,
  });

  factory QuizAttempt.fromJson(Map<String, dynamic> json) {
    return QuizAttempt(
      id: json['id'] as String,
      questionId: json['questionId'] as String,
      topicId: json['topicId'] as String,
      chapterId: json['chapterId'] as String,
      selectedAnswer: json['selectedAnswer'] as String? ?? '',
      correctAnswer: json['correctAnswer'] as String? ?? '',
      wasCorrect: json['wasCorrect'] as bool? ?? false,
      attemptedAt: DateTime.tryParse(json['attemptedAt'] as String? ?? '') ?? DateTime.now(),
      quizSessionId: json['quizSessionId'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'questionId': questionId,
        'topicId': topicId,
        'chapterId': chapterId,
        'selectedAnswer': selectedAnswer,
        'correctAnswer': correctAnswer,
        'wasCorrect': wasCorrect,
        'attemptedAt': attemptedAt.toIso8601String(),
        'quizSessionId': quizSessionId,
      };
}
