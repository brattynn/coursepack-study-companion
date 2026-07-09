import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/core_providers.dart';
import '../providers/progress_providers.dart';
import '../widgets/app_card.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final course = ref.watch(courseProvider).value;

    return Scaffold(
      appBar: AppBar(title: const Text('Settings')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          AppCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Current course pack', style: Theme.of(context).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(course?.title ?? 'No course pack loaded'),
              ],
            ),
          ),
          const SizedBox(height: 12),
          const AppCard(
            child: Row(
              children: [
                Icon(Icons.info_outline_rounded),
                SizedBox(width: 12),
                Text('CoursePack Study Companion · v1.0.0 (MVP)'),
              ],
            ),
          ),
          const SizedBox(height: 24),
          Text('Data', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          _SettingsAction(
            icon: Icons.file_download_outlined,
            title: 'Export notes',
            subtitle: 'Coming in a future update.',
            onTap: () => _showComingSoon(context, 'Exporting notes to Markdown/PDF'),
          ),
          const SizedBox(height: 10),
          _SettingsAction(
            icon: Icons.note_alt_outlined,
            title: 'Reset notes',
            subtitle: 'Clears all written notes, but keeps status, confidence, and quiz history.',
            destructive: true,
            onTap: () => _confirmAndRun(
              context,
              ref,
              title: 'Reset all notes?',
              message: 'This clears everything you\'ve written under "What I understand", "What is '
                  'confusing me", and the other note fields for every topic. This cannot be undone.',
              action: (ref) => ref.read(progressActionsProvider).resetNotes(),
            ),
          ),
          const SizedBox(height: 10),
          _SettingsAction(
            icon: Icons.history_toggle_off_rounded,
            title: 'Reset quiz history',
            subtitle: 'Clears all quiz attempts and sessions, resetting quiz accuracy stats.',
            destructive: true,
            onTap: () => _confirmAndRun(
              context,
              ref,
              title: 'Reset quiz history?',
              message: 'This permanently deletes every quiz attempt and session. Topic status, '
                  'confidence, and notes are kept. This cannot be undone.',
              action: (ref) => ref.read(progressActionsProvider).resetQuizHistory(),
            ),
          ),
          const SizedBox(height: 10),
          _SettingsAction(
            icon: Icons.restart_alt_rounded,
            title: 'Reset all progress',
            subtitle: 'Clears status, confidence, notes, and quiz history for every topic.',
            destructive: true,
            onTap: () => _confirmAndRun(
              context,
              ref,
              title: 'Reset all progress?',
              message: 'This resets every topic to Not Started and permanently deletes all notes '
                  'and quiz history. The course pack itself is not affected. This cannot be undone.',
              action: (ref) async {
                await ref.read(progressActionsProvider).resetAllProgress();
                await ref.read(progressActionsProvider).resetQuizHistory();
              },
            ),
          ),
          const SizedBox(height: 24),
          Text('About this app', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          AppCard(
            child: Text(
              'CoursePack Study Companion is a local-first Flutter study app that turns structured '
              'course material into an interactive mastery tracker. It organizes a course into '
              'chapters, topics, notes, quizzes, weak areas, and review priorities - all stored on '
              'this device, with no account and no cloud sync.',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
        ],
      ),
    );
  }

  void _showComingSoon(BuildContext context, String feature) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Coming soon'),
        content: Text('$feature is planned for a future update, not part of this MVP.'),
        actions: [TextButton(onPressed: () => Navigator.pop(context), child: const Text('OK'))],
      ),
    );
  }

  void _confirmAndRun(
    BuildContext context,
    WidgetRef ref, {
    required String title,
    required String message,
    required Future<void> Function(WidgetRef ref) action,
  }) {
    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () async {
              Navigator.pop(dialogContext);
              await action(ref);
              if (context.mounted) {
                ScaffoldMessenger.of(context)
                    .showSnackBar(const SnackBar(content: Text('Done.')));
              }
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }
}

class _SettingsAction extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  final bool destructive;

  const _SettingsAction({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.destructive = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = destructive ? Theme.of(context).colorScheme.error : Theme.of(context).colorScheme.primary;
    return AppCard(
      onTap: onTap,
      child: Row(
        children: [
          Icon(icon, color: color),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: TextStyle(fontWeight: FontWeight.w700, color: color)),
                const SizedBox(height: 2),
                Text(subtitle, style: Theme.of(context).textTheme.bodySmall),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded),
        ],
      ),
    );
  }
}
