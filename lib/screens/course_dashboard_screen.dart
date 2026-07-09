import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../models/course.dart';
import '../models/quiz_session.dart';
import '../providers/core_providers.dart';
import '../providers/mastery_providers.dart';
import '../providers/progress_providers.dart';
import '../services/recommendation_service.dart';
import '../widgets/app_card.dart';
import '../widgets/mastery_bar.dart';
import '../widgets/stat_tile.dart';
import 'quiz_setup_screen.dart';
import 'topic_detail_screen.dart';
import 'weak_topics_screen.dart';

class CourseDashboardScreen extends ConsumerWidget {
  const CourseDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('CoursePack Study Companion')),
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => _LoadError(error: err),
        data: (course) => _DashboardBody(course: course),
      ),
    );
  }
}

class _LoadError extends StatelessWidget {
  final Object error;
  const _LoadError({required this.error});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.error_outline_rounded, size: 48, color: Theme.of(context).colorScheme.error),
            const SizedBox(height: 16),
            Text(
              'This course pack could not be loaded.',
              style: Theme.of(context).textTheme.titleMedium,
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              '$error',
              style: Theme.of(context).textTheme.bodySmall,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _DashboardBody extends ConsumerWidget {
  final Course course;
  const _DashboardBody({required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressMap = ref.watch(topicProgressMapProvider);
    final masteryMap = ref.watch(masteryByTopicProvider);
    final courseMastery = ref.watch(courseMasteryProvider);
    final weakTopics = ref.watch(weakTopicsProvider);
    final recommendation = ref.watch(recommendationProvider);
    final allAttempts = ref.watch(allAttemptsProvider);
    final allSessions = ref.watch(allSessionsProvider);

    final allTopics = course.allTopics;
    final topicsMastered = allTopics.where((t) => progressMap[t.id]?.status.name == 'mastered').length;
    final topicsNeedingWork =
        allTopics.where((t) => progressMap[t.id]?.status.name == 'needsWork').length;
    final avgConfidence = allTopics.isEmpty
        ? 0.0
        : allTopics.map((t) => progressMap[t.id]?.confidence ?? 0).reduce((a, b) => a + b) /
            allTopics.length;
    final quizAccuracy = allAttempts.isEmpty
        ? null
        : allAttempts.where((a) => a.wasCorrect).length / allAttempts.length * 100;

    final weakestSorted = [...weakTopics]
      ..sort((a, b) => (masteryMap[a.id]?.score ?? 0).compareTo(masteryMap[b.id]?.score ?? 0));

    final recentSessions = allSessions.where((s) => s.completedAt != null).take(3).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(course.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(course.description, style: Theme.of(context).textTheme.bodyMedium),
        if (course.targetCompletionDate != null) ...[
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.event_rounded, size: 16, color: Theme.of(context).colorScheme.onSurfaceVariant),
              const SizedBox(width: 6),
              Text(
                'Target completion: ${DateFormat.yMMMd().format(course.targetCompletionDate!)}',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ],
        const SizedBox(height: 20),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Overall mastery', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 12),
              MasteryBar(score: courseMastery, height: 12, showLabel: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        GridView.count(
          crossAxisCount: MediaQuery.of(context).size.width > 640 ? 4 : 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.4,
          children: [
            StatTile(label: 'Chapters', value: '${course.chapters.length}', icon: Icons.menu_book_rounded),
            StatTile(label: 'Topics', value: '${allTopics.length}', icon: Icons.topic_rounded),
            StatTile(label: 'Mastered', value: '$topicsMastered', icon: Icons.emoji_events_rounded, color: Colors.teal),
            StatTile(label: 'Needs work', value: '$topicsNeedingWork', icon: Icons.priority_high_rounded, color: Colors.orange),
            StatTile(label: 'Avg. confidence', value: avgConfidence.toStringAsFixed(1), icon: Icons.psychology_alt_rounded),
            StatTile(
              label: 'Quiz accuracy',
              value: quizAccuracy == null ? '—' : '${quizAccuracy.round()}%',
              icon: Icons.quiz_rounded,
            ),
          ],
        ),
        const SizedBox(height: 20),
        if (recommendation != null) _RecommendationCard(recommendation: recommendation),
        const SizedBox(height: 16),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => _continueStudying(context, recommendation),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Continue Studying'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const QuizSetupScreen(initialMode: QuizMode.random),
                )),
                icon: const Icon(Icons.shuffle_rounded),
                label: const Text('Start Random Quiz'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                onPressed: weakTopics.isEmpty
                    ? null
                    : () => Navigator.of(context)
                        .push(MaterialPageRoute(builder: (_) => const WeakTopicsScreen())),
                icon: const Icon(Icons.trending_down_rounded),
                label: const Text('Review Weak Topics'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),
        if (weakestSorted.isNotEmpty) ...[
          Text('Weakest topics', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...weakestSorted.take(3).map((topic) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TopicDetailScreen(topicId: topic.id)),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(topic.title, style: const TextStyle(fontWeight: FontWeight.w600)),
                            const SizedBox(height: 6),
                            MasteryBar(score: masteryMap[topic.id]?.score ?? 0, showLabel: true),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.chevron_right_rounded),
                    ],
                  ),
                ),
              )),
          const SizedBox(height: 24),
        ],
        if (recentSessions.isNotEmpty) ...[
          Text('Recent study activity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          ...recentSessions.map((s) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Row(
                    children: [
                      Icon(Icons.history_rounded, color: Theme.of(context).colorScheme.primary),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('${s.mode.label} · ${s.correctAnswers}/${s.totalQuestions} correct'),
                            Text(
                              DateFormat.yMMMd().add_jm().format(s.completedAt!),
                              style: Theme.of(context).textTheme.bodySmall,
                            ),
                          ],
                        ),
                      ),
                      Text('${s.scorePercentage.round()}%', style: const TextStyle(fontWeight: FontWeight.w700)),
                    ],
                  ),
                ),
              )),
        ],
      ],
    );
  }

  void _continueStudying(BuildContext context, Recommendation? recommendation) {
    if (recommendation == null) return;
    if (recommendation.topic != null) {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => TopicDetailScreen(topicId: recommendation.topic!.id)),
      );
    } else {
      Navigator.of(context).push(
        MaterialPageRoute(builder: (_) => const QuizSetupScreen(initialMode: QuizMode.random)),
      );
    }
  }
}

class _RecommendationCard extends StatelessWidget {
  final Recommendation recommendation;
  const _RecommendationCard({required this.recommendation});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [colorScheme.primary, colorScheme.primary.withValues(alpha: 0.75)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          const Icon(Icons.lightbulb_rounded, color: Colors.white),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Recommended next step',
                    style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w600)),
                const SizedBox(height: 4),
                Text(recommendation.message, style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
