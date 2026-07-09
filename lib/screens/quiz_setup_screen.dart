import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/quiz_question.dart';
import '../models/quiz_session.dart';
import '../providers/core_providers.dart';
import '../providers/mastery_providers.dart';
import '../providers/progress_providers.dart';
import '../providers/quiz_providers.dart';
import '../widgets/app_card.dart';
import 'quiz_screen.dart';

class QuizSetupScreen extends ConsumerStatefulWidget {
  final QuizMode initialMode;
  final String? initialChapterId;
  final String? initialTopicId;

  const QuizSetupScreen({
    super.key,
    this.initialMode = QuizMode.random,
    this.initialChapterId,
    this.initialTopicId,
  });

  @override
  ConsumerState<QuizSetupScreen> createState() => _QuizSetupScreenState();
}

class _QuizSetupScreenState extends ConsumerState<QuizSetupScreen> {
  late QuizMode _mode;
  String? _chapterId;
  String? _topicId;
  int _count = 10;
  QuestionDifficulty? _difficulty;
  String? _error;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
    _chapterId = widget.initialChapterId;
    _topicId = widget.initialTopicId;
  }

  @override
  Widget build(BuildContext context) {
    final courseAsync = ref.watch(courseProvider);
    final weakTopics = ref.watch(weakTopicsProvider);
    final allAttempts = ref.watch(allAttemptsProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Quiz Setup')),
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Could not load course: $err')),
        data: (course) {
          final chapterId = _chapterId ?? course.chapters.firstOrNull?.id;
          final topicId = _topicId ?? course.allTopics.firstOrNull?.id;

          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text('Quiz mode', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              RadioGroup<QuizMode>(
                groupValue: _mode,
                onChanged: (m) => setState(() {
                  _mode = m!;
                  _error = null;
                }),
                child: Column(
                  children: QuizMode.values
                      .map((mode) => RadioListTile<QuizMode>(
                            value: mode,
                            title: Text(mode.label),
                            subtitle: Text(_modeDescription(mode, weakTopics.length, allAttempts.length)),
                            contentPadding: EdgeInsets.zero,
                          ))
                      .toList(),
                ),
              ),
              const SizedBox(height: 12),
              if (_mode == QuizMode.chapter) ...[
                Text('Chapter', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                _Dropdown<String>(
                  value: chapterId,
                  items: course.chapters
                      .map((c) => DropdownMenuItem(value: c.id, child: Text(c.title)))
                      .toList(),
                  onChanged: (v) => setState(() => _chapterId = v),
                ),
                const SizedBox(height: 16),
              ],
              if (_mode == QuizMode.topic) ...[
                Text('Topic', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                _Dropdown<String>(
                  value: topicId,
                  items: course.allTopics
                      .map((t) => DropdownMenuItem(value: t.id, child: Text(t.title)))
                      .toList(),
                  onChanged: (v) => setState(() => _topicId = v),
                ),
                const SizedBox(height: 16),
              ],
              Text('Number of questions', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [5, 10, 15].map((n) {
                  return ChoiceChip(
                    label: Text('$n'),
                    selected: _count == n,
                    onSelected: (_) => setState(() => _count = n),
                  );
                }).toList(),
              ),
              const SizedBox(height: 16),
              Text('Difficulty', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                children: [
                  ChoiceChip(
                    label: const Text('Any'),
                    selected: _difficulty == null,
                    onSelected: (_) => setState(() => _difficulty = null),
                  ),
                  ...QuestionDifficulty.values.map((d) => ChoiceChip(
                        label: Text(d.label),
                        selected: _difficulty == d,
                        onSelected: (_) => setState(() => _difficulty = d),
                      )),
                ],
              ),
              const SizedBox(height: 24),
              if (_error != null) ...[
                AppCard(
                  child: Row(
                    children: [
                      Icon(Icons.info_outline_rounded, color: Theme.of(context).colorScheme.error),
                      const SizedBox(width: 10),
                      Expanded(child: Text(_error!)),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],
              FilledButton.icon(
                onPressed: () => _startQuiz(context, chapterId, topicId),
                icon: const Icon(Icons.play_arrow_rounded),
                label: const Text('Start Quiz'),
              ),
            ],
          );
        },
      ),
    );
  }

  String _modeDescription(QuizMode mode, int weakTopicCount, int attemptCount) {
    switch (mode) {
      case QuizMode.random:
        return 'Pulls questions from the whole course.';
      case QuizMode.chapter:
        return 'Pulls questions from one chapter.';
      case QuizMode.topic:
        return 'Pulls questions from one topic.';
      case QuizMode.weakTopics:
        return weakTopicCount == 0
            ? 'No weak topics yet - complete some topics first.'
            : 'Pulls questions from $weakTopicCount weak topic${weakTopicCount == 1 ? '' : 's'}.';
      case QuizMode.missedQuestions:
        return attemptCount == 0
            ? 'No quiz history yet - take a quiz first.'
            : 'Pulls questions you previously answered incorrectly.';
    }
  }

  void _startQuiz(BuildContext context, String? chapterId, String? topicId) {
    if (_mode == QuizMode.chapter && chapterId == null) {
      setState(() => _error = 'This course pack has no chapters to quiz on.');
      return;
    }
    if (_mode == QuizMode.topic && topicId == null) {
      setState(() => _error = 'This course pack has no topics to quiz on.');
      return;
    }

    final controller = ref.read(quizRunControllerProvider.notifier);
    final actualCount = controller.start(
      mode: _mode,
      count: _count,
      chapterId: _mode == QuizMode.chapter ? chapterId : null,
      topicId: _mode == QuizMode.topic ? topicId : null,
      difficulty: _difficulty,
    );

    if (actualCount == 0) {
      setState(() {
        _error = 'No questions are available for this selection yet. Try a different mode, '
            'chapter, topic, or difficulty.';
      });
      return;
    }

    setState(() => _error = null);
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const QuizScreen()));
  }
}

class _Dropdown<T> extends StatelessWidget {
  final T? value;
  final List<DropdownMenuItem<T>> items;
  final ValueChanged<T?> onChanged;
  const _Dropdown({required this.value, required this.items, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          value: value,
          isExpanded: true,
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }
}

extension _FirstOrNull<T> on List<T> {
  T? get firstOrNull => isEmpty ? null : first;
}
