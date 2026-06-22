import 'package:fpdart/fpdart.dart';
import '../../../../core/errors/app_failure.dart';
import '../../domain/entities/story.dart';
import '../repositories/i_story_repository.dart';

/// Encapsulates the single business rule: "fetch the story."
///
/// Use cases are the heart of Clean Architecture — they:
/// 1. Express what the app *does* in plain English via class + method names
/// 2. Are independently unit-testable with a mocked repository
/// 3. Keep controllers thin by delegating all I/O orchestration here
///
/// This use case has no parameters today; if personalisation is added later
/// (e.g. fetch story for user age group), a [GetStoryParams] class is added
/// without touching any controller or screen.
class GetStoryUseCase {
  const GetStoryUseCase(this._repository);

  final IStoryRepository _repository;

  Future<Either<AppFailure, Story>> execute() => _repository.getStory();
}