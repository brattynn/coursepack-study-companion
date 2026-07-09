import 'quiz_question.dart';

/// Thrown when a course pack JSON file is malformed or missing required
/// fields. Caught by [CoursePackLoader] and surfaced as a friendly error.
class CoursePackFormatException implements Exception {
  final String message;
  const CoursePackFormatException(this.message);

  @override
  String toString() => 'CoursePackFormatException: $message';
}

class Topic {
  final String id;
  final String chapterId;
  final String title;
  final String summary;
  final List<String> keyConcepts;
  final List<String> commonMistakes;
  final List<String> importantVocabulary;
  final String? sourceReference;
  final int estimatedStudyMinutes;
  final List<QuizQuestion> questions;

  const Topic({
    required this.id,
    required this.chapterId,
    required this.title,
    required this.summary,
    required this.keyConcepts,
    required this.commonMistakes,
    required this.importantVocabulary,
    this.sourceReference,
    required this.estimatedStudyMinutes,
    required this.questions,
  });

  factory Topic.fromJson(Map<String, dynamic> json, {required String chapterId}) {
    final id = json['id'] as String?;
    final title = json['title'] as String?;
    if (id == null || title == null) {
      throw CoursePackFormatException('Topic is missing required "id" or "title": $json');
    }
    final questionsJson = json['questions'] as List? ?? const [];
    return Topic(
      id: id,
      chapterId: chapterId,
      title: title,
      summary: json['summary'] as String? ?? '',
      keyConcepts: (json['keyConcepts'] as List? ?? const []).map((e) => e.toString()).toList(),
      commonMistakes:
          (json['commonMistakes'] as List? ?? const []).map((e) => e.toString()).toList(),
      importantVocabulary:
          (json['importantVocabulary'] as List? ?? const []).map((e) => e.toString()).toList(),
      sourceReference: json['sourceReference'] as String?,
      estimatedStudyMinutes: json['estimatedStudyMinutes'] as int? ?? 15,
      questions: questionsJson
          .map((q) => QuizQuestion.fromJson(q as Map<String, dynamic>))
          .toList(),
    );
  }
}

class Chapter {
  final String id;
  final String title;
  final int orderIndex;
  final String summary;
  final List<Topic> topics;

  const Chapter({
    required this.id,
    required this.title,
    required this.orderIndex,
    required this.summary,
    required this.topics,
  });

  factory Chapter.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final title = json['title'] as String?;
    if (id == null || title == null) {
      throw CoursePackFormatException('Chapter is missing required "id" or "title": $json');
    }
    final topicsJson = json['topics'] as List? ?? const [];
    return Chapter(
      id: id,
      title: title,
      orderIndex: json['orderIndex'] as int? ?? 0,
      summary: json['summary'] as String? ?? '',
      topics: topicsJson
          .map((t) => Topic.fromJson(t as Map<String, dynamic>, chapterId: id))
          .toList(),
    );
  }
}

class Course {
  final String id;
  final String title;
  final String description;
  final DateTime? targetCompletionDate;
  final List<Chapter> chapters;

  const Course({
    required this.id,
    required this.title,
    required this.description,
    this.targetCompletionDate,
    required this.chapters,
  });

  factory Course.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String?;
    final title = json['title'] as String?;
    if (id == null || title == null) {
      throw CoursePackFormatException('Course is missing required "id" or "title": $json');
    }
    final chaptersJson = json['chapters'] as List? ?? const [];
    final chapters =
        chaptersJson.map((c) => Chapter.fromJson(c as Map<String, dynamic>)).toList()
          ..sort((a, b) => a.orderIndex.compareTo(b.orderIndex));
    return Course(
      id: id,
      title: title,
      description: json['description'] as String? ?? '',
      targetCompletionDate: json['targetCompletionDate'] != null
          ? DateTime.tryParse(json['targetCompletionDate'] as String)
          : null,
      chapters: chapters,
    );
  }

  List<Topic> get allTopics => chapters.expand((c) => c.topics).toList();

  List<QuizQuestion> get allQuestions => allTopics.expand((t) => t.questions).toList();

  Topic? topicById(String topicId) {
    for (final topic in allTopics) {
      if (topic.id == topicId) return topic;
    }
    return null;
  }

  Chapter? chapterById(String chapterId) {
    for (final chapter in chapters) {
      if (chapter.id == chapterId) return chapter;
    }
    return null;
  }

  Chapter? chapterForTopic(String topicId) {
    for (final chapter in chapters) {
      if (chapter.topics.any((t) => t.id == topicId)) return chapter;
    }
    return null;
  }
}
