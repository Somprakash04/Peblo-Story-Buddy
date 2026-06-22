import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/utils/story_narrator_service.dart';
import '../../core/utils/story_narrator_service_impl.dart';
import '../../datasource/story_local_datasource.dart';
import '../../datasource/story_repository_impl.dart';
import '../repositories/i_story_repository.dart';
import '../storyandquiz/get_story_usecase.dart';

// ─────────────────────────────────────────────────────────────────────────────
// INFRASTRUCTURE PROVIDERS
// ─────────────────────────────────────────────────────────────────────────────

/// TTS engine — one instance per app lifetime.
/// [ref.onDispose] guarantees the engine is stopped and stream closed when
/// the provider is destroyed (e.g. app is killed or provider scope ends).
final storyNarratorServiceProvider = Provider<StoryNarratorService>((ref) {
  final service = FlutterTtsNarratorService();
  ref.onDispose(() => service.dispose());
  return service;
});

// ─────────────────────────────────────────────────────────────────────────────
// DATA LAYER PROVIDERS
// ─────────────────────────────────────────────────────────────────────────────

final storyLocalDatasourceProvider = Provider<StoryLocalDatasource>(
      (_) => StoryLocalDatasourceImpl(),
);

/// Concrete repository that wires the datasource in.
/// The domain layer uses [IStoryRepository] — swapping to a remote datasource
/// here requires zero changes outside this file.
final storyRepositoryProvider = Provider<IStoryRepository>(
      (ref) => StoryRepositoryImpl(ref.read(storyLocalDatasourceProvider)),
);

// ─────────────────────────────────────────────────────────────────────────────
// DOMAIN LAYER PROVIDERS
// ─────────────────────────────────────────────────────────────────────────────

final getStoryUseCaseProvider = Provider<GetStoryUseCase>(
      (ref) => GetStoryUseCase(ref.read(storyRepositoryProvider)),
);