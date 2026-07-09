import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../models/quiz_session.dart';
import '../providers/core_providers.dart';
import '../providers/progress_providers.dart';
import '../providers/quiz_providers.dart';
import '../widgets/app_card.dart';
import '../widgets/mastery_bar.dart';
import 'quiz_screen.dart';
import 'topic_detail_screen.dart';

class QuizResultsScreen extends ConsumerWidget {
  final QuizSession session;
  const QuizResultsScreen({super.key, required this.session});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider).value;
    final sessionAttempts =
        ref.watch(allAttemptsProvider).where((a) => a.quizSessionId == session.id).toList();
    final missed = sessionAttempts.where((a) => !a.wasCorrect).toList();
    final missedTopicIds = missed.map((a) => a.topicId).toSet();
    final missedTopics = course == null
        ? <Topic>[]
        : missedTopicIds.map((id) => course.topicById(id)).whereType<Topic>().toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Results'), automaticallyImplyLeading: false),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              children: [
                Text('${session.scorePercentage.round()}%',
                    style: Theme.of(context).textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w800)),
                const SizedBox(height: 6),
                Text('${session.correctAnswers} of ${session.totalQuestions} correct',
                    style: Theme.of(context).textTheme.bodyMedium),
                const SizedBox(height: 14),
                MasteryBar(score: session.scorePercentage, height: 10),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: _ResultStat(
                  label: 'Correct',
                  value: '${session.correctAnswers}',
                  color: Colors.green,
                  icon: Icons.check_circle_rounded,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _ResultStat(
                  label: 'Incorrect',
                  value: '${session.totalQuestions - session.correctAnswers}',
                  color: Colors.red,
                  icon: Icons.cancel_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          if (missedTopics.isEmpty)
            AppCard(
              child: Row(
                children: [
                  Icon(Icons.celebration_rounded, color: Theme.of(context).colorScheme.primary),
                  const SizedBox(width: 12),
                  const Expanded(child: Text('No missed questions - great work on this quiz!')),
                ],
              ),
            )
          else ...[
            Text('Topics missed', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: missedTopics
                  .map((t) => ActionChip(
                        label: Text(t.title),
                        onPressed: () => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => TopicDetailScreen(topicId: t.id)),
                        ),
                      ))
                  .toList(),
            ),
            const SizedBox(height: 20),
            Text('Questions missed', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 10),
            ...missed.map((a) {
              final matches = course?.allQuestions.where((q) => q.id == a.questionId) ?? const [];
              final questionText = matches.isNotEmpty ? matches.first.question : a.questionId;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: AppCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(questionText, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Text('Your answer: ${a.selectedAnswer}', style: Theme.of(context).textTheme.bodySmall),
                      Text('Correct answer: ${a.correctAnswer}', style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: 8),
            Text(
              'Suggested: tap a topic above to review it, then retry.',
              style: Theme.of(context).textTheme.bodySmall,
            ),
          ],
          const SizedBox(height: 24),
          if (missed.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: OutlinedButton.icon(
                onPressed: () => _retry(context, ref, QuizMode.missedQuestions, missed.length),
                icon: const Icon(Icons.replay_rounded),
                label: const Text('Review Missed Questions'),
              ),
            ),
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: OutlinedButton.icon(
              onPressed: () => _retry(context, ref, QuizMode.weakTopics, 10),
              icon: const Icon(Icons.trending_down_rounded),
              label: const Text('Retry Weak Topics'),
            ),
          ),
          FilledButton.icon(
            onPressed: () {
              ref.read(quizRunControllerProvider.notifier).clear();
              Navigator.of(context).popUntil((route) => route.isFirst);
            },
            icon: const Icon(Icons.home_rounded),
            label: const Text('Back to Dashboard'),
          ),
        ],
      ),
    );
  }

  void _retry(BuildContext context, WidgetRef ref, QuizMode mode, int count) {
    final controller = ref.read(quizRunControllerProvider.notifier);
    final actualCount = controller.start(mode: mode, count: count.clamp(1, 15));
    if (actualCount == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No questions are available for that selection yet.')),
      );
      return;
    }
    Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const QuizScreen()));
  }
}

class _ResultStat extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;
  const _ResultStat({required this.label, required this.value, required this.color, required this.icon});

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        children: [
          Icon(icon, color: color),
          const SizedBox(height: 8),
          Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
          Text(label, style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}
