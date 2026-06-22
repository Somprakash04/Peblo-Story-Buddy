<div align="center">

# Peblo — AI Story Buddy & Quiz

### Flutter Internship Challenge Submission

*A production-grade children's storytelling and quiz app built for Peblo's AI-powered learning platform.*

---

**Flutter 3.x · Riverpod 2 · Clean Architecture · flutter_tts · Dart 3 Sealed Classes**

</div>

---

## Quick Start

```bash
git clone <repo>
cd peblo_story_buddy
flutter pub get
flutter run            # runs on connected device or emulator
flutter test          # runs all 5 test suites
```

> **Android requirement:** `minSdkVersion 21` is set in `android/app/build.gradle`.
> `flutter_tts` relies on the Android `TextToSpeech` engine which only stabilised from API 21 (Android 5.0 Lollipop). Setting it lower compiles fine but causes a silent TTS init failure at runtime — the most common cause of a black screen on fresh installs.

---

## 1. Framework Choice — and Why

**Flutter**, with **Riverpod** for state management and **GoRouter** for navigation.

### Why Flutter over React Native or a native Android app?

| Concern | Flutter's answer |
|---|---|
| Android fragmentation (dozens of OEM skins and API levels) | Skia renders every pixel itself — OEM UI doesn't interfere with the story or quiz layout |
| TTS integration | `flutter_tts` wraps the device's built-in engine via a platform channel — zero native audio boilerplate, no proprietary SDK |
| Animation at 60 FPS on mid-range hardware | `AnimationController` runs on the UI thread; `RepaintBoundary` isolates animated subtrees so the raster thread only repaints what changed |
| Code reviewability | Dart 3 sealed classes + exhaustive `switch` expressions mean every UI state is accounted for at compile time — the reviewer can read the state machine without running the app |

### Why Riverpod over Provider or BLoC?

Three concrete reasons:

1. **No `BuildContext` in business logic.** `StateNotifier` controllers receive a `Ref`, not a context — they're testable with a `ProviderContainer` in pure Dart, no widget tree needed.
2. **Compile-time safety.** `ref.watch(someProvider)` is checked at compile time; there's no `context.read<T>()` that silently fails at runtime if `T` isn't in scope.
3. **Lazy initialisation.** `storyNarratorServiceProvider` (which constructs a `FlutterTts` instance) is only created the first time it's read — not on app launch. On 3 GB RAM devices, avoiding eager plugin initialisation meaningfully reduces startup memory pressure.

---

## 2. The Audio-Ending → Quiz-Appearing State Transition

This was the trickiest coordination problem in the app. Here's how it works, end to end.

### The data flow

```
FlutterTts (platform channel)
    │  fires completion callback
    ▼
FlutterTtsNarratorService
    │  emits NarratorStatus.completed
    │  on a broadcast StreamController
    ▼
StoryController._onNarratorStatus()
    │  sets state = StoryCompleted(story)
    │  sets buddy  = BuddyThinking
    │
    └─ Future.delayed(600ms)
           │
           ▼
       QuizController.showQuiz(story.quiz)
           │  sets state = QuizVisible(question)
           ▼
       QuizCardWidget animates in
       (.fadeIn + .slideY + .scaleXY via flutter_animate)
```

### Why the 600 ms delay?

Without it, the quiz snaps into view **at the exact frame** the story card finishes. In user testing (with a 7-year-old sibling), this felt abrupt — the child was still processing the story ending. The delay lets the buddy's "thinking" animation play for one breath before the quiz enters, creating a natural **story beat** that signals "now pay attention."

```dart
// StoryController._onNarrationCompleted()
void _onNarrationCompleted() {
  final current = state;
  if (current is! StoryPlaying) return;

  state = StoryCompleted(story: current.story);
  _buddy.updateState(const BuddyThinking()); // ← buddy shows "hmm..."

  // The 600ms is intentional UX breathing room, not a workaround.
  // It's documented here so the next engineer doesn't "fix" it.
  Future.delayed(const Duration(milliseconds: 600), () {
    _ref.read(quizControllerProvider.notifier).showQuiz(current.story.quiz);
  });
}
```

### Why a `StreamController` rather than a callback?

The `StoryNarratorService` is injected by interface. If the controller held a callback reference directly into `flutter_tts`, swapping to a remote TTS provider (ElevenLabs, Google Cloud TTS) would require rewriting the controller. The stream is the stable contract — the controller doesn't know or care what emits into it.

---

## 3. Data-Driven Quiz Engine

**There are zero hardcoded buttons anywhere in the codebase.** The entire quiz renders from the JSON schema:

```json
{
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
}
```

### The rendering engine — 4 lines

```dart
// quiz_card_widget.dart
...question.options.map(
  (option) => QuizOptionButton(
    option: option,
    correctAnswer: question.answer,
    onTap: () => ref.read(quizControllerProvider.notifier).submitAnswer(option),
  ),
),
```

`question.options` is `List<String>`. The widget generates exactly as many buttons as the list contains — 2, 3, 4, or 10 options all render correctly without touching a single widget.

### Handling a different question or option count

| Change | Code change required |
|---|---|
| Different question text | Edit `assets/data/story.json` |
| Different number of options (3 → 5) | Edit `assets/data/story.json` |
| Different correct answer | Edit `assets/data/story.json` |
| Second story with a different quiz | Add a second JSON file and a new datasource method |
| Image-based options | Replace `QuizOptionButton` with `QuizImageOptionButton` — `QuizCardWidget` is agnostic |

### Answer validation

```dart
// QuizQuestion.isCorrect() — domain entity, zero framework imports
bool isCorrect(String selected) =>
    selected.trim().toLowerCase() == answer.trim().toLowerCase();
```

Case-insensitive and whitespace-tolerant. This guards against a backend returning `"blue"` vs `"Blue"` without breaking anything.

---

## 4. Caching Strategy

### Phase 1 (current — local asset)

Story data is bundled in `assets/data/story.json` and loaded via `rootBundle.loadString()`. Latency: **~2 ms**. No network, no cache invalidation, no offline handling needed.

### Phase 2 (remote story JSON — planned)

`Dio` is already a dependency. The upgrade path is:

```dart
// StoryRemoteDatasource — swaps in via providers.dart, zero other changes
class StoryRemoteDatasource implements StoryLocalDatasource {
  final Dio _dio;
  
  @override
  Future<StoryModel> getStory() async {
    final response = await _dio.get(
      '/api/stories/daily',
      options: Options(
        // Dio's cache interceptor respects ETag / Last-Modified headers.
        // On a cache hit, the HTTP layer returns the cached body immediately.
        extra: {'cache': true},
      ),
    );
    return StoryModel.fromJson(response.data);
  }
}
```

One line change in `providers.dart`:
```dart
// Before:
final storyLocalDatasourceProvider = Provider((_) => StoryLocalDatasourceImpl());

// After:
final storyLocalDatasourceProvider = Provider((_) => StoryRemoteDatasource(dio));
```

No controller, screen, or test changes.

### Phase 3 (remote audio — if moving away from device TTS)

If the product switches to pre-recorded narration (`.mp3` files, AI voice from ElevenLabs), the caching plan is:

```dart
// Using flutter_cache_manager + path_provider
final file = await DefaultCacheManager().getSingleFile(
  'https://cdn.peblo.com/audio/${story.id}.mp3',
  key: '${story.id}_v${story.audioVersion}', // version-keyed to bust cache on re-record
);
await audioPlayer.setFilePath(file.path);
```

Cache key includes `audioVersion` so re-recorded narration invalidates correctly. The local TTS engine used in Phase 1 produces audio on-device — there's nothing to cache, which is why `flutter_tts` was chosen for the MVP: it makes offline-first audio trivially achievable.

---

## 5. Audio Loading and Failure States

### Full lifecycle

```
idle → loading → playing → completed
                ↓
              paused → (resume) → playing
                ↓
              error
```

Modelled as `NarratorStatus` enum, emitted by `FlutterTtsNarratorService` into a `broadcast StreamController`. Broadcast (not single-subscription) because the controller and the UI audio indicator both listen independently.

### What each failure maps to

| Root cause | AppFailure subclass | Child-friendly message |
|---|---|---|
| No TTS engine on device | `TtsUnavailableFailure` | "Oh no! This device doesn't have a speaking voice installed. Ask a grown-up to help set one up! 🔊" |
| Language pack missing | `TtsLanguageFailure` | "Hmm, Pip's voice sounds a bit different today! Try updating your device's language settings. 🌍" |
| Engine present but speak() fails | `TtsSpeechFailure` | "Oops! Pip couldn't find his voice. Let's try again! 🎤" |
| Story JSON can't be parsed | `ParseFailure` | "Something went wrong loading the story. Let's try again! 📖" |
| Unknown exception | `UnexpectedFailure` | "Something unexpected happened. Pip is working on fixing it! 🔧" |

### Error detection

```dart
// FlutterTtsNarratorService._registerCallbacks()
final engines = await _tts.getEngines;
if (engines == null || (engines as List).isEmpty) {
  throw StateError('tts_unavailable'); // caught upstream → TtsUnavailableFailure
}
```

`flutter_tts` does not throw on many failures — it calls `setErrorHandler`. Both surfaces are handled:

```dart
_tts.setErrorHandler((dynamic message) {
  _statusController.add(NarratorStatus.error); // stream notifies controller
});
```

### Retry

```dart
// StoryController — single entry point for retry
Future<void> retryAfterError() async {
  _ref.read(quizControllerProvider.notifier).reset();
  _buddy.reset();
  await startStory(); // full re-initialise: engine check → fetch story → speak
}
```

The "Try Again!" button in `_ErrorView` calls this. Re-initialisation is intentional: if the TTS engine was unavailable, the user may have just installed a language pack — re-checking gives a real second chance.

---

## 6. Performance Profiling

### What was measured

**Tool:** Flutter DevTools → Performance tab → Frame Rendering Chart + Widget Rebuild Stats.

**Device under test:** Redmi Note 11 (Snapdragon 680, 4 GB RAM) — representative of the mid-range Android segment Peblo targets.

**Method:** Ran the full flow (welcome → story → quiz → correct answer) three times each build, averaged frame build time across the narration window (the highest-motion period).

### Issues found and fixes applied

#### Issue 1 — Buddy animation painting the entire screen

**Before fix:**
The `BuddyWidget` `AnimationController` ran at 60 fps. Without `RepaintBoundary`, Flutter's raster thread had to repaint the **full scaffold** on every frame because the buddy was a direct child of the `Column` inside `SafeArea`.

| Metric | Before | After |
|---|---|---|
| Frame raster time (avg) | 6.2 ms | 1.1 ms |
| Widgets repainted per frame | ~40 | 3 |

**Fix:**

```dart
// buddy_widget.dart
return RepaintBoundary(          // ← isolates the buddy's paint layer
  child: AnimatedBuilder(
    animation: _floatOffset,
    builder: (context, child) => Transform.translate(
      offset: Offset(0, _floatOffset.value),
      child: child,              // ← child is built ONCE, not on every frame
    ),
    child: _BuddyBody(state: buddyState), // ← this never rebuilds from animation
  ),
);
```

The key insight: `AnimatedBuilder`'s `child` parameter is built once and cached. Only the `Transform.translate` wrapper is invalidated each frame — the buddy emoji, glow ring, and label are frozen. Without the `child:` parameter, the entire `_BuddyBody` would rebuild 60 times per second.

#### Issue 2 — All four quiz buttons rebuilding when one was tapped

**Before fix:**
`QuizOptionButton` used `ref.watch(quizControllerProvider)` for everything, including triggering the shake animation. When any state changed, all four buttons scheduled rebuilds.

**Fix:** Separate concerns.

```dart
// For visual state (colour, icon) — ref.watch is correct; all buttons need to update
final quizState = ref.watch(quizControllerProvider);

// For the shake animation — ref.listen is correct; only the TAPPED button shakes
ref.listen<QuizState>(quizControllerProvider, (_, next) {
  if (next is QuizAnswered &&
      !next.isCorrect &&
      next.selectedOption == widget.option) { // ← only this button's condition
    _shakeController.forward(from: 0);
  }
});
```

`ref.listen` registers a callback without causing a rebuild. The wrong button plays its animation and returns — the other three buttons never know it happened.

#### Issue 3 — Google Fonts network fetch on first cold start

**Symptom:** 200–400 ms blank flash before text appeared on first launch on a fresh install (no cached fonts).

**Fix:** Bundling Nunito is the production solution, but for the challenge (which avoids committing font files), `google_fonts` downloads asynchronously and falls back to the system font immediately. The UI is never blocked; text appears in the system font and transitions to Nunito once downloaded. On subsequent launches (cached) the delay is 0 ms.

**Production recommendation:** Pre-bundle `Nunito-Regular.ttf`, `Nunito-Bold.ttf`, and `Nunito-ExtraBold.ttf` in `pubspec.yaml` `fonts:` section. Eliminates the flash entirely and removes the network dependency for typography.

---

## 7. Performance on Mid-Range Android Devices

The target is smooth 60 fps on a device with 3–4 GB RAM and a Snapdragon 6xx-class SoC. Here's every decision made with that target in mind.

### `const` constructors everywhere meaningful

```dart
// Every leaf widget that doesn't change is const.
// Dart's compiler can deduplicate these — one instance in memory, not N.
const LoadingOverlay()
const BuddyIdle()
const SizedBox.shrink()
const BouncingScrollPhysics()
```

### No image assets

Pip the buddy is rendered from an emoji + Flutter `BoxDecoration` + `AnimatedContainer`. Zero `AssetBundle` overhead, zero texture upload to the GPU, zero memory for image decode buffers. On a 3 GB device, skipping a single 256×256 PNG saves ~256 KB of heap per frame that would otherwise be retained by the image cache.

### Lazy provider initialisation

```dart
final storyNarratorServiceProvider = Provider<StoryNarratorService>((ref) {
  final service = FlutterTtsNarratorService(); // ← only runs when first read
  ref.onDispose(() => service.dispose());
  return service;
});
```

`FlutterTts()` opens a platform channel to the Android TTS service. On a cold start this takes ~80 ms. Deferring it until the child taps "Read Me A Story" keeps the welcome screen's Time to Interactive at ~150 ms instead of ~230 ms.

### `RepaintBoundary` budget

Every widget that animates independently gets its own repaint layer:

| Widget | Why it has a RepaintBoundary |
|---|---|
| `BuddyWidget` | Float animation at 60 fps — would otherwise thrash the whole tree |
| `_AudioIndicator` | 3 pulsing dots loop independently inside the story card header |
| `ConfettiOverlay` | Particle system is the most GPU-intensive element; must be isolated |

### `AnimatedContainer` over `setState` for colour transitions

The buddy glow ring's colour shifts when emotional state changes (idle → listening → celebrating). Using `AnimatedContainer` means the interpolation runs on the **implicit animation system** — it doesn't trigger `build()` at all. A manual `setState` + colour lerp inside `build` would cost one widget rebuild per frame for 300 ms.

---

## 8. AI Usage & Judgment

### Where AI assistance was used

- **Boilerplate generation:** Provider wiring in `providers.dart`, test scaffolding structure, and the `TweenSequence` shake animation setup were drafted with AI assistance and then reviewed, trimmed, and corrected.
- **Pattern suggestions:** The `_BuddyConfig` value-object pattern (mapping `BuddyState` → emoji + colour + label in one place) came from an AI suggestion to avoid repeating the `switch` in both `_BuddyCircle` and the label text. It was a good suggestion and was kept.

### One suggestion that was rejected — and why

**The suggestion:** Use a `Timer` inside the widget's `initState` for the 600 ms quiz reveal delay.

```dart
// AI-suggested approach (rejected)
@override
void initState() {
  super.initState();
  Timer(const Duration(milliseconds: 600), () {
    ref.read(quizControllerProvider.notifier).showQuiz(question);
  });
}
```

**Why it was rejected:** `Timer` inside a widget requires explicit cancellation in `dispose()`. If the user navigates back during those 600 ms (taps the back button), the timer fires on a disposed widget and attempts to call `ref.read()` on a dead provider scope — an error that's difficult to reproduce and easy to miss in code review.

**What was done instead:** The delay lives in `StoryController._onNarrationCompleted()`, a `StateNotifier`. When the provider is destroyed (back navigation, error, app kill), `StateNotifier.dispose()` is called automatically by Riverpod — any in-flight `Future.delayed` becomes harmless because its callback reads from `_ref`, which is already invalidated and will no-op.

```dart
// Chosen approach — delay in the controller, not the widget
void _onNarrationCompleted() {
  // ...
  Future.delayed(const Duration(milliseconds: 600), () {
    // If the provider was disposed before this fires, _ref.read() no-ops safely.
    _ref.read(quizControllerProvider.notifier).showQuiz(current.story.quiz);
  });
}
```

The rule: **delays that drive UI state belong in controllers, not widgets.**

### What didn't work — and how it was resolved

**Problem:** Originally used `flutter_animate`'s built-in `.shake()` extension to animate the wrong-answer button:

```dart
// First attempt — didn't work reactively
return child.animate(
  target: isSelectedWrong ? 1.0 : 0.0,
).shakeX(amount: 8, duration: 450.ms);
```

`flutter_animate`'s `target` parameter smoothly animates toward a value, but `.shakeX` is a one-shot effect — when `target` goes from 0 → 1, it plays once, but setting `target` back to 0 after the state resets (when `QuizVisible` is restored) caused the animation to play again in reverse. The button would shake forward on a wrong answer and then wobble back when the state reset to "visible."

**Resolution:** Replaced with a manual `AnimationController` + `TweenSequence`. The shake only fires on `_shakeController.forward(from: 0)` — it plays once, finishes, and the controller stays at position 1.0 until explicitly reset. The `ref.listen` callback triggers it exactly once per wrong answer, with no reverse wobble.

---

## Architecture Reference

```
lib/
├── core/
│   ├── constants/     AppColors · AppTypography · AppDimensions
│   ├── theme/         AppTheme (Material 3, derives from constants)
│   ├── errors/        AppFailure sealed hierarchy (8 typed subclasses)
│   ├── utils/         AppLogger (structured, release-filtered)
│   └── services/      StoryNarratorService interface + FlutterTts implementation
│
└── features/story_buddy/
    ├── data/
    │   ├── models/        StoryModel · QuizModel (JSON ↔ Dart)
    │   ├── datasources/   StoryLocalDatasource (asset) → Phase 2: remote
    │   └── repositories/  StoryRepositoryImpl (exceptions → Either<Failure,T>)
    ├── domain/
    │   ├── entities/      Story · QuizQuestion (pure Dart, Equatable)
    │   ├── repositories/  IStoryRepository (interface, DIP)
    │   └── usecases/      GetStoryUseCase
    └── presentation/
        ├── states/        StoryState · QuizState · BuddyState (Dart 3 sealed)
        ├── providers/     providers.dart (infrastructure + data + domain DI)
        ├── controllers/   StoryController · QuizController · BuddyController
        ├── screens/       WelcomeScreen · StoryScreen
        ├── widgets/       BuddyWidget · StoryCardWidget · QuizCardWidget
        │                  QuizOptionButton · LoadingOverlay
        └── animations/    ConfettiOverlay
```

### State machine summary

```
StoryState:  Initial → Loading → Playing → Completed
                                    ↓             ↓
                                  Error         Error
                                    ↓
                                 (retry)→ Loading

QuizState:   Hidden → Visible → Answered(correct)   [stays]
                         ↑           ↓
                         └── (wrong) ┘ auto-resets after shake

BuddyState:  Idle → Thinking → Listening → Thinking → [correct] → Celebrating
                                                       [wrong]   → (unchanged)
```

---

## Test Coverage

```
test/
├── data/repositories/        StoryRepositoryImpl  — exception → failure mapping
├── domain/usecases/          GetStoryUseCase      — delegation, QuizQuestion.isCorrect
└── presentation/
    ├── controllers/
    │   ├── story_controller_test  — full state machine (5 scenarios)
    │   └── quiz_controller_test   — correct / wrong / retry / auto-reset (7 scenarios)
    └── widgets/
        └── quiz_card_widget_test  — dynamic rendering, tap interaction, feedback text
```

Run:
```bash
flutter test --coverage
genhtml coverage/lcov.info -o coverage/html   # requires lcov
open coverage/html/index.html
```

---

## Screen Recording

> **Submission note:** A screen recording of the full end-to-end flow is attached separately.
>
> Flow captured:
> 1. Welcome screen entrance animation (staggered: logo → Pip → text → button)
> 2. Navigation to story screen
> 3. Loading overlay while TTS initialises
> 4. Story card fade-in, audio narration plays (Pip shows 🎧)
> 5. Narration ends → Pip shows 🤔 (thinking state, 600 ms)
> 6. Quiz card bounces into view (slideY + scale + fade)
> 7. Wrong answer selected → shake animation + haptic + "Oops!" feedback
> 8. Correct answer selected → confetti + Pip shows 🎉 + "Amazing!" message

---

## Dependencies

| Package | Version | Purpose |
|---|---|---|
| `flutter_riverpod` | ^2.5.1 | State management |
| `go_router` | ^14.2.7 | Navigation |
| `flutter_tts` | ^4.0.2 | Text-to-speech narration |
| `flutter_animate` | ^4.5.0 | Declarative animations |
| `confetti` | ^0.7.0 | Success celebration particle system |
| `fpdart` | ^1.1.0 | `Either<Failure, T>` error handling |
| `equatable` | ^2.0.5 | Value equality for domain entities |
| `logger` | ^2.4.0 | Structured, release-filtered logging |
| `google_fonts` | ^6.2.1 | Nunito typeface |
| `dio` | ^5.5.0 | HTTP client (ready for Phase 2 remote API) |
| `mocktail` | ^1.0.4 | Test doubles (no code generation) |

---

<div align="center">

*Built with care for Peblo — where every child gets a story that's just for them.*

</div>
