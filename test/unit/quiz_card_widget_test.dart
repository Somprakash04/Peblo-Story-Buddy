import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:peblo_story_buddy/controller/quiz_controller.dart';
import 'package:peblo_story_buddy/core/theme/app_theme.dart';
import 'package:peblo_story_buddy/domain/entities/quiz_question.dart';
import 'package:peblo_story_buddy/features/presentation/widgets/quiz_card_widget.dart';

// ── Test helpers ──────────────────────────────────────────────────────────────

/// Wraps any widget in the minimal ProviderScope + theme needed for testing.
Widget _wrapWithProviders(Widget child, {List<Override> overrides = const []}) {
  // Disable Google Fonts HTTP in tests
  GoogleFonts.config.allowRuntimeFetching = false;

  return ProviderScope(
    overrides: overrides,
    child: MaterialApp(
      theme: AppTheme.theme,
      home: Scaffold(
        body: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: child,
          ),
        ),
      ),
    ),
  );
}

// ── Fixtures ──────────────────────────────────────────────────────────────────
final _fourOptionQuestion = QuizQuestion(
  question: "What colour was Pip the Robot's lost gear?",
  options: ['Red', 'Green', 'Blue', 'Yellow'],
  answer: 'Blue',
);

final _threeOptionQuestion = QuizQuestion(
  question: 'How many legs does Pip have?',
  options: ['Two', 'Three', 'Four'],
  answer: 'Two',
);

void main() {
  group('QuizCardWidget — dynamic option rendering', () {
    testWidgets('renders all 4 options from JSON with no hardcoding',
            (tester) async {
          await tester.pumpWidget(
            _wrapWithProviders(
              QuizCardWidget(question: _fourOptionQuestion),
            ),
          );
          await tester.pumpAndSettle();

          // ALL options from the JSON list must appear
          expect(find.text('Red'), findsOneWidget);
          expect(find.text('Green'), findsOneWidget);
          expect(find.text('Blue'), findsOneWidget);
          expect(find.text('Yellow'), findsOneWidget);
        });

    testWidgets('renders a 3-option question without modification', (tester) async {
      await tester.pumpWidget(
        _wrapWithProviders(
          QuizCardWidget(question: _threeOptionQuestion),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Two'), findsOneWidget);
      expect(find.text('Three'), findsOneWidget);
      expect(find.text('Four'), findsOneWidget);
      // Ensure no phantom 4th option appears
      expect(find.text('Five'), findsNothing);
    });

    testWidgets('renders the question text', (tester) async {
      await tester.pumpWidget(
        _wrapWithProviders(
           QuizCardWidget(question: _fourOptionQuestion),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text(_fourOptionQuestion.question), findsOneWidget);
    });

    testWidgets('renders Quiz Time! header', (tester) async {
      await tester.pumpWidget(
        _wrapWithProviders(
           QuizCardWidget(question: _fourOptionQuestion),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Quiz Time!'), findsOneWidget);
    });
  });

  group('QuizCardWidget — answer interaction', () {
    testWidgets('tapping an option triggers submitAnswer', (tester) async {
      String? submittedOption;

      // Override the quiz controller to capture the submitted answer
      final container = ProviderContainer(
        overrides: [
          quizControllerProvider.overrideWith(
                (ref) => _SpyQuizController(ref: ref, onSubmit: (o) => submittedOption = o),
          ),
        ],
      );
      addTearDown(container.dispose);

      // Pre-set to QuizVisible
      (container.read(quizControllerProvider.notifier) as _SpyQuizController)
          .show(_fourOptionQuestion);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.theme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: QuizCardWidget(question: _fourOptionQuestion),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Tap "Blue" — the correct answer
      await tester.tap(find.text('Blue'));
      await tester.pumpAndSettle();

      expect(submittedOption, equals('Blue'));
    });
  });

  group('QuizCardWidget — state-driven visuals', () {
    testWidgets('shows success feedback on correct answer', (tester) async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      container.read(quizControllerProvider.notifier).showQuiz(_fourOptionQuestion);
      await container.read(quizControllerProvider.notifier).submitAnswer('Blue');

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp(
            theme: AppTheme.theme,
            home: Scaffold(
              body: SingleChildScrollView(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: QuizCardWidget(question: _fourOptionQuestion),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Success message should appear
      expect(find.textContaining("Amazing"), findsOneWidget);
    });
  });
}

// ── Test double ───────────────────────────────────────────────────────────────
class _SpyQuizController extends QuizController {
  _SpyQuizController({required Ref ref, required this.onSubmit}) : super(ref);

  final void Function(String) onSubmit;

  void show(QuizQuestion q) => showQuiz(q);

  @override
  Future<void> submitAnswer(String option) async {
    onSubmit(option);
    await super.submitAnswer(option);
  }
}