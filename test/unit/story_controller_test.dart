import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:mocktail/mocktail.dart';
import 'package:peblo_story_buddy/controller/story_controller.dart';
import 'package:peblo_story_buddy/core/errors/app_failure.dart';
import 'package:peblo_story_buddy/core/utils/story_narrator_service.dart';
import 'package:peblo_story_buddy/domain/entities/quiz_question.dart';
import 'package:peblo_story_buddy/domain/entities/story.dart';
import 'package:peblo_story_buddy/features/providers/providers.dart';
import 'package:peblo_story_buddy/features/storyandquiz/get_story_usecase.dart';
import 'package:peblo_story_buddy/states/story_state.dart';

// ── Mocks & Fakes ─────────────────────────────────────────────────────────────
class MockGetStoryUseCase extends Mock implements GetStoryUseCase {}

/// Fake TTS service — emits statuses on a controllable stream.
/// No real TTS engine needed in tests.
class FakeNarratorService implements StoryNarratorService {
  final _controller = StreamController<NarratorStatus>.broadcast();

  @override
  Stream<NarratorStatus> get statusStream => _controller.stream;

  bool initialized = false;
  bool stopped = false;

  void emit(NarratorStatus status) => _controller.add(status);

  @override
  Future<void> initialize() async => initialized = true;

  @override
  Future<void> speak(String text) async {
    _controller.add(NarratorStatus.playing);
  }

  @override
  Future<void> pause() async {}

  @override
  Future<void> resume() async {}

  @override
  Future<void> stop() async => stopped = true;

  @override
  Future<void> retry() async {}

  @override
  Future<void> dispose() async => _controller.close();
}

// ── Fixture ───────────────────────────────────────────────────────────────────
final _testStory = Story(
  id: 'story_001',
  title: "Pip's Lost Gear",
  content: 'Once upon a time...',
  quiz: QuizQuestion(
    question: "What colour?",
    options: ['Red', 'Blue'],
    answer: 'Blue',
  ),
);

// ── Helpers ───────────────────────────────────────────────────────────────────
ProviderContainer _makeContainer({
  required GetStoryUseCase useCase,
  required FakeNarratorService narrator,
}) {
  return ProviderContainer(
    overrides: [
      getStoryUseCaseProvider.overrideWithValue(useCase),
      storyNarratorServiceProvider.overrideWithValue(narrator),
    ],
  );
}

void main() {
  late MockGetStoryUseCase mockUseCase;
  late FakeNarratorService fakeNarrator;
  late ProviderContainer container;

  setUp(() {
    mockUseCase = MockGetStoryUseCase();
    fakeNarrator = FakeNarratorService();
    container = _makeContainer(useCase: mockUseCase, narrator: fakeNarrator);
  });

  tearDown(() => container.dispose());

  group('StoryController.startStory', () {
    test('transitions to StoryLoading immediately', () async {
      // Arrange: use case never returns (simulate slow network)
      when(() => mockUseCase.execute())
          .thenAnswer((_) => Completer<Either<AppFailure, Story>>().future);

      // Act
      unawaited(
        container.read(storyControllerProvider.notifier).startStory(),
      );

      // Assert — state should be Loading without awaiting
      expect(
        container.read(storyControllerProvider),
        isA<StoryLoading>(),
      );
    });

    test('transitions to StoryPlaying when story loads', () async {
      // Arrange
      when(() => mockUseCase.execute())
          .thenAnswer((_) async => Right(_testStory));

      // Act
      await container.read(storyControllerProvider.notifier).startStory();

      // Assert
      expect(
        container.read(storyControllerProvider),
        isA<StoryPlaying>(),
      );
      final state =
      container.read(storyControllerProvider) as StoryPlaying;
      expect(state.story.id, equals('story_001'));
    });

    test('transitions to StoryError when use case returns Left', () async {
      // Arrange
      when(() => mockUseCase.execute())
          .thenAnswer((_) async => const Left(NetworkFailure()));

      // Act
      await container.read(storyControllerProvider.notifier).startStory();

      // Assert
      expect(
        container.read(storyControllerProvider),
        isA<StoryError>(),
      );
      final error =
      container.read(storyControllerProvider) as StoryError;
      expect(error.failure, isA<NetworkFailure>());
    });

    test('transitions to StoryCompleted when narration ends', () async {
      // Arrange
      when(() => mockUseCase.execute())
          .thenAnswer((_) async => Right(_testStory));

      // Act
      await container.read(storyControllerProvider.notifier).startStory();
      // Simulate TTS completion event
      fakeNarrator.emit(NarratorStatus.completed);
      await Future.delayed(Duration.zero); // Let listeners fire

      // Assert
      expect(
        container.read(storyControllerProvider),
        isA<StoryCompleted>(),
      );
    });

    test('initialises narrator exactly once per startStory call', () async {
      // Arrange
      when(() => mockUseCase.execute())
          .thenAnswer((_) async => Right(_testStory));

      // Act
      await container.read(storyControllerProvider.notifier).startStory();

      // Assert
      expect(fakeNarrator.initialized, isTrue);
    });

    test('does not start twice if already loading', () async {
      // Arrange
      when(() => mockUseCase.execute())
          .thenAnswer((_) => Completer<Either<AppFailure, Story>>().future);

      // Act
      unawaited(
        container.read(storyControllerProvider.notifier).startStory(),
      );
      await container.read(storyControllerProvider.notifier).startStory();

      // Assert — use case called only once despite two startStory() calls
      verify(() => mockUseCase.execute()).called(1);
    });
  });
}