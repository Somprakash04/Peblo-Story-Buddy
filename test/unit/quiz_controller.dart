import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:peblo_story_buddy/controller/buddy_controller.dart';
import 'package:peblo_story_buddy/controller/quiz_controller.dart';
import 'package:peblo_story_buddy/domain/entities/quiz_question.dart';
import 'package:peblo_story_buddy/states/buddy_state.dart';
import 'package:peblo_story_buddy/states/quiz_state.dart';

// ── Fixture ───────────────────────────────────────────────────────────────────
final _testQuestion = QuizQuestion(
  question: "What colour was Pip's lost gear?",
  options: ['Red', 'Green', 'Blue', 'Yellow'],
  answer: 'Blue',
);

ProviderContainer _makeContainer() => ProviderContainer();

void main() {
  late ProviderContainer container;

  setUp(() => container = _makeContainer());
  tearDown(() => container.dispose());

  group('QuizController — initial state', () {
    test('starts as QuizHidden', () {
      expect(
        container.read(quizControllerProvider),
        isA<QuizHidden>(),
      );
    });
  });

  group('QuizController.showQuiz', () {
    test('transitions from QuizHidden to QuizVisible', () {
      container.read(quizControllerProvider.notifier).showQuiz(_testQuestion);

      expect(
        container.read(quizControllerProvider),
        isA<QuizVisible>(),
      );
      final state = container.read(quizControllerProvider) as QuizVisible;
      expect(state.question, equals(_testQuestion));
    });
  });

  group('QuizController.submitAnswer — correct', () {
    setUp(() {
      container.read(quizControllerProvider.notifier).showQuiz(_testQuestion);
    });

    test('transitions to QuizAnswered(isCorrect: true) on correct answer',
            () async {
          await container
              .read(quizControllerProvider.notifier)
              .submitAnswer('Blue');

          final state = container.read(quizControllerProvider);
          expect(state, isA<QuizAnswered>());
          expect((state as QuizAnswered).isCorrect, isTrue);
          expect(state.selectedOption, equals('Blue'));
        });

    test('drives BuddyController to BuddyCelebrating on correct answer',
            () async {
          await container
              .read(quizControllerProvider.notifier)
              .submitAnswer('Blue');

          expect(
            container.read(buddyControllerProvider),
            isA<BuddyCelebrating>(),
          );
        });

    test('correct answer stays in QuizAnswered (no auto-reset)', () async {
      await container
          .read(quizControllerProvider.notifier)
          .submitAnswer('Blue');

      await Future.delayed(const Duration(milliseconds: 800));

      expect(
        container.read(quizControllerProvider),
        isA<QuizAnswered>(),
      );
    });
  });

  group('QuizController.submitAnswer — incorrect', () {
    setUp(() {
      container.read(quizControllerProvider.notifier).showQuiz(_testQuestion);
    });

    test('transitions to QuizAnswered(isCorrect: false) on wrong answer',
            () async {
          // Act — don't await to catch intermediate state
          final future = container
              .read(quizControllerProvider.notifier)
              .submitAnswer('Red');

          // Intermediate state
          final stateAfterSubmit = container.read(quizControllerProvider);
          expect(stateAfterSubmit, isA<QuizAnswered>());
          expect((stateAfterSubmit as QuizAnswered).isCorrect, isFalse);
          expect(stateAfterSubmit.selectedOption, equals('Red'));

          await future;
        });

    test('auto-resets to QuizVisible after shake delay', () async {
      await container
          .read(quizControllerProvider.notifier)
          .submitAnswer('Red');

      // After the shake + reset delay (550ms in controller)
      expect(
        container.read(quizControllerProvider),
        isA<QuizVisible>(),
      );
    });

    test('does not change BuddyController on wrong answer', () async {
      // Buddy starts as idle; wrong answer should not change it
      final buddyBefore = container.read(buddyControllerProvider);

      await container
          .read(quizControllerProvider.notifier)
          .submitAnswer('Red');

      expect(
        container.read(buddyControllerProvider),
        equals(buddyBefore),
      );
    });

    test('child can retry after wrong answer reset', () async {
      // First wrong attempt
      await container
          .read(quizControllerProvider.notifier)
          .submitAnswer('Red');

      // Should be back to QuizVisible
      expect(container.read(quizControllerProvider), isA<QuizVisible>());

      // Second attempt — correct this time
      await container
          .read(quizControllerProvider.notifier)
          .submitAnswer('Blue');

      expect(container.read(quizControllerProvider), isA<QuizAnswered>());
      expect(
        (container.read(quizControllerProvider) as QuizAnswered).isCorrect,
        isTrue,
      );
    });
  });

  group('QuizController.reset', () {
    test('returns to QuizHidden', () {
      container.read(quizControllerProvider.notifier).showQuiz(_testQuestion);
      container.read(quizControllerProvider.notifier).reset();

      expect(
        container.read(quizControllerProvider),
        isA<QuizHidden>(),
      );
    });
  });
}