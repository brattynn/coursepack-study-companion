enum TopicStatus {
  notStarted,
  reading,
  needsWork,
  gettingThere,
  confident,
  mastered;

  String get label {
    switch (this) {
      case TopicStatus.notStarted:
        return 'Not Started';
      case TopicStatus.reading:
        return 'Reading';
      case TopicStatus.needsWork:
        return 'Needs Work';
      case TopicStatus.gettingThere:
        return 'Getting There';
      case TopicStatus.confident:
        return 'Confident';
      case TopicStatus.mastered:
        return 'Mastered';
    }
  }

  /// Baseline mastery score contributed by manual status alone (0-100).
  int get baseScore {
    switch (this) {
      case TopicStatus.notStarted:
        return 0;
      case TopicStatus.reading:
        return 15;
      case TopicStatus.needsWork:
        return 30;
      case TopicStatus.gettingThere:
        return 55;
      case TopicStatus.confident:
        return 80;
      case TopicStatus.mastered:
        return 100;
    }
  }

  static TopicStatus fromJson(String? value) {
    return TopicStatus.values.firstWhere(
      (s) => s.name == value,
      orElse: () => TopicStatus.notStarted,
    );
  }
}

enum ReviewPriority {
  low,
  normal,
  high,
  urgent;

  String get label {
    switch (this) {
      case ReviewPriority.low:
        return 'Low';
      case ReviewPriority.normal:
        return 'Normal';
      case ReviewPriority.high:
        return 'High';
      case ReviewPriority.urgent:
        return 'Urgent';
    }
  }

  static ReviewPriority fromJson(String? value) {
    return ReviewPriority.values.firstWhere(
      (p) => p.name == value,
      orElse: () => ReviewPriority.normal,
    );
  }
}

/// User-owned progress for a single topic. Stored separately from course
/// content so the original course pack JSON is never modified.
class TopicProgress {
  final String topicId;
  final TopicStatus status;
  final int confidence; // 0-5
  final ReviewPriority reviewPriority;
  final String whatIUnderstand;
  final String whatIsConfusing;
  final String whatINeedToReview;
  final String explanationInMyOwnWords;
  final String whatKeepsTrippingMeUp;
  final DateTime? lastReviewedAt;
  final DateTime updatedAt;

  const TopicProgress({
    required this.topicId,
    this.status = TopicStatus.notStarted,
    this.confidence = 0,
    this.reviewPriority = ReviewPriority.normal,
    this.whatIUnderstand = '',
    this.whatIsConfusing = '',
    this.whatINeedToReview = '',
    this.explanationInMyOwnWords = '',
    this.whatKeepsTrippingMeUp = '',
    this.lastReviewedAt,
    required this.updatedAt,
  });

  factory TopicProgress.initial(String topicId) => TopicProgress(
        topicId: topicId,
        updatedAt: DateTime.now(),
      );

  TopicProgress copyWith({
    TopicStatus? status,
    int? confidence,
    ReviewPriority? reviewPriority,
    String? whatIUnderstand,
    String? whatIsConfusing,
    String? whatINeedToReview,
    String? explanationInMyOwnWords,
    String? whatKeepsTrippingMeUp,
    DateTime? lastReviewedAt,
    DateTime? updatedAt,
  }) {
    return TopicProgress(
      topicId: topicId,
      status: status ?? this.status,
      confidence: confidence ?? this.confidence,
      reviewPriority: reviewPriority ?? this.reviewPriority,
      whatIUnderstand: whatIUnderstand ?? this.whatIUnderstand,
      whatIsConfusing: whatIsConfusing ?? this.whatIsConfusing,
      whatINeedToReview: whatINeedToReview ?? this.whatINeedToReview,
      explanationInMyOwnWords: explanationInMyOwnWords ?? this.explanationInMyOwnWords,
      whatKeepsTrippingMeUp: whatKeepsTrippingMeUp ?? this.whatKeepsTrippingMeUp,
      lastReviewedAt: lastReviewedAt ?? this.lastReviewedAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  factory TopicProgress.fromJson(Map<String, dynamic> json) {
    return TopicProgress(
      topicId: json['topicId'] as String,
      status: TopicStatus.fromJson(json['status'] as String?),
      confidence: json['confidence'] as int? ?? 0,
      reviewPriority: ReviewPriority.fromJson(json['reviewPriority'] as String?),
      whatIUnderstand: json['whatIUnderstand'] as String? ?? '',
      whatIsConfusing: json['whatIsConfusing'] as String? ?? '',
      whatINeedToReview: json['whatINeedToReview'] as String? ?? '',
      explanationInMyOwnWords: json['explanationInMyOwnWords'] as String? ?? '',
      whatKeepsTrippingMeUp: json['whatKeepsTrippingMeUp'] as String? ?? '',
      lastReviewedAt: json['lastReviewedAt'] != null
          ? DateTime.tryParse(json['lastReviewedAt'] as String)
          : null,
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'topicId': topicId,
        'status': status.name,
        'confidence': confidence,
        'reviewPriority': reviewPriority.name,
        'whatIUnderstand': whatIUnderstand,
        'whatIsConfusing': whatIsConfusing,
        'whatINeedToReview': whatINeedToReview,
        'explanationInMyOwnWords': explanationInMyOwnWords,
        'whatKeepsTrippingMeUp': whatKeepsTrippingMeUp,
        'lastReviewedAt': lastReviewedAt?.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };
}
