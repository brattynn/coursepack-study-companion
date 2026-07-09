import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/course.dart';
import '../repositories/progress_repository.dart';
import '../services/course_pack_loader.dart';
import '../services/mastery_calculator.dart';
import '../services/quiz_service.dart';
import '../services/recommendation_service.dart';

final coursePackLoaderProvider = Provider<CoursePackLoader>((ref) => const CoursePackLoader());

final progressRepositoryProvider = Provider<ProgressRepository>((ref) => ProgressRepository());

final masteryCalculatorProvider = Provider<MasteryCalculator>((ref) => const MasteryCalculator());

final quizServiceProvider = Provider<QuizService>((ref) => QuizService());

final recommendationServiceProvider =
    Provider<RecommendationService>((ref) => const RecommendationService());

/// Loads the active course pack. Any parse/format error surfaces as an
/// [AsyncError] so screens can show a friendly "course pack failed to load"
/// message instead of crashing.
final courseProvider = FutureProvider<Course>((ref) async {
  final loader = ref.watch(coursePackLoaderProvider);
  return loader.loadFromAsset();
});
