import 'dart:convert';

import 'package:dio/dio.dart';
import '../core/config/api_config.dart';
import '../core/utils/app_logger.dart';
import '../models/story_model.dart';

/// Fetches story data from the Gemini AI API.
abstract class StoryRemoteDatasource {
  Future<StoryModel> generateStory(String topic);
}

final class StoryRemoteDatasourceImpl implements StoryRemoteDatasource {
  StoryRemoteDatasourceImpl(this._dio);

  final Dio _dio;
  static const _tag = 'StoryRemoteDatasource';

  @override
  Future<StoryModel> generateStory(String topic) async {
    AppLogger.i(_tag, 'Generating story for topic: $topic');

    try {
      final response = await _dio.post(
        '${ApiConfig.geminiBaseUrl}?key=${ApiConfig.geminiApiKey}',
        data: {
          'contents': [
            {
              'parts': [
                {
                  'text': 'Generate a children story about $topic. '
                      'Return ONLY a JSON object with the following structure: '
                      '{"id": "...", "title": "...", "content": "...", "quiz": {"question": "...", "options": ["...", "..."], "answer": "..."}}'
                }
              ]
            }
          ]
        },
      );

      final text = response.data['candidates'][0]['content']['parts'][0]['text'] as String;
      final jsonMap = jsonDecode(text) as Map<String, dynamic>;
      return StoryModel.fromJson(jsonMap);
    } catch (e, st) {
      AppLogger.e(_tag, 'Failed to generate story', error: e, stackTrace: st);
      rethrow;
    }
  }
}
