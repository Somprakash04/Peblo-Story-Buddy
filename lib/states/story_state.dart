import 'package:equatable/equatable.dart';
import '../../../domain/entities/story.dart';
import '../../../../core/errors/app_failure.dart';

/// State machine for the story playback flow.
///
/// Each state is a separate class (not an enum with data) so they can carry
/// typed payloads.  Dart 3 sealed classes enforce exhaustive `switch`
/// statements at every call site — you can't add a new state without fixing
/// every consumer, making silent regression impossible.
///
/// State transitions:
///   ┌──────────────────────────────────────────────────────────┐
///   │  [StoryInitial]                                          │
///   │       │  user taps "Read Me A Story"                     │
///   │       ▼                                                  │
///   │  [StoryLoading]  ──── failure ────► [StoryError]         │
///   │       │  story fetched + TTS ready                       │
///   │       ▼                                                  │
///   │  [StoryPlaying]  ──── TTS error ──► [StoryError]         │
///   │       │  narration completed                             │
///   │       ▼                                                  │
///   │  [StoryCompleted]                                        │
///   └──────────────────────────────────────────────────────────┘
sealed class StoryState extends Equatable {
  const StoryState();
  @override
  List<Object?> get props => [];
}

/// App opened — no data loaded yet.
/// Why: The welcome screen needs to know there's nothing playing.
final class StoryInitial extends StoryState {
  const StoryInitial();
}

/// Story is being fetched and TTS is initializing.
/// Why: Shows a child-friendly loading skeleton while the system warms up.
final class StoryLoading extends StoryState {
  const StoryLoading();
}

/// Story is loaded and narration is actively playing.
/// Why: The UI renders the story card and audio progress indicator.
final class StoryPlaying extends StoryState {
  const StoryPlaying({required this.story});
  final Story story;
  @override
  List<Object?> get props => [story];
}

/// Narration has finished — quiz should animate into view.
/// Why: Triggers the quiz reveal animation and Buddy → celebrating state.
final class StoryCompleted extends StoryState {
  const StoryCompleted({required this.story});
  final Story story;
  @override
  List<Object?> get props => [story];
}

/// Something went wrong.
/// Why: Lets the UI show a child-friendly retry flow without crashing.
final class StoryError extends StoryState {
  const StoryError({required this.failure});
  final AppFailure failure;
  @override
  List<Object?> get props => [failure];
}