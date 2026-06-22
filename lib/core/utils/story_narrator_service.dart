/// Contract for story narration.
///
/// The abstraction exists so that:
/// 1. The domain / presentation layers never import `flutter_tts` directly.
/// 2. Tests can inject a [FakeStoryNarratorService] without a real TTS engine.
/// 3. We can swap the implementation (e.g. remote AI speech synthesis) without
///    changing any of the UI or controller code.
abstract interface class StoryNarratorService {
  /// Initialises the TTS engine with child-friendly defaults.
  /// Must be called before [speak].
  /// Throws [TtsUnavailableFailure] wrapped in [Left] at the call site.
  Future<void> initialize();

  /// Begins narration of [text].
  Future<void> speak(String text);

  /// Pauses in-progress narration.
  Future<void> pause();

  /// Resumes paused narration.
  Future<void> resume();

  /// Stops narration and resets position.
  Future<void> stop();

  /// Retry narration of the last requested text.
  Future<void> retry();

  /// Stream of status events emitted by the TTS engine.
  /// Downstream controllers subscribe to drive [StoryState] transitions.
  Stream<NarratorStatus> get statusStream;

  /// Releases all resources. Call on widget / controller disposal.
  Future<void> dispose();
}

/// All states the TTS engine can be in.
enum NarratorStatus {
  /// Initial — not yet initialised.
  idle,

  /// Engine is loading / buffering before speaking.
  loading,

  /// Actively narrating.
  playing,

  /// Paused mid-narration.
  paused,

  /// Finished narrating successfully.
  completed,

  /// Engine reported an error.
  error,
}