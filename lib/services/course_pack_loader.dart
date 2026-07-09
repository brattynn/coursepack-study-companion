import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../models/course.dart';

/// Loads a [Course] from a bundled course pack JSON asset. Keeping this as
/// its own service (rather than inlining the parse in a provider) makes it
/// easy to later swap in a course pack loaded from a file the user imports,
/// or one generated from PDFs, without touching the rest of the app.
class CoursePackLoader {
  const CoursePackLoader();

  /// Path to the course pack used for this MVP. In the future this could
  /// become a parameter so the app can support multiple course packs.
  static const String defaultAssetPath = 'assets/course_packs/computer-architecture-demo.json';

  Future<Course> loadFromAsset([String assetPath = defaultAssetPath]) async {
    final raw = await rootBundle.loadString(assetPath);
    return loadFromJsonString(raw);
  }

  Course loadFromJsonString(String raw) {
    final Map<String, dynamic> json;
    try {
      json = jsonDecode(raw) as Map<String, dynamic>;
    } on FormatException catch (e) {
      throw CoursePackFormatException('Course pack is not valid JSON: ${e.message}');
    }
    return Course.fromJson(json);
  }
}
