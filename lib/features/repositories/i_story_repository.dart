import 'package:fpdart/fpdart.dart';
import '../../core/errors/app_failure.dart';
import '../../domain/entities/story.dart';

/// Contract for story data retrieval.
///
/// Lives in the domain layer — the use cases depend on this interface,
/// not on any concrete implementation. This is the classic Dependency
/// Inversion Principle: high-level policy depends on abstractions.
///
/// Returns [Either<AppFailure, Story>] — callers pattern-match exhaustively,
/// so every error path is handled at compile time rather than discovered at
/// runtime via uncaught exceptions.
abstract interface class IStoryRepository {
  /// Fetches the story for the current session.
  ///
  /// In Phase 1 (this build): reads from a local JSON asset.
  /// In Phase 2: calls a REST endpoint and caches the result.
  Future<Either<AppFailure, Story>> getStory();
}