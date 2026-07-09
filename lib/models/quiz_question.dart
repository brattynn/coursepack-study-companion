enum QuestionDifficulty { easy, medium, hard;

  String get label {
    switch (this) {
      case QuestionDifficulty.easy:
        return 'Easy';
      case QuestionDifficulty.medium:
        return 'Medium';
      case QuestionDifficulty.hard:
        return 'Hard';
    }
  }

  static QuestionDifficulty fromJson(String? value) {
    switch (value?.toLowerCase()) {
      case 'hard':
        return QuestionDifficulty.hard;
      case 'medium':
        return QuestionDifficulty.medium;
      case 'easy':
      default:
        return QuestionDifficulty.easy;
    }
  }
}

/// A single multiple-choice quiz question tied to a chapter and topic.
class QuizQuestion {
  final String id;
  final String chapterId;
  final String topicId;
  final String question;
  final List<String> choices;
  final String correctAnswer;
  final String explanation;
  final QuestionDifficulty difficulty;
  final String? sourceReference;

  const QuizQuestion({
    required this.id,
    required this.chapterId,
    required this.topicId,
    required this.question,
    required this.choices,
    required this.correctAnswer,
    required this.explanation,
    required this.difficulty,
    this.sourceReference,
  });

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final question = json['question'] as String?;
    final correctAnswer = json['correctAnswer'] as String?;
    final rawChoices = json['choices'];
    if (id == null || question == null || correctAnswer == null || rawChoices is! List) {
      throw FormatException('QuizQuestion is missing required fields: $json');
    }
    final choices = rawChoices.map((c) => c.toString()).toList();
    return QuizQuestion(
      id: id,
      chapterId: json['chapterId'] as String? ?? '',
      topicId: json['topicId'] as String? ?? '',
      question: question,
      choices: choices,
      correctAnswer: correctAnswer,
      explanation: json['explanation'] as String? ?? '',
      difficulty: QuestionDifficulty.fromJson(json['difficulty'] as String?),
      sourceReference: json['sourceReference'] as String?,
    );
  }
}
