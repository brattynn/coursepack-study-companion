import 'dart:io';
import 'dart:ui';

import 'package:coursepack_study_companion/data/hive_boxes.dart';
import 'package:coursepack_study_companion/main.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';

void main() {
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('coursepack_study_companion_test');
    Hive.init(dir.path);
    await Hive.openBox<Map>(HiveBoxes.topicProgress);
    await Hive.openBox<Map>(HiveBoxes.quizAttempts);
    await Hive.openBox<Map>(HiveBoxes.quizSessions);
  });

  testWidgets('Dashboard loads the bundled course pack and shows its title', (tester) async {
    // A tall virtual screen means the whole dashboard is on-screen, so
    // Flutter's lazy sliver list actually builds every widget instead of
    // culling anything below the fold.
    await tester.binding.setSurfaceSize(const Size(800, 2400));
    addTearDown(() => tester.binding.setSurfaceSize(null));

    await tester.pumpWidget(const ProviderScope(child: CoursePackStudyCompanionApp()));
    // Asset loading resolves via a real platform-channel round trip, which
    // FakeAsync's microtask flushing alone doesn't drive - runAsync steps
    // out of FakeAsync so the real Future actually completes.
    await tester.runAsync(() => Future<void>.delayed(const Duration(milliseconds: 100)));
    await tester.pump();
    await tester.pump();

    expect(find.text('Computer Architecture Study Companion'), findsOneWidget);
    expect(find.text('Continue Studying'), findsOneWidget);
    expect(find.text('Start Random Quiz'), findsOneWidget);
  });
}
