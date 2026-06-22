import 'package:equatable/equatable.dart';

/// Emotional state machine for Pip the buddy character.
///
/// Buddy state drives:
/// • Which emoji/expression is shown inside the buddy circle
/// • The colour of the animated glow ring
/// • The label text beneath Pip
///
/// Transitions are *driven by story + quiz controllers* — Buddy state is
/// purely reactive and has no logic of its own.  This is intentional:
/// keeping Buddy state separate means its visual can evolve independently
/// of the story or quiz flow (e.g. add a "confused" state for wrong answers
/// without changing either controller).
sealed class BuddyState extends Equatable {
  const BuddyState();
  @override
  List<Object?> get props => [];
}

/// Default: floating gently, waiting for the child to act.
final class BuddyIdle extends BuddyState {
  const BuddyIdle();
}

/// Story narration is playing — Buddy "listens along."
final class BuddyListening extends BuddyState {
  const BuddyListening();
}

/// Story just ended — Buddy is "thinking" before the quiz reveals.
final class BuddyThinking extends BuddyState {
  const BuddyThinking();
}

/// Correct answer selected — Buddy celebrates with the child.
final class BuddyCelebrating extends BuddyState {
  const BuddyCelebrating();
}