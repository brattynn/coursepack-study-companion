import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../providers/core_providers.dart';
import '../providers/mastery_providers.dart';
import '../providers/progress_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/mastery_bar.dart';
import 'chapter_detail_screen.dart';

class ChaptersScreen extends ConsumerWidget {
  const ChaptersScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final courseAsync = ref.watch(courseProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Chapters')),
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Could not load chapters: $err')),
        data: (course) => ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: course.chapters.length,
          separatorBuilder: (_, _) => const SizedBox(height: 12),
          itemBuilder: (context, index) => _ChapterCard(chapter: course.chapters[index]),
        ),
      ),
    );
  }
}

class _ChapterCard extends ConsumerWidget {
  final Chapter chapter;
  const _ChapterCard({required this.chapter});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final progressMap = ref.watch(topicProgressMapProvider);
    final attempts = ref.watch(allAttemptsProvider);
    final chapterMastery = ref.watch(chapterMasteryProvider(chapter.id));

    final mastered = chapter.topics.where((t) => progressMap[t.id]?.status.name == 'mastered').length;
    final needsWork = chapter.topics.where((t) => progressMap[t.id]?.status.name == 'needsWork').length;
    final avgConfidence = chapter.topics.isEmpty
        ? 0.0
        : chapter.topics.map((t) => progressMap[t.id]?.confidence ?? 0).reduce((a, b) => a + b) /
            chapter.topics.length;
    final chapterAttempts = attempts.where((a) => a.chapterId == chapter.id).toList();
    final chapterAccuracy = chapterAttempts.isEmpty
        ? null
        : chapterAttempts.where((a) => a.wasCorrect).length / chapterAttempts.length * 100;

    return AppCard(
      onTap: () => Navigator.of(context)
          .push(MaterialPageRoute(builder: (_) => ChapterDetailScreen(chapterId: chapter.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(chapter.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              ),
              const Icon(Icons.chevron_right_rounded),
            ],
          ),
          const SizedBox(height: 6),
          Text(chapter.summary, style: Theme.of(context).textTheme.bodySmall),
          const SizedBox(height: 12),
          MasteryBar(score: chapterMastery, showLabel: true),
          const SizedBox(height: 12),
          Wrap(
            spacing: 16,
            runSpacing: 6,
            children: [
              _MiniStat(icon: Icons.topic_rounded, text: '${chapter.topics.length} topics'),
              _MiniStat(icon: Icons.emoji_events_rounded, text: '$mastered mastered'),
              _MiniStat(icon: Icons.priority_high_rounded, text: '$needsWork needs work'),
              _MiniStat(icon: Icons.psychology_alt_rounded, text: 'Confidence ${avgConfidence.toStringAsFixed(1)}'),
              _MiniStat(
                icon: Icons.quiz_rounded,
                text: chapterAccuracy == null ? 'No quizzes yet' : 'Accuracy ${chapterAccuracy.round()}%',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniStat extends StatelessWidget {
  final IconData icon;
  final String text;
  const _MiniStat({required this.icon, required this.text});

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.onSurfaceVariant;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: color),
        const SizedBox(width: 4),
        Text(text, style: TextStyle(fontSize: 12, color: color)),
      ],
    );
  }
}
