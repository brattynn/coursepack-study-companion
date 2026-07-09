enum QuizMode {
  random,
  chapter,
  topic,
  weakTopics,
  missedQuestions;

  String get label {
    switch (this) {
      case QuizMode.random:
        return 'Random Quiz';
      case QuizMode.chapter:
        return 'Chapter Quiz';
      case QuizMode.topic:
        return 'Topic Quiz';
      case QuizMode.weakTopics:
        return 'Weak Topics Quiz';
      case QuizMode.missedQuestions:
        return 'Missed Questions Quiz';
    }
  }

  static QuizMode fromJson(String? value) {
    return QuizMode.values.firstWhere(
      (m) => m.name == value,
      orElse: () => QuizMode.random,
    );
  }
}

/// A single quiz run: the questions asked, and how the user did overall.
class QuizSession {
  final String id;
  final QuizMode mode;
  final String? chapterId;
  final String? topicId;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int totalQuestions;
  final int correctAnswers;
  final double scorePercentage;

  const QuizSession({
    required this.id,
    required this.mode,
    this.chapterId,
    this.topicId,
    required this.startedAt,
    this.completedAt,
    required this.totalQuestions,
    required this.correctAnswers,
    required this.scorePercentage,
  });

  QuizSession copyWith({
    DateTime? completedAt,
    int? totalQuestions,
    int? correctAnswers,
    double? scorePercentage,
  }) {
    return QuizSession(
      id: id,
      mode: mode,
      chapterId: chapterId,
      topicId: topicId,
      startedAt: startedAt,
      completedAt: completedAt ?? this.completedAt,
      totalQuestions: totalQuestions ?? this.totalQuestions,
      correctAnswers: correctAnswers ?? this.correctAnswers,
      scorePercentage: scorePercentage ?? this.scorePercentage,
    );
  }

  factory QuizSession.fromJson(Map<String, dynamic> json) {
    return QuizSession(
      id: json['id'] as String,
      mode: QuizMode.fromJson(json['mode'] as String?),
      chapterId: json['chapterId'] as String?,
      topicId: json['topicId'] as String?,
      startedAt: DateTime.tryParse(json['startedAt'] as String? ?? '') ?? DateTime.now(),
      completedAt: json['completedAt'] != null
          ? DateTime.tryParse(json['completedAt'] as String)
          : null,
      totalQuestions: json['totalQuestions'] as int? ?? 0,
      correctAnswers: json['correctAnswers'] as int? ?? 0,
      scorePercentage: (json['scorePercentage'] as num?)?.toDouble() ?? 0.0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'mode': mode.name,
        'chapterId': chapterId,
        'topicId': topicId,
        'startedAt': startedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'totalQuestions': totalQuestions,
        'correctAnswers': correctAnswers,
        'scorePercentage': scorePercentage,
      };
}
