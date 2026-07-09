import '../models/course.dart';
import '../models/quiz_attempt.dart';
import '../models/topic_progress.dart';

/// Computed mastery info for a single topic, combining manual status,
/// confidence, quiz accuracy, and review priority into one 0-100 score.
class TopicMasteryInfo {
  final String topicId;
  final double score;
  final double? quizAccuracy; // null when there are no attempts yet
  final int attemptCount;
  final bool isWeak;

  const TopicMasteryInfo({
    required this.topicId,
    required this.score,
    required this.quizAccuracy,
    required this.attemptCount,
    required this.isWeak,
  });
}

/// Pure, stateless mastery math. Manual status remains the dominant factor;
/// confidence, quiz accuracy, and review priority only nudge the score.
class MasteryCalculator {
  const MasteryCalculator();

  TopicMasteryInfo topicMastery({
    required TopicProgress progress,
    required List<QuizAttempt> attemptsForTopic,
  }) {
    double score = progress.status.baseScore.toDouble();

    // Confidence (0-5) nudges the score by up to +/-10.
    score += (progress.confidence - 2.5) * 4;

    double? quizAccuracy;
    if (attemptsForTopic.isNotEmpty) {
      final correct = attemptsForTopic.where((a) => a.wasCorrect).length;
      quizAccuracy = correct / attemptsForTopic.length * 100;
      // Quiz accuracy nudges the score by up to +/-5; manual status still
      // dominates the overall mastery score.
      score += (quizAccuracy - 50) / 10;
    }

    // Review priority nudges the score slightly - urgent/high pull it down.
    switch (progress.reviewPriority) {
      case ReviewPriority.urgent:
        score -= 5;
        break;
      case ReviewPriority.high:
        score -= 3;
        break;
      case ReviewPriority.normal:
        break;
      case ReviewPriority.low:
        score += 2;
        break;
    }

    score = score.clamp(0, 100);

    final recentMissed = attemptsForTopic.take(5).any((a) => !a.wasCorrect);
    final isWeak = progress.status == TopicStatus.needsWork ||
        progress.confidence <= 2 ||
        (quizAccuracy != null && quizAccuracy < 70) ||
        progress.reviewPriority == ReviewPriority.high ||
        progress.reviewPriority == ReviewPriority.urgent ||
        recentMissed;

    return TopicMasteryInfo(
      topicId: progress.topicId,
      score: score,
      quizAccuracy: quizAccuracy,
      attemptCount: attemptsForTopic.length,
      isWeak: isWeak,
    );
  }

  double chapterMastery(Chapter chapter, Map<String, TopicMasteryInfo> masteryByTopic) {
    if (chapter.topics.isEmpty) return 0;
    final scores = chapter.topics.map((t) => masteryByTopic[t.id]?.score ?? 0).toList();
    return scores.reduce((a, b) => a + b) / scores.length;
  }

  double courseMastery(Map<String, TopicMasteryInfo> masteryByTopic) {
    if (masteryByTopic.isEmpty) return 0;
    final scores = masteryByTopic.values.map((m) => m.score).toList();
    return scores.reduce((a, b) => a + b) / scores.length;
  }
}
