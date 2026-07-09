import 'package:flutter/material.dart';

import '../models/topic_progress.dart';

/// Calm-but-motivating palette: deep indigo as the primary "focus" color,
/// teal/green for mastery and success, amber/red reserved for topics that
/// need attention. Kept in one place so status colors stay consistent
/// across cards, chips, and progress bars.
class AppColors {
  AppColors._();

  static const Color primary = Color(0xFF4F46E5); // indigo
  static const Color primaryDark = Color(0xFF6366F1);
  static const Color secondary = Color(0xFF0D9488); // teal

  static const Color mastered = Color(0xFF0D9488); // teal
  static const Color confident = Color(0xFF22C55E); // green
  static const Color gettingThere = Color(0xFF3B82F6); // blue
  static const Color needsWork = Color(0xFFF59E0B); // amber
  static const Color reading = Color(0xFF8B5CF6); // violet
  static const Color notStarted = Color(0xFF94A3B8); // slate

  static const Color priorityLow = Color(0xFF94A3B8);
  static const Color priorityNormal = Color(0xFF3B82F6);
  static const Color priorityHigh = Color(0xFFF59E0B);
  static const Color priorityUrgent = Color(0xFFEF4444);

  static Color statusColor(TopicStatus status) {
    switch (status) {
      case TopicStatus.notStarted:
        return notStarted;
      case TopicStatus.reading:
        return reading;
      case TopicStatus.needsWork:
        return needsWork;
      case TopicStatus.gettingThere:
        return gettingThere;
      case TopicStatus.confident:
        return confident;
      case TopicStatus.mastered:
        return mastered;
    }
  }

  static Color priorityColor(ReviewPriority priority) {
    switch (priority) {
      case ReviewPriority.low:
        return priorityLow;
      case ReviewPriority.normal:
        return priorityNormal;
      case ReviewPriority.high:
        return priorityHigh;
      case ReviewPriority.urgent:
        return priorityUrgent;
    }
  }

  static Color masteryColor(double score) {
    if (score >= 90) return mastered;
    if (score >= 70) return confident;
    if (score >= 45) return gettingThere;
    if (score >= 20) return needsWork;
    return notStarted;
  }
}

class AppTheme {
  AppTheme._();

  static ThemeData light() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primary,
        brightness: Brightness.light,
      ),
      scaffoldBackgroundColor: const Color(0xFFF7F8FC),
    );
    return _applyShared(base);
  }

  static ThemeData dark() {
    final base = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      colorScheme: ColorScheme.fromSeed(
        seedColor: AppColors.primaryDark,
        brightness: Brightness.dark,
      ),
      scaffoldBackgroundColor: const Color(0xFF0F1115),
    );
    return _applyShared(base);
  }

  static ThemeData _applyShared(ThemeData base) {
    // Uses the platform's system font stack rather than a runtime-fetched
    // web font, keeping the app's typography fully offline and consistent
    // with its local-first design.
    final textTheme = base.textTheme.apply(fontSizeFactor: 1.0);
    return base.copyWith(
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: base.scaffoldBackgroundColor,
        foregroundColor: base.colorScheme.onSurface,
        elevation: 0,
        centerTitle: false,
        titleTextStyle: TextStyle(
          fontSize: 20,
          fontWeight: FontWeight.w700,
          color: base.colorScheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: base.colorScheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: base.colorScheme.outlineVariant.withValues(alpha: 0.4)),
        ),
        margin: EdgeInsets.zero,
      ),
      chipTheme: base.chipTheme.copyWith(
        shape: const StadiumBorder(),
        side: BorderSide.none,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
          textStyle: const TextStyle(fontWeight: FontWeight.w600),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: base.colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        contentPadding: const EdgeInsets.all(16),
      ),
      dividerTheme: DividerThemeData(color: base.colorScheme.outlineVariant.withValues(alpha: 0.4)),
    );
  }
}
