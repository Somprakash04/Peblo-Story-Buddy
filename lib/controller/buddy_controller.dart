import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../states/buddy_state.dart';

/// Controls Pip's emotional state.
///
/// Deliberately kept *very* thin — all it does is expose a method for other
/// controllers to push a new state.  No async, no I/O, no business logic.
/// This prevents Buddy state from becoming a "God state" that other features
/// depend on for data they shouldn't need.
class BuddyController extends StateNotifier<BuddyState> {
  BuddyController() : super(const BuddyIdle());

  void updateState(BuddyState newState) {
    if (state == newState) return; // Avoid redundant rebuilds
    state = newState;
  }

  void reset() => state = const BuddyIdle();
}

/// Provider — scoped to the widget tree below the story screen.
/// Declared here so all features import from one place.
final buddyControllerProvider =
StateNotifierProvider<BuddyController, BuddyState>(
      (ref) => BuddyController(),
);