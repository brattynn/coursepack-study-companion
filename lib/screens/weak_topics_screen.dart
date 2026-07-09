import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../models/quiz_session.dart';
import '../models/topic_progress.dart';
import '../providers/core_providers.dart';
import '../providers/mastery_providers.dart';
import '../providers/progress_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/confidence_indicator.dart';
import '../widgets/empty_state.dart';
import '../widgets/status_chip.dart';
import 'quiz_setup_screen.dart';
import 'topic_detail_screen.dart';

class WeakTopicsScreen extends ConsumerWidget {
  const WeakTopicsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseProvider);
    final weakTopics = ref.watch(weakTopicsProvider);
    final masteryMap = ref.watch(masteryByTopicProvider);
    final sorted = [...weakTopics]
      ..sort((a, b) => (masteryMap[a.id]?.score ?? 0).compareTo(masteryMap[b.id]?.score ?? 0));

    return Scaffold(
      appBar: AppBar(title: const Text('Weak Topics')),
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Could not load topics: $err')),
        data: (course) {
          if (sorted.isEmpty) {
            return EmptyState(
              icon: Icons.emoji_events_rounded,
              title: 'No weak topics right now',
              message: 'Topics show up here when they are marked Needs Work, have low confidence, '
                  'low quiz accuracy, or a high/urgent review priority.',
              action: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => const QuizSetupScreen(initialMode: QuizMode.random),
                )),
                icon: const Icon(Icons.quiz_rounded),
                label: const Text('Take a Quiz'),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: sorted.length,
            separatorBuilder: (_, _) => const SizedBox(height: 12),
            itemBuilder: (context, index) => _WeakTopicCard(topic: sorted[index], course: course),
          );
        },
      ),
    );
  }
}

class _WeakTopicCard extends ConsumerWidget {
  final Topic topic;
  final Course course;
  const _WeakTopicCard({required this.topic, required this.course});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progress = ref.watch(topicProgressProvider(topic.id));
    final mastery = ref.watch(masteryByTopicProvider)[topic.id];
    final chapter = course.chapterForTopic(topic.id);
    final troublePreview = _troublePreview(progress);

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (chapter != null)
            Text(chapter.title, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.primary)),
          const SizedBox(height: 2),
          Row(
            children: [
              Expanded(
                child: Text(topic.title, style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              StatusChip(status: progress.status, compact: true),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              ConfidenceIndicator(confidence: progress.confidence, size: 10),
              const Spacer(),
              Text(
                mastery?.quizAccuracy != null ? 'Accuracy ${mastery!.quizAccuracy!.round()}%' : 'No quizzes yet',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
          if (troublePreview != null) ...[
            const SizedBox(height: 10),
            Text(
              troublePreview,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
            ),
          ],
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute(builder: (_) => TopicDetailScreen(topicId: topic.id)),
                  ),
                  child: const Text('Review Topic'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: FilledButton(
                  onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => QuizSetupScreen(initialMode: QuizMode.topic, initialTopicId: topic.id),
                  )),
                  child: const Text('Start Topic Quiz'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  String? _troublePreview(TopicProgress progress) {
    if (progress.whatIsConfusing.trim().isNotEmpty) return progress.whatIsConfusing.trim();
    if (progress.whatKeepsTrippingMeUp.trim().isNotEmpty) return progress.whatKeepsTrippingMeUp.trim();
    return null;
  }
}
