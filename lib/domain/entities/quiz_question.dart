import 'package:equatable/equatable.dart';

/// Domain entity representing a single quiz question.
///
/// Designed to be backend-agnostic and dynamically driven:
/// • [options] is a [List] — supports any number of answers (3, 4, 5+)
/// • [answer] is the correct option *string* — matched case-insensitively
///   at evaluation time to tolerate minor backend formatting differences
///
/// Production note: For multi-language support, [answer] should become an
/// index or key into [options] rather than a string match.
final class QuizQuestion extends Equatable {
  const QuizQuestion({
    required this.question,
    required this.options,
    required this.answer,
  }) : assert(options.length >= 2, 'A quiz must have at least 2 options');

  final String question;

  /// Dynamic list — widgets generate buttons from this, never hardcoded.
  final List<String> options;

  /// The correct answer string — must exist in [options].
  final String answer;

  /// Case-insensitive answer check for robustness.
  bool isCorrect(String selected) =>
      selected.trim().toLowerCase() == answer.trim().toLowerCase();

  @override
  List<Object?> get props => [question, options, answer];
}