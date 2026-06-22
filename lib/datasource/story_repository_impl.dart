import 'package:fpdart/fpdart.dart';
import 'package:peblo_story_buddy/datasource/story_local_datasource.dart';
import '../core/errors/app_failure.dart';
import '../core/utils/app_logger.dart';
import '../domain/entities/story.dart';
import '../features/repositories/i_story_repository.dart';

/// Concrete repository that translates datasource exceptions into typed
/// [AppFailure] values wrapped in [Left].
///
/// The repository layer is the boundary between the messy world of I/O
/// exceptions and the clean world of typed domain failures.  Nothing above
/// this layer ever catches raw exceptions.
final class StoryRepositoryImpl implements IStoryRepository {
  const StoryRepositoryImpl(this._localDatasource);

  static const _tag = 'StoryRepositoryImpl';
  final StoryLocalDatasource _localDatasource;

  @override
  Future<Either<AppFailure, Story>> getStory() async {
    try {
      final model = await _localDatasource.getStory();
      return Right(model.toDomain());
    } on FormatException catch (e, st) {
      AppLogger.e(_tag, 'JSON parse error', error: e, stackTrace: st);
      return Left(ParseFailure(debugMessage: e.message));
    } catch (e, st) {
      AppLogger.e(_tag, 'Unexpected error', error: e, stackTrace: st);
      return Left(UnexpectedFailure(debugMessage: e.toString()));
    }
  }
}