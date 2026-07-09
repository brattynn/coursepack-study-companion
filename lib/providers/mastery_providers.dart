import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../models/topic_progress.dart';
import '../services/mastery_calculator.dart';
import '../services/recommendation_service.dart';
import 'core_providers.dart';
import 'progress_providers.dart';

final masteryByTopicProvider = Provider<Map<String, TopicMasteryInfo>>((ref) {
  final course = ref.watch(courseProvider).value;
  if (course == null) return {};
  final progressMap = ref.watch(topicProgressMapProvider);
  final attempts = ref.watch(allAttemptsProvider);
  final calculator = ref.watch(masteryCalculatorProvider);

  final result = <String, TopicMasteryInfo>{};
  for (final topic in course.allTopics) {
    final progress = progressMap[topic.id] ?? TopicProgress.initial(topic.id);
    final topicAttempts = attempts.where((a) => a.topicId == topic.id).toList();
    result[topic.id] =
        calculator.topicMastery(progress: progress, attemptsForTopic: topicAttempts);
  }
  return result;
});

final courseMasteryProvider = Provider<double>((ref) {
  final calculator = ref.watch(masteryCalculatorProvider);
  return calculator.courseMastery(ref.watch(masteryByTopicProvider));
});

final chapterMasteryProvider = Provider.family<double, String>((ref, chapterId) {
  final course = ref.watch(courseProvider).value;
  final chapter = course?.chapterById(chapterId);
  if (chapter == null) return 0;
  final calculator = ref.watch(masteryCalculatorProvider);
  return calculator.chapterMastery(chapter, ref.watch(masteryByTopicProvider));
});

final weakTopicsProvider = Provider<List<Topic>>((ref) {
  final course = ref.watch(courseProvider).value;
  if (course == null) return [];
  final masteryMap = ref.watch(masteryByTopicProvider);
  return course.allTopics.where((t) => masteryMap[t.id]?.isWeak ?? false).toList();
});

final recommendationProvider = Provider<Recommendation?>((ref) {
  final course = ref.watch(courseProvider).value;
  if (course == null) return null;
  final service = ref.watch(recommendationServiceProvider);
  return service.recommend(
    course: course,
    progressByTopic: ref.watch(topicProgressMapProvider),
    masteryByTopic: ref.watch(masteryByTopicProvider),
  );
});
