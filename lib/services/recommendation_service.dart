import '../models/course.dart';
import '../models/topic_progress.dart';
import 'mastery_calculator.dart';

enum RecommendationType { reviewWeakTopic, startNewTopic, continueTopic, mixedReviewQuiz }

class Recommendation {
  final RecommendationType type;
  final Topic? topic;
  final String message;

  const Recommendation({required this.type, required this.topic, required this.message});
}

/// Decides what the student should do next, based purely on their current
/// progress. Manual status always drives this - quiz accuracy only affects
/// which topic looks "weakest" within a status group.
class RecommendationService {
  const RecommendationService();

  Recommendation recommend({
    required Course course,
    required Map<String, TopicProgress> progressByTopic,
    required Map<String, TopicMasteryInfo> masteryByTopic,
  }) {
    final allTopics = course.allTopics;
    if (allTopics.isEmpty) {
      return const Recommendation(
        type: RecommendationType.mixedReviewQuiz,
        topic: null,
        message: 'This course pack has no topics yet.',
      );
    }

    TopicProgress progressFor(Topic t) =>
        progressByTopic[t.id] ?? TopicProgress.initial(t.id);

    final needsWork =
        allTopics.where((t) => progressFor(t).status == TopicStatus.needsWork).toList();
    if (needsWork.isNotEmpty) {
      needsWork.sort((a, b) {
        final scoreA = masteryByTopic[a.id]?.score ?? 0;
        final scoreB = masteryByTopic[b.id]?.score ?? 0;
        return scoreA.compareTo(scoreB);
      });
      final weakest = needsWork.first;
      return Recommendation(
        type: RecommendationType.reviewWeakTopic,
        topic: weakest,
        message: '"${weakest.title}" is marked Needs Work - review it next.',
      );
    }

    final notStarted =
        allTopics.where((t) => progressFor(t).status == TopicStatus.notStarted).toList();
    if (notStarted.isNotEmpty) {
      final next = notStarted.first;
      return Recommendation(
        type: RecommendationType.startNewTopic,
        topic: next,
        message: 'Start "${next.title}" - you haven\'t begun it yet.',
      );
    }

    final inProgress = allTopics.where((t) {
      final status = progressFor(t).status;
      return status == TopicStatus.reading || status == TopicStatus.gettingThere;
    }).toList();
    if (inProgress.isNotEmpty) {
      inProgress.sort((a, b) {
        final scoreA = masteryByTopic[a.id]?.score ?? 0;
        final scoreB = masteryByTopic[b.id]?.score ?? 0;
        return scoreA.compareTo(scoreB);
      });
      final next = inProgress.first;
      return Recommendation(
        type: RecommendationType.continueTopic,
        topic: next,
        message: 'Keep building on "${next.title}" to push it toward Confident.',
      );
    }

    return const Recommendation(
      type: RecommendationType.mixedReviewQuiz,
      topic: null,
      message: 'Every topic is at least Confident - take a mixed review quiz to stay sharp.',
    );
  }
}
