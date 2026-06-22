import 'package:equatable/equatable.dart';

/// Root of the Peblo error hierarchy.
///
/// Using sealed classes (Dart 3+) guarantees exhaustive pattern matching
/// at every call site — the compiler enforces that no failure type is
/// silently ignored.  Every subclass carries a [userMessage] suitable for
/// display to a child (friendly, never technical).
sealed class AppFailure extends Equatable {
  const AppFailure({required this.userMessage, this.debugMessage});

  /// Message shown to the child — warm, non-scary, action-oriented.
  final String userMessage;

  /// Optional internal detail for [AppLogger] — never shown in the UI.
  final String? debugMessage;

  @override
  List<Object?> get props => [userMessage, debugMessage];
}

// ── TTS failures ─────────────────────────────────────────────────────────────

/// The device's TTS engine is present but failed to speak.
final class TtsSpeechFailure extends AppFailure {
  const TtsSpeechFailure({
    String? debugMessage,
  }) : super(
    userMessage: "Oops! Pip couldn't find his voice. Let's try again! 🎤",
    debugMessage: debugMessage,
  );
}

/// No TTS engine is installed on the device at all.
final class TtsUnavailableFailure extends AppFailure {
  const TtsUnavailableFailure({String? debugMessage})
      : super(
    userMessage:
    "Oh no! This device doesn't have a speaking voice installed. "
        "Ask a grown-up to help set one up! 🔊",
    debugMessage: debugMessage,
  );
}

/// TTS is installed but the required language pack is missing.
final class TtsLanguageFailure extends AppFailure {
  const TtsLanguageFailure({String? debugMessage})
      : super(
    userMessage:
    "Hmm, Pip's voice sounds a bit different today! "
        "Try updating your device's language settings. 🌍",
    debugMessage: debugMessage,
  );
}

// ── Data / network failures ───────────────────────────────────────────────────

/// Server unreachable or no internet connection.
final class NetworkFailure extends AppFailure {
  const NetworkFailure({String? debugMessage})
      : super(
    userMessage:
    "Pip can't find the story right now. "
        "Check your internet and try again! 🌐",
    debugMessage: debugMessage,
  );
}

/// API returned an error status code.
final class ServerFailure extends AppFailure {
  const ServerFailure({required int statusCode, String? debugMessage})
      : super(
    userMessage:
    "The story library is taking a nap! Come back in a moment. 💤",
    debugMessage: debugMessage,
  );
}

/// Local JSON asset could not be parsed.
final class ParseFailure extends AppFailure {
  const ParseFailure({String? debugMessage})
      : super(
    userMessage:
    "Something went wrong loading the story. Let's try again! 📖",
    debugMessage: debugMessage,
  );
}

// ── Catch-all ────────────────────────────────────────────────────────────────

/// Unknown / unexpected error — maps to a safe generic message.
final class UnexpectedFailure extends AppFailure {
  const UnexpectedFailure({String? debugMessage})
      : super(
    userMessage:
    "Something unexpected happened. Pip is working on fixing it! 🔧",
    debugMessage: debugMessage,
  );
}