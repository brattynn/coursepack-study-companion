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
import '../widgets/mastery_bar.dart';
import '../widgets/status_chip.dart';
import 'quiz_setup_screen.dart';
import 'topic_detail_screen.dart';

class ChapterDetailScreen extends ConsumerWidget {
  final String chapterId;
  const ChapterDetailScreen({super.key, required this.chapterId});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Chapter')),
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Could not load chapter: $err')),
        data: (course) {
          final chapter = course.chapterById(chapterId);
          if (chapter == null) {
            return const Center(child: Text('This chapter could not be found.'));
          }
          return _ChapterBody(chapter: chapter);
        },
      ),
    );
  }
}

class _ChapterBody extends ConsumerWidget {
  final Chapter chapter;
  const _ChapterBody({required this.chapter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final chapterMastery = ref.watch(chapterMasteryProvider(chapter.id));
    final progressMap = ref.watch(topicProgressMapProvider);
    final masteryMap = ref.watch(masteryByTopicProvider);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Text(chapter.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(chapter.summary, style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: 16),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Chapter progress', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              MasteryBar(score: chapterMastery, height: 10, showLabel: true),
            ],
          ),
        ),
        const SizedBox(height: 16),
        FilledButton.icon(
          onPressed: () => Navigator.of(context).push(MaterialPageRoute(
            builder: (_) => QuizSetupScreen(initialMode: QuizMode.chapter, initialChapterId: chapter.id),
          )),
          icon: const Icon(Icons.quiz_rounded),
          label: const Text('Start Chapter Quiz'),
        ),
        const SizedBox(height: 20),
        Text('Topics', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        ...chapter.topics.map((topic) {
          final progress = progressMap[topic.id] ?? TopicProgress.initial(topic.id);
          final mastery = masteryMap[topic.id];
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: AppCard(
              onTap: () => Navigator.of(context)
                  .push(MaterialPageRoute(builder: (_) => TopicDetailScreen(topicId: topic.id))),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(topic.title, style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      StatusChip(status: progress.status, compact: true),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Text(
                    topic.summary,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      ConfidenceIndicator(confidence: progress.confidence, size: 10),
                      const Spacer(),
                      if (mastery?.quizAccuracy != null)
                        Text('Accuracy ${mastery!.quizAccuracy!.round()}%',
                            style: Theme.of(context).textTheme.bodySmall)
                      else
                        Text('No quizzes yet', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Review priority: ${progress.reviewPriority.label}',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          );
        }),
      ],
    );
  }
}
