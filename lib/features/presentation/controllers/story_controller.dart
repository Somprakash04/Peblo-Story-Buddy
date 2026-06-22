import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../../../core/errors/app_failure.dart';
import '../../../core/utils/app_logger.dart';
import '../../../controller/buddy_controller.dart';
import '../../../controller/quiz_controller.dart';
import '../../../core/utils/story_narrator_service.dart';
import '../../../states/buddy_state.dart';
import '../../../states/story_state.dart';
import '../../providers/providers.dart';
import '../../storyandquiz/get_story_usecase.dart';

/// Orchestrates the full story → narration → quiz flow.
///
/// This is the "conductor" controller — it owns no UI, only coordinates:
///   1. Use case → fetch story data
///   2. TTS service → narrate story
///   3. BuddyController → drive emotional state
///   4. QuizController → reveal quiz on narration end
///
/// The [StoryNarratorService] is injected via constructor so tests can pass
/// a [FakeStoryNarratorService] without any mock framework complexity.
class StoryController extends StateNotifier<StoryState> {
  StoryController({
    required Ref ref,
    required GetStoryUseCase getStory,
    required StoryNarratorService narrator,
  })  : _ref = ref,
        _getStory = getStory,
        _narrator = narrator,
        super(const StoryInitial()) {
    _subscribeToNarrator();
  }

  static const _tag = 'StoryController';

  final Ref _ref;
  final GetStoryUseCase _getStory;
  final StoryNarratorService _narrator;
  StreamSubscription<NarratorStatus>? _narratorSub;

  // ── Narrator subscription ─────────────────────────────────────────────

  void _subscribeToNarrator() {
    _narratorSub = _narrator.statusStream.listen(
      _onNarratorStatus,
      onError: (Object e) {
        AppLogger.e(_tag, 'Narrator stream error', error: e);
        _setError(TtsSpeechFailure(debugMessage: e.toString()));
      },
    );
  }

  void _onNarratorStatus(NarratorStatus status) {
    AppLogger.d(_tag, 'Narrator status: $status');
    switch (status) {
      case NarratorStatus.playing:
        _buddy.updateState(const BuddyListening());
      case NarratorStatus.completed:
        _onNarrationCompleted();
      case NarratorStatus.error:
        _setError(const TtsSpeechFailure());
      case NarratorStatus.idle:
      case NarratorStatus.loading:
      case NarratorStatus.paused:
        break;
    }
  }

  void _onNarrationCompleted() {
    final current = state;
    if (current is! StoryPlaying) return;

    AppLogger.i(_tag, 'Narration completed — revealing quiz');
    state = StoryCompleted(story: current.story);
    _buddy.updateState(const BuddyThinking());

    // Small delay lets the "thinking" animation breathe before quiz appears
    Future.delayed(const Duration(milliseconds: 600), () {
      _ref.read(quizControllerProvider.notifier).showQuiz(current.story.quiz);
    });
  }

  // ── Public API ───────────────────────────────────────────────────────

  Future<void> startStory() async {
    if (state is StoryLoading || state is StoryPlaying) return;

    AppLogger.i(_tag, 'Starting story flow');
    state = const StoryLoading();
    _buddy.updateState(const BuddyThinking());

    // 1. Initialize TTS engine
    try {
      await _narrator.initialize();
    } catch (e) {
      _setError(const TtsUnavailableFailure());
      return;
    }

    // 2. Fetch story data
    final result = await _getStory.execute();
    result.fold(
          (failure) => _setError(failure),
          (story) async {
        AppLogger.i(_tag, 'Story loaded: "${story.title}"');
        state = StoryPlaying(story: story);
        // 3. Begin narration
        try {
          await _narrator.speak(story.content);
        } catch (e) {
          _setError(TtsSpeechFailure(debugMessage: e.toString()));
        }
      },
    );
  }

  Future<void> pauseNarration() => _narrator.pause();
  Future<void> resumeNarration() => _narrator.resume();

  Future<void> retryAfterError() async {
    AppLogger.i(_tag, 'Retrying after error');
    _ref.read(quizControllerProvider.notifier).reset();
    _buddy.reset();
    await startStory();
  }

  // ── App lifecycle ─────────────────────────────────────────────────────

  void onAppPaused() {
    if (state is StoryPlaying) pauseNarration();
  }

  void onAppResumed() {
    if (state is StoryPlaying) resumeNarration();
  }

  // ── Helpers ──────────────────────────────────────────────────────────

  void _setError(AppFailure failure) {
    AppLogger.e(_tag, 'Error: ${failure.debugMessage ?? failure.userMessage}');
    state = StoryError(failure: failure);
    _buddy.updateState(const BuddyIdle());
  }

  BuddyController get _buddy =>
      _ref.read(buddyControllerProvider.notifier);

  @override
  void dispose() {
    AppLogger.d(_tag, 'Disposing story controller');
    _narratorSub?.cancel();
    _narrator.dispose();
    super.dispose();
  }
}

/// Providers wired in a single file — everything the feature needs in one place.
final storyControllerProvider =
StateNotifierProvider<StoryController, StoryState>(
      (ref) => StoryController(
    ref: ref,
    getStory: ref.read(getStoryUseCaseProvider),
    narrator: ref.read(storyNarratorServiceProvider),
  ),
);