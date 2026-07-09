import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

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

class TopicDetailScreen extends ConsumerStatefulWidget {
  final String topicId;
  const TopicDetailScreen({super.key, required this.topicId});

  @override
  ConsumerState<TopicDetailScreen> createState() => _TopicDetailScreenState();
}

class _TopicDetailScreenState extends ConsumerState<TopicDetailScreen> {
  late final TextEditingController _understandCtrl;
  late final TextEditingController _confusingCtrl;
  late final TextEditingController _reviewCtrl;
  late final TextEditingController _ownWordsCtrl;
  late final TextEditingController _trippingCtrl;
  bool _initialized = false;
  bool _dirty = false;

  @override
  void initState() {
    super.initState();
    _understandCtrl = TextEditingController();
    _confusingCtrl = TextEditingController();
    _reviewCtrl = TextEditingController();
    _ownWordsCtrl = TextEditingController();
    _trippingCtrl = TextEditingController();
  }

  void _seedControllers(TopicProgress progress) {
    if (_initialized) return;
    _understandCtrl.text = progress.whatIUnderstand;
    _confusingCtrl.text = progress.whatIsConfusing;
    _reviewCtrl.text = progress.whatINeedToReview;
    _ownWordsCtrl.text = progress.explanationInMyOwnWords;
    _trippingCtrl.text = progress.whatKeepsTrippingMeUp;
    _initialized = true;
  }

  @override
  void dispose() {
    _understandCtrl.dispose();
    _confusingCtrl.dispose();
    _reviewCtrl.dispose();
    _ownWordsCtrl.dispose();
    _trippingCtrl.dispose();
    super.dispose();
  }

  Future<void> _saveNotes(TopicProgress current) async {
    final updated = current.copyWith(
      whatIUnderstand: _understandCtrl.text,
      whatIsConfusing: _confusingCtrl.text,
      whatINeedToReview: _reviewCtrl.text,
      explanationInMyOwnWords: _ownWordsCtrl.text,
      whatKeepsTrippingMeUp: _trippingCtrl.text,
      lastReviewedAt: DateTime.now(),
    );
    await ref.read(progressActionsProvider).saveTopicProgress(updated);
    setState(() => _dirty = false);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Notes saved.'), duration: Duration(seconds: 1)),
      );
    }
  }

  Future<void> _setStatus(TopicProgress current, TopicStatus status) async {
    await ref.read(progressActionsProvider).saveTopicProgress(
          current.copyWith(status: status, lastReviewedAt: DateTime.now()),
        );
  }

  Future<void> _setConfidence(TopicProgress current, int confidence) async {
    await ref.read(progressActionsProvider).saveTopicProgress(
          current.copyWith(confidence: confidence, lastReviewedAt: DateTime.now()),
        );
  }

  Future<void> _setPriority(TopicProgress current, ReviewPriority priority) async {
    await ref.read(progressActionsProvider).saveTopicProgress(
          current.copyWith(reviewPriority: priority, lastReviewedAt: DateTime.now()),
        );
  }

  @override
  Widget build(BuildContext context) {
    final courseAsync = ref.watch(courseProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Topic')),
      body: courseAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, st) => Center(child: Text('Could not load topic: $err')),
        data: (course) {
          final topic = course.topicById(widget.topicId);
          if (topic == null) {
            return const Center(child: Text('This topic could not be found.'));
          }
          final progress = ref.watch(topicProgressProvider(widget.topicId));
          _seedControllers(progress);
          final mastery = ref.watch(masteryByTopicProvider)[widget.topicId];
          final chapter = course.chapterForTopic(widget.topicId);

          return _buildBody(context, course, chapter, topic, progress, mastery);
        },
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    Course course,
    Chapter? chapter,
    Topic topic,
    TopicProgress progress,
    dynamic mastery,
  ) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        if (chapter != null)
          Text(chapter.title.toUpperCase(),
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(topic.title, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        Text(topic.summary, style: Theme.of(context).textTheme.bodyMedium),
        if (topic.sourceReference != null) ...[
          const SizedBox(height: 6),
          Text('Source: ${topic.sourceReference}', style: Theme.of(context).textTheme.bodySmall),
        ],
        const SizedBox(height: 16),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            StatusChip(status: progress.status),
            _PriorityPicker(current: progress.reviewPriority, onChanged: (p) => _setPriority(progress, p)),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text('Confidence: ', style: Theme.of(context).textTheme.bodyMedium),
            ConfidenceIndicator(confidence: progress.confidence, onChanged: (c) => _setConfidence(progress, c)),
          ],
        ),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => QuizSetupScreen(initialMode: QuizMode.topic, initialTopicId: topic.id),
                )),
                icon: const Icon(Icons.quiz_rounded),
                label: const Text('Start Topic Quiz'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            OutlinedButton(
              onPressed: () => _setStatus(progress, TopicStatus.needsWork),
              child: const Text('Mark as Needs Work'),
            ),
            OutlinedButton(
              onPressed: () => _setStatus(progress, TopicStatus.confident),
              child: const Text('Mark as Confident'),
            ),
            OutlinedButton(
              onPressed: () => _setStatus(progress, TopicStatus.mastered),
              child: const Text('Mark as Mastered'),
            ),
            _StatusDropdown(current: progress.status, onChanged: (s) => _setStatus(progress, s)),
          ],
        ),
        const SizedBox(height: 24),
        _QuizPerformanceCard(topicId: topic.id, mastery: mastery),
        const SizedBox(height: 20),
        _InfoSection(title: 'Key concepts', items: topic.keyConcepts, icon: Icons.key_rounded),
        _InfoSection(title: 'Common mistakes', items: topic.commonMistakes, icon: Icons.warning_amber_rounded),
        _InfoSection(title: 'Important vocabulary', items: topic.importantVocabulary, icon: Icons.menu_book_rounded),
        const SizedBox(height: 8),
        Text('My notes', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(
          'These notes are yours - write freely, they save locally on this device.',
          style: Theme.of(context).textTheme.bodySmall,
        ),
        const SizedBox(height: 12),
        _NoteField(label: 'What I understand', controller: _understandCtrl, onChangedMark: _markDirty),
        _NoteField(label: 'What is confusing me', controller: _confusingCtrl, onChangedMark: _markDirty),
        _NoteField(label: 'What I need to review', controller: _reviewCtrl, onChangedMark: _markDirty),
        _NoteField(label: 'My explanation in my own words', controller: _ownWordsCtrl, onChangedMark: _markDirty),
        _NoteField(label: 'What keeps tripping me up?', controller: _trippingCtrl, onChangedMark: _markDirty),
        const SizedBox(height: 8),
        FilledButton.icon(
          onPressed: () => _saveNotes(progress),
          icon: const Icon(Icons.save_rounded),
          label: Text(_dirty ? 'Save Notes*' : 'Save Notes'),
        ),
        if (progress.lastReviewedAt != null) ...[
          const SizedBox(height: 10),
          Text(
            'Last reviewed ${DateFormat.yMMMd().add_jm().format(progress.lastReviewedAt!)}',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
        const SizedBox(height: 32),
      ],
    );
  }

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }
}

class _InfoSection extends StatelessWidget {
  final String title;
  final List<String> items;
  final IconData icon;
  const _InfoSection({required this.title, required this.items, required this.icon});

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: AppCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 18, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(title, style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: 10),
            ...items.map((item) => Padding(
                  padding: const EdgeInsets.only(bottom: 6),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('•  '),
                      Expanded(child: Text(item)),
                    ],
                  ),
                )),
          ],
        ),
      ),
    );
  }
}

class _NoteField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final VoidCallback onChangedMark;
  const _NoteField({required this.label, required this.controller, required this.onChangedMark});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: TextField(
        controller: controller,
        maxLines: 3,
        onChanged: (_) => onChangedMark(),
        decoration: InputDecoration(labelText: label, alignLabelWithHint: true),
      ),
    );
  }
}

class _StatusDropdown extends StatelessWidget {
  final TopicStatus current;
  final ValueChanged<TopicStatus> onChanged;
  const _StatusDropdown({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: DropdownButton<TopicStatus>(
          value: current,
          items: TopicStatus.values
              .map((s) => DropdownMenuItem(value: s, child: Text(s.label)))
              .toList(),
          onChanged: (s) {
            if (s != null) onChanged(s);
          },
        ),
      ),
    );
  }
}

class _PriorityPicker extends StatelessWidget {
  final ReviewPriority current;
  final ValueChanged<ReviewPriority> onChanged;
  const _PriorityPicker({required this.current, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    return DropdownButtonHideUnderline(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
        ),
        child: DropdownButton<ReviewPriority>(
          value: current,
          items: ReviewPriority.values
              .map((p) => DropdownMenuItem(value: p, child: Text('${p.label} priority')))
              .toList(),
          onChanged: (p) {
            if (p != null) onChanged(p);
          },
        ),
      ),
    );
  }
}

class _QuizPerformanceCard extends ConsumerWidget {
  final String topicId;
  final dynamic mastery;
  const _QuizPerformanceCard({required this.topicId, required this.mastery});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final attempts = ref.watch(attemptsForTopicProvider(topicId));
    final accuracy = mastery?.quizAccuracy as double?;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Quiz performance', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          if (attempts.isEmpty)
            Text('No quiz attempts yet for this topic.', style: Theme.of(context).textTheme.bodySmall)
          else ...[
            MasteryBar(score: accuracy ?? 0, showLabel: true),
            const SizedBox(height: 8),
            Text('${attempts.length} attempt${attempts.length == 1 ? '' : 's'} recorded',
                style: Theme.of(context).textTheme.bodySmall),
            if (accuracy != null && accuracy >= 85)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  'Your quiz accuracy is strong here - consider marking this topic Confident or Mastered if it feels solid.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
          ],
        ],
      ),
    );
  }
}
