# CoursePack Study Companion

A local-first Flutter study app that turns structured course material into an interactive mastery tracker. It organizes one course into chapters, topics, notes, quizzes, weak areas, and review priorities — no login, no cloud, no backend, no AI, no paid APIs.

The bundled sample course pack covers **Computer Architecture** (foundations & performance, instructions & number representation, computer arithmetic, processor design & pipelining, and memory hierarchy), with original demo content inspired by a standard undergraduate computer architecture curriculum.

## Features

- **One course pack at a time**, loaded from a structured JSON file, kept completely separate from user progress
- **Topic-level tracking**: manual status (Not Started → Reading → Needs Work → Getting There → Confident → Mastered), a 0–5 confidence rating, and a review priority (Low/Normal/High/Urgent)
- **Five structured note fields per topic**: what I understand, what is confusing me, what I need to review, my explanation in my own words, what keeps tripping me up
- **Quiz system** with five modes: Random, Chapter, Topic, Weak Topics, and Missed Questions — with question count and difficulty filters, and graceful handling when a course pack doesn't have enough matching questions
- **Live mastery calculation** combining manual status, confidence, quiz accuracy, and review priority into a single 0–100 score per topic, rolled up to chapter and course-wide mastery
- **Weak topic detection** and a dedicated review screen
- **A recommendation engine** that suggests the single best next action based on current progress
- **Fully local persistence** via Hive — nothing leaves the device
- **Reset controls** for notes, quiz history, or all progress, each behind a confirmation dialog
- Polished, calm-but-motivating UI with light/dark support, built without any external font or asset network dependency

## Screens included

1. **Course Dashboard** — course info, overall mastery, key stats, recommended next action, weakest topics, recent quiz activity
2. **Chapters** — every chapter with its own progress bar and stats
3. **Chapter Detail** — chapter summary, topic list, "Start Chapter Quiz"
4. **Topic Detail** — full topic content (key concepts, common mistakes, vocabulary), editable status/confidence/priority, quiz performance, and the five note fields
5. **Quiz Setup** — pick a quiz mode, question count, difficulty, and (where relevant) a chapter or topic
6. **Quiz** — one question at a time, immediate feedback with explanation and source reference
7. **Quiz Results** — score, missed topics/questions, and follow-up actions
8. **Weak Topics** — every topic currently flagged as needing review
9. **Settings** — current course pack, reset controls, about section

## Data model overview

Course *content* and user *progress* are modeled and stored separately by design, so the original course pack file is never modified by using the app:

**Course content** (`lib/models/course.dart`, `lib/models/quiz_question.dart`) — loaded read-only from the course pack JSON asset:
- `Course` → `Chapter` → `Topic` → `QuizQuestion`

**User progress** (`lib/models/topic_progress.dart`, `lib/models/quiz_attempt.dart`, `lib/models/quiz_session.dart`) — read/written locally via Hive:
- `TopicProgress` — status, confidence, review priority, the five note fields, timestamps
- `QuizAttempt` — one answered question (selected/correct answer, correctness, which session it belonged to)
- `QuizSession` — one full quiz run (mode, scope, score)

The **architecture** separates concerns into `models/`, `services/` (`CoursePackLoader`, `MasteryCalculator`, `QuizService`, `RecommendationService`), `repositories/` (`ProgressRepository`, the only thing that talks to Hive), `providers/` (Riverpod, wiring everything together and re-deriving mastery/recommendations whenever progress changes), `screens/`, `widgets/`, and `theme/`.

## How course packs work

A course pack is a single JSON file describing a course's chapters, topics, and quiz questions — see `assets/course_packs/computer-architecture-demo.json` for the full example. Shape:

```json
{
  "id": "computer-architecture-demo",
  "title": "Computer Architecture Study Companion",
  "description": "...",
  "targetCompletionDate": "2026-08-15",
  "chapters": [
    {
      "id": "chapter-1",
      "title": "Chapter 1: Foundations of Computing",
      "orderIndex": 1,
      "summary": "...",
      "topics": [
        {
          "id": "binary-number-systems",
          "title": "Binary Number Systems",
          "summary": "...",
          "keyConcepts": ["..."],
          "commonMistakes": ["..."],
          "importantVocabulary": ["..."],
          "sourceReference": "Unit 2 - Below Your Program",
          "estimatedStudyMinutes": 20,
          "questions": [
            {
              "id": "q-binary-001",
              "chapterId": "chapter-1",
              "topicId": "binary-number-systems",
              "question": "What base is the binary number system?",
              "choices": ["Base 2", "Base 8", "Base 10", "Base 16"],
              "correctAnswer": "Base 2",
              "explanation": "...",
              "difficulty": "easy",
              "sourceReference": "Unit 2 - Below Your Program"
            }
          ]
        }
      ]
    }
  ]
}
```

`CoursePackLoader` (`lib/services/course_pack_loader.dart`) parses this into the `Course` model with defensive handling of missing/invalid fields, surfacing a friendly error to the dashboard instead of crashing if a course pack fails to load.

## How to run

Requirements: [Flutter](https://flutter.dev) 3.x with the web, and/or Windows/Android toolchains enabled (`flutter doctor`).

```bash
flutter pub get
flutter run              # picks a connected device, or:
flutter run -d chrome    # web
flutter run -d windows   # Windows desktop
```

Run the test suite with:

```bash
flutter test
```

## How to replace the sample course pack

1. Author a new JSON file following the shape above (or generate one from lesson PDFs/notes — that's the intended future workflow).
2. Drop it into `assets/course_packs/` and list it in the `flutter.assets` section of `pubspec.yaml` if it's a new file.
3. Point `CoursePackLoader.defaultAssetPath` (`lib/services/course_pack_loader.dart`) at the new file.
4. Run `flutter pub get` and restart the app.

Because course content and user progress are stored separately, swapping the course pack never touches or requires resetting saved progress for a different course pack's topic IDs (though progress is keyed by topic ID, so a genuinely different course pack starts with fresh progress).

## Future improvements

Intentionally out of scope for this MVP, but the architecture is built to accommodate them later:

- PDF import inside the app (generating a course pack directly from lesson PDFs)
- AI-generated quiz questions
- Spaced repetition scheduling
- Calendar reminders
- Multiple active courses at once
- Cloud sync
- Account login
- Export notes to Markdown/PDF
- Voice quiz mode
- Exam readiness prediction

## Portfolio summary

CoursePack Study Companion is a local-first Flutter study app that turns structured course material into an interactive mastery tracker. The app organizes a course into chapters, topics, notes, quizzes, weak areas, and review priorities. It demonstrates reusable content-pack architecture, local persistence, progress tracking, and learner-focused UX design.
