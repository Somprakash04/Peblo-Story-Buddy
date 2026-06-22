import 'package:flutter_dotenv/flutter_dotenv.dart';

/// API configuration for Peblo.
///
/// In a production app, these should be loaded from environment variables
/// or a secure vault. For this buddy, we provide a placeholder for the
/// Gemini API key to enable AI story generation.
abstract final class ApiConfig {
  static String get geminiApiKey =>
      dotenv.env['GEMINI_API_KEY'] ?? '';

  static const String geminiBaseUrl =
      'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';
}
