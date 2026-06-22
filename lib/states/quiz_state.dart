import 'package:equatable/equatable.dart';
import '../../../domain/entities/quiz_question.dart';

/// State machine for the quiz interaction flow.
///
/// State transitions:
///   [QuizHidden] ──── story completes ────► [QuizVisible]
///      [QuizVisible] ──── correct answer ──► [QuizAnswered(isCorrect: true)]
///      [QuizVisible] ──── wrong answer ───► [QuizAnswered(isCorrect: false)]
///                                                │  after shake animation
///                                                └──► [QuizVisible]  (retry)
sealed class QuizState extends Equatable {
  const QuizState();
  @override
  List<Object?> get props => [];
}

/// Quiz is not yet shown (before story ends).
/// Why: Prevents the quiz from flashing on screen before it should appear.
final class QuizHidden extends QuizState {
  const QuizHidden();
}

/// Quiz is visible and waiting for an answer.
/// Why: Renders the question card and interactive option buttons.
final class QuizVisible extends QuizState {
  const QuizVisible({required this.question});
  final QuizQuestion question;
  @override
  List<Object?> get props => [question];
}

/// The child has selected an answer.
///
/// Carries [selectedOption] so the quiz widget can:
/// • Highlight the selected button (green = correct, red = wrong)
/// • Trigger the shake animation if [isCorrect] is false
/// • Trigger confetti + buddy celebration if [isCorrect] is true
final class QuizAnswered extends QuizState {
  const QuizAnswered({
    required this.question,
    required this.selectedOption,
    required this.isCorrect,
  });

  final QuizQuestion question;
  final String selectedOption;
  final bool isCorrect;

  @override
  List<Object?> get props => [question, selectedOption, isCorrect];
}