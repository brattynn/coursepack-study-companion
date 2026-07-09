import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A rounded progress bar for a 0-100 mastery/progress score, color-coded
/// by how far along it is.
class MasteryBar extends StatelessWidget {
  final double score;
  final double height;
  final bool showLabel;

  const MasteryBar({super.key, required this.score, this.height = 8, this.showLabel = false});

  @override
  Widget build(BuildContext context) {
    final clamped = score.clamp(0, 100).toDouble();
    final color = AppColors.masteryColor(clamped);
    final track = Theme.of(context).colorScheme.surfaceContainerHighest;

    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LayoutBuilder(builder: (context, constraints) {
        return Stack(
          children: [
            Container(height: height, color: track),
            AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              height: height,
              width: constraints.maxWidth * (clamped / 100),
              color: color,
            ),
          ],
        );
      }),
    );

    if (!showLabel) return bar;

    return Row(
      children: [
        Expanded(child: bar),
        const SizedBox(width: 10),
        Text(
          '${clamped.round()}%',
          style: TextStyle(fontWeight: FontWeight.w700, color: color, fontSize: 13),
        ),
      ],
    );
  }
}
