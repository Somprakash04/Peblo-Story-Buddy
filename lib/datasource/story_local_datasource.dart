import 'dart:convert';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import '../core/utils/app_logger.dart';
import '../models/story_model.dart';

/// Loads story data from the bundled JSON asset.
///
/// Phase 1 implementation: local asset for offline-first, zero-latency demo.
/// Phase 2: [StoryRemoteDatasource] reads from a REST/GraphQL endpoint and
///           this class becomes a cache layer.
///
/// Abstract class (not interface) so a [StoryLocalDatasourceMock] can
/// `extends` and override only [getStory] in tests.
abstract class StoryLocalDatasource {
  Future<StoryModel> getStory();
}

final class StoryLocalDatasourceImpl implements StoryLocalDatasource {
  static const _tag = 'StoryLocalDatasource';
  static const _assetPath = 'assets/data/story.json';

  @override
  Future<StoryModel> getStory() async {
    AppLogger.d(_tag, 'Loading story from asset: $_assetPath');
    try {
      final jsonString = await rootBundle.loadString(_assetPath);
      final jsonMap = jsonDecode(jsonString) as Map<String, dynamic>;
      final model = StoryModel.fromJson(jsonMap);
      AppLogger.i(_tag, 'Story loaded: "${model.title}"');
      return model;
    } on FlutterError catch (e, st) {
      AppLogger.e(_tag, 'Asset not found: $_assetPath', error: e, stackTrace: st);
      rethrow;
    } catch (e, st) {
      AppLogger.e(_tag, 'Failed to parse story JSON', error: e, stackTrace: st);
      rethrow;
    }
  }
}