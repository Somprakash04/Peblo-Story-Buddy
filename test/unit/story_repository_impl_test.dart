import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:peblo_story_buddy/core/errors/app_failure.dart';
import 'package:peblo_story_buddy/datasource/story_local_datasource.dart';
import 'package:peblo_story_buddy/datasource/story_repository_impl.dart';
import 'package:peblo_story_buddy/models/quiz_model.dart';
import 'package:peblo_story_buddy/models/story_model.dart';

// ── Mocks ─────────────────────────────────────────────────────────────────────
class MockStoryLocalDatasource extends Mock implements StoryLocalDatasource {}

// ── Fixture ───────────────────────────────────────────────────────────────────
const _testStoryModel = StoryModel(
  id: 'story_test',
  title: 'Test Story',
  content: 'Once upon a test...',
  quiz: QuizModel(
    question: 'What colour was Pip the Robot\'s lost gear?',
    options: ['Red', 'Green', 'Blue', 'Yellow'],
    answer: 'Blue',
  ),
);

void main() {
  late MockStoryLocalDatasource mockDatasource;
  late StoryRepositoryImpl repository;

  setUp(() {
    mockDatasource = MockStoryLocalDatasource();
    repository = StoryRepositoryImpl(mockDatasource as StoryLocalDatasource);
  });

  group('StoryRepositoryImpl.getStory', () {
    test('returns Right<Story> when datasource succeeds', () async {
      // Arrange
      when(() => mockDatasource.getStory())
          .thenAnswer((_) async => _testStoryModel);

      // Act
      final result = await repository.getStory();

      // Assert
      expect(result.isRight(), isTrue);
      result.fold(
            (failure) => fail('Expected Right but got Left: $failure'),
            (story) {
          expect(story.id, equals('story_test'));
          expect(story.title, equals('Test Story'));
          expect(story.quiz.question, contains('Pip'));
          expect(story.quiz.options, hasLength(4));
          expect(story.quiz.answer, equals('Blue'));
        },
      );
    });

    test('returns Left<ParseFailure> when JSON is malformed', () async {
      // Arrange
      when(() => mockDatasource.getStory())
          .thenThrow(const FormatException('Invalid JSON'));

      // Act
      final result = await repository.getStory();

      // Assert
      expect(result.isLeft(), isTrue);
      result.fold(
            (failure) => expect(failure, isA<ParseFailure>()),
            (_) => fail('Expected Left but got Right'),
      );
    });

    test('returns Left<UnexpectedFailure> for unknown exceptions', () async {
      // Arrange
      when(() => mockDatasource.getStory())
          .thenThrow(Exception('Disk full'));

      // Act
      final result = await repository.getStory();

      // Assert
      expect(result.isLeft(), isTrue);
      result.fold(
            (failure) => expect(failure, isA<UnexpectedFailure>()),
            (_) => fail('Expected Left but got Right'),
      );
    });

    test('maps StoryModel to domain Story correctly', () async {
      // Arrange
      when(() => mockDatasource.getStory())
          .thenAnswer((_) async => _testStoryModel);

      // Act
      final result = await repository.getStory();

      // Assert domain mapping
      final story = (result as Right).value;
      // Domain entity should NOT have fromJson or toJson
      expect(story.quiz.isCorrect('Blue'), isTrue);
      expect(story.quiz.isCorrect('red'), isFalse);
      expect(story.quiz.isCorrect('blue'), isTrue); // case-insensitive
    });

    test('calls datasource exactly once per invocation', () async {
      // Arrange
      when(() => mockDatasource.getStory())
          .thenAnswer((_) async => _testStoryModel);

      // Act
      await repository.getStory();
      await repository.getStory();

      // Assert
      verify(() => mockDatasource.getStory()).called(2);
    });
  });
}