import 'package:hive_flutter/hive_flutter.dart';

/// Central place for Hive box names and initialization. Storing plain
/// `Map<String, dynamic>` values (rather than generated type adapters) keeps
/// this MVP free of codegen while still giving us fast, local, structured
/// storage for user progress.
class HiveBoxes {
  static const String topicProgress = 'topic_progress_box';
  static const String quizAttempts = 'quiz_attempts_box';
  static const String quizSessions = 'quiz_sessions_box';

  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<Map>(topicProgress);
    await Hive.openBox<Map>(quizAttempts);
    await Hive.openBox<Map>(quizSessions);
  }
}
