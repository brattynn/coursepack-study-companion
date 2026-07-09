import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quiz_question.dart';
import '../providers/core_providers.dart';
import '../providers/quiz_providers.dart';
import '../widgets/app_card.dart';
import 'quiz_results_screen.dart';

class QuizScreen extends ConsumerWidget {
  const QuizScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizRunControllerProvider);
    final controller = ref.read(quizRunControllerProvider.notifier);
    final course = ref.watch(courseProvider).value;

    if (quizState == null || quizState.questions.isEmpty || course == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Quiz')),
        body: const Center(child: Text('No quiz is currently active.')),
      );
    }

    final question = quizState.currentQuestion;
    final topic = course.topicById(question.topicId);
    final total = quizState.questions.length;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _confirmExit(context, controller);
      },
      child: Scaffold(
        appBar: AppBar(
          title: Text('Question ${quizState.currentIndex + 1} of $total'),
          leading: IconButton(
            icon: const Icon(Icons.close_rounded),
            onPressed: () => _confirmExit(context, controller),
          ),
        ),
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                  child: LinearProgressIndicator(
                    value: (quizState.currentIndex + (quizState.submitted ? 1 : 0)) / total,
                    minHeight: 6,
                  ),
                ),
                const SizedBox(height: 16),
                Expanded(
                  child: ListView(
                    children: [
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(label: Text(question.difficulty.label)),
                          if (topic != null) Chip(label: Text(topic.title)),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Text(question.question, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: 20),
                      ...question.choices.map((choice) => _ChoiceTile(
                            choice: choice,
                            question: question,
                            selectedAnswer: quizState.selectedAnswer,
                            submitted: quizState.submitted,
                            onTap: () => controller.selectAnswer(choice),
                          )),
                      if (quizState.submitted) _AnswerExplanation(question: question, topic: topic?.title),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                if (!quizState.submitted)
                  FilledButton(
                    onPressed: quizState.selectedAnswer == null ? null : controller.submitAnswer,
                    child: const Text('Submit'),
                  )
                else
                  FilledButton(
                    onPressed: () => _handleNext(context, controller, quizState.isLastQuestion),
                    child: Text(quizState.isLastQuestion ? 'See Results' : 'Next Question'),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _handleNext(BuildContext context, QuizRunController controller, bool isLast) async {
    if (isLast) {
      final session = await controller.finish();
      if (!context.mounted) return;
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => QuizResultsScreen(session: session)),
      );
    } else {
      controller.nextQuestion();
    }
  }

  void _confirmExit(BuildContext context, QuizRunController controller) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Leave quiz?'),
        content: const Text('Your progress on this quiz will be lost if you leave now.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Keep Studying')),
          TextButton(
            onPressed: () {
              controller.clear();
              Navigator.pop(dialogContext);
              Navigator.of(context).pop();
            },
            child: const Text('Leave'),
          ),
        ],
      ),
    );
  }
}

class _ChoiceTile extends StatelessWidget {
  final String choice;
  final QuizQuestion question;
  final String? selectedAnswer;
  final bool submitted;
  final VoidCallback onTap;
  const _ChoiceTile({
    required this.choice,
    required this.question,
    required this.selectedAnswer,
    required this.submitted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final selected = selectedAnswer == choice;
    final isCorrectChoice = choice == question.correctAnswer;

    Color? borderColor;
    Color? backgroundColor;
    IconData? trailingIcon;
    Color? trailingColor;

    if (submitted) {
      if (isCorrectChoice) {
        borderColor = Colors.green;
        backgroundColor = Colors.green.withValues(alpha: 0.08);
        trailingIcon = Icons.check_circle_rounded;
        trailingColor = Colors.green;
      } else if (selected) {
        borderColor = Colors.red;
        backgroundColor = Colors.red.withValues(alpha: 0.08);
        trailingIcon = Icons.cancel_rounded;
        trailingColor = Colors.red;
      }
    } else if (selected) {
      borderColor = Theme.of(context).colorScheme.primary;
      backgroundColor = Theme.of(context).colorScheme.primary.withValues(alpha: 0.06);
    }

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: submitted ? null : onTap,
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: borderColor ?? Theme.of(context).colorScheme.outlineVariant),
            color: backgroundColor,
          ),
          child: Row(
            children: [
              Expanded(child: Text(choice)),
              if (trailingIcon != null) Icon(trailingIcon, color: trailingColor, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}

class _AnswerExplanation extends StatelessWidget {
  final QuizQuestion question;
  final String? topic;
  const _AnswerExplanation({required this.question, required this.topic});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Explanation', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: 8),
            Text(question.explanation),
            const SizedBox(height: 12),
            if (topic != null)
              Text('Related topic: $topic', style: Theme.of(context).textTheme.bodySmall),
            if (question.sourceReference != null)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text('Source: ${question.sourceReference}', style: Theme.of(context).textTheme.bodySmall),
              ),
          ],
        ),
      ),
    );
  }
}
