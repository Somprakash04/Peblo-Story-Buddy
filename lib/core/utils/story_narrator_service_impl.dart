import 'dart:async';
import 'package:flutter_tts/flutter_tts.dart';
import 'story_narrator_service.dart';

/// Concrete implementation of [StoryNarratorService] using the `flutter_tts` package.
class FlutterTtsNarratorService implements StoryNarratorService {
  FlutterTtsNarratorService() {
    _initTts();
  }

  final FlutterTts _tts = FlutterTts();
  final _statusController = StreamController<NarratorStatus>.broadcast();
  String? _lastText;

  void _initTts() {
    _tts.setStartHandler(() {
      _statusController.add(NarratorStatus.playing);
    });

    _tts.setCompletionHandler(() {
      _statusController.add(NarratorStatus.completed);
    });

    _tts.setCancelHandler(() {
      _statusController.add(NarratorStatus.idle);
    });

    _tts.setPauseHandler(() {
      _statusController.add(NarratorStatus.paused);
    });

    _tts.setContinueHandler(() {
      _statusController.add(NarratorStatus.playing);
    });

    _tts.setErrorHandler((msg) {
      _statusController.add(NarratorStatus.error);
    });
  }

  @override
  Future<void> initialize() async {
    await _tts.setLanguage("en-US");
    await _tts.setSpeechRate(0.4); // Slow for kids
    await _tts.setVolume(1.0);
    await _tts.setPitch(1.2); // Slightly higher pitch for "Buddy"
    _statusController.add(NarratorStatus.idle);
  }

  @override
  Future<void> speak(String text) async {
    _lastText = text;
    _statusController.add(NarratorStatus.loading);
    await _tts.speak(text);
  }

  @override
  Future<void> pause() async {
    await _tts.pause();
  }

  @override
  Future<void> resume() async {
    await _tts.speak(_lastText ?? "");
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
    _statusController.add(NarratorStatus.idle);
  }

  @override
  Future<void> retry() async {
    if (_lastText != null) {
      await speak(_lastText!);
    }
  }

  @override
  Stream<NarratorStatus> get statusStream => _statusController.stream;

  @override
  Future<void> dispose() async {
    await _tts.stop();
    await _statusController.close();
  }
}
