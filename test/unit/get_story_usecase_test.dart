import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:peblo_story_buddy/core/errors/app_failure.dart';
import 'package:peblo_story_buddy/domain/entities/quiz_question.dart';
import 'package:peblo_story_buddy/domain/entities/story.dart';
import 'package:peblo_story_buddy/features/repositories/i_story_repository.dart';
import 'package:peblo_story_buddy/features/storyandquiz/get_story_usecase.dart';

// ── Mocks ─────────────────────────────────────────────────────────────────────
class MockStoryRepository extends Mock implements IStoryRepository {}

// ── Fixtures ──────────────────────────────────────────────────────────────────
final _testStory = Story(
  id: 'story_001',
  title: "Pip's Lost Gear",
  content: 'Once upon a time...',
  quiz: QuizQuestion(
    question: "What colour was Pip's lost gear?",
    options: ['Red', 'Green', 'Blue', 'Yellow'],
    answer: 'Blue',
  ),
);

void main() {
  late MockStoryRepository mockRepository;
  late GetStoryUseCase useCase;

  setUp(() {
    mockRepository = MockStoryRepository();
    useCase = GetStoryUseCase(mockRepository as IStoryRepository);
  });

  group('GetStoryUseCase.execute', () {
    test('delegates to repository and returns its result unchanged', () async {
      // Arrange
      when(() => mockRepository.getStory())
          .thenAnswer((_) async => Right(_testStory));

      // Act
      final result = await useCase.execute();

      // Assert — use case adds no logic, passes result through
      expect(result.isRight(), isTrue);
      result.fold(
            (_) => fail('Expected Right'),
            (story) => expect(story, equals(_testStory)),
      );
      verify(() => mockRepository.getStory()).called(1);
    });

    test('propagates repository failure unchanged', () async {
      // Arrange
      const failure = NetworkFailure(debugMessage: 'No internet');
      when(() => mockRepository.getStory())
          .thenAnswer((_) async => const Left(failure));

      // Act
      final result = await useCase.execute();

      // Assert
      expect(result.isLeft(), isTrue);
      result.fold(
            (f) => expect(f, isA<NetworkFailure>()),
            (_) => fail('Expected Left'),
      );
    });

    test('never calls repository more than once per execute()', () async {
      // Arrange
      when(() => mockRepository.getStory())
          .thenAnswer((_) async => Right(_testStory));

      // Act
      await useCase.execute();

      // Assert
      verify(() => mockRepository.getStory()).called(1);
      verifyNoMoreInteractions(mockRepository);
    });
  });

  group('QuizQuestion.isCorrect', () {
     var question = QuizQuestion(
      question: 'Test?',
      options: ['A', 'B', 'C'],
      answer: 'B',
    );

    test('returns true for exact match', () {
      expect(question.isCorrect('B'), isTrue);
    });

    test('is case-insensitive', () {
      expect(question.isCorrect('b'), isTrue);
      expect(question.isCorrect('B'), isTrue);
    });

    test('returns false for wrong answer', () {
      expect(question.isCorrect('A'), isFalse);
      expect(question.isCorrect('C'), isFalse);
    });

    test('trims whitespace before comparing', () {
      expect(question.isCorrect('  B  '), isTrue);
    });
  });
}