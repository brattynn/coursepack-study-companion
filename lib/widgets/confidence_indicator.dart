import 'package:flutter/material.dart';

/// A 0-5 confidence rating shown as dots. When [onChanged] is provided the
/// dots become tappable, letting the user set their confidence directly.
class ConfidenceIndicator extends StatelessWidget {
  final int confidence;
  final ValueChanged<int>? onChanged;
  final double size;

  const ConfidenceIndicator({
    super.key,
    required this.confidence,
    this.onChanged,
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme.primary;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(5, (i) {
        final filled = i < confidence;
        final dot = Container(
          margin: const EdgeInsets.symmetric(horizontal: 2),
          width: size,
          height: size,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled ? color : color.withValues(alpha: 0.15),
          ),
        );
        if (onChanged == null) return dot;
        return InkWell(
          borderRadius: BorderRadius.circular(999),
          onTap: () => onChanged!(i + 1),
          child: dot,
        );
      }),
    );
  }
}
