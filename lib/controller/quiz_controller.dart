import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import '../core/utils/app_logger.dart';
import '../domain/entities/quiz_question.dart';
import '../states/quiz_state.dart';
import '../states/buddy_state.dart';
import 'buddy_controller.dart';

/// Manages the quiz answer lifecycle.
///
/// Responsibilities:
/// • Reveal the quiz after story completion
/// • Validate the selected answer
/// • Dispatch haptic feedback for wrong answers (accessibility + physicality)
/// • Drive BuddyController state based on outcome
/// • After a wrong answer: auto-reset to [QuizVisible] so the child can
///   retry without any extra tap (great UX for young users)
class QuizController extends StateNotifier<QuizState> {
  QuizController(this._ref) : super(const QuizHidden());

  static const _tag = 'QuizController';
  final Ref _ref;

  void showQuiz(QuizQuestion question) {
    AppLogger.d(_tag, 'Revealing quiz: "${question.question}"');
    state = QuizVisible(question: question);
  }

  Future<void> submitAnswer(String selectedOption) async {
    final current = state;
    if (current is! QuizVisible) {
      AppLogger.w(_tag, 'submitAnswer called in non-visible state: $current');
      return;
    }

    final isCorrect = current.question.isCorrect(selectedOption);
    AppLogger.i(_tag,
        'Answer submitted: "$selectedOption" — ${isCorrect ? 'CORRECT' : 'INCORRECT'}');

    // Transition state immediately so the button highlights
    state = QuizAnswered(
      question: current.question,
      selectedOption: selectedOption,
      isCorrect: isCorrect,
    );

    if (isCorrect) {
      _handleCorrectAnswer();
    } else {
      await _handleWrongAnswer(current.question);
    }
  }

  void _handleCorrectAnswer() {
    AppLogger.i(_tag, 'Correct! Triggering celebration');
    // Buddy transitions to celebrating — confetti overlay listens separately
    _ref.read(buddyControllerProvider.notifier).updateState(const BuddyCelebrating());
    HapticFeedback.lightImpact();
  }

  Future<void> _handleWrongAnswer(QuizQuestion question) async {
    AppLogger.d(_tag, 'Wrong answer — triggering shake + haptic');
    // Haptic for tactile "oops" feedback
    await HapticFeedback.mediumImpact();
    // Give the shake animation time to complete (450 ms)
    await Future.delayed(const Duration(milliseconds: 550));
    // Reset so the child can try again — no re-tap needed
    state = QuizVisible(question: question);
  }

  void reset() {
    state = const QuizHidden();
    AppLogger.d(_tag, 'Quiz reset to hidden');
  }
}

final quizControllerProvider =
StateNotifierProvider<QuizController, QuizState>(
      (ref) => QuizController(ref),
);