import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_dimensions.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../controller/quiz_controller.dart';
import '../../../domain/entities/quiz_question.dart';
import '../../../states/quiz_state.dart';
import 'quiz_option_button.dart';

/// The quiz card widget — the heart of the JSON-driven quiz engine.
///
/// Architecture decision: This widget is PURELY driven by [QuizQuestion.options].
/// There are ZERO hardcoded buttons. Whether the question has 3, 4, or 5+
/// options, this widget renders them all via [List.map] → [Column].
///
/// To support more options in future: update the JSON, nothing else changes.
/// To support image options, multi-select, or drag-drop: replace
/// [QuizOptionButton] with a new widget — [QuizCardWidget] is agnostic.
class QuizCardWidget extends ConsumerWidget {
  const QuizCardWidget({super.key, required this.question});

  final QuizQuestion question;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final quizState = ref.watch(quizControllerProvider);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.secondary.withOpacity(0.15),
            blurRadius: AppDimensions.shadowBlurCard,
            offset: const Offset(0, AppDimensions.shadowOffsetCard),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Header ────────────────────────────────────────────────────
          _QuizHeader(),

          Padding(
            padding: const EdgeInsets.all(AppDimensions.cardPadding),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ── Question text ──────────────────────────────────────
                Text(
                  question.question,
                  style: AppTypography.headlineLarge,
                ),
                const SizedBox(height: AppDimensions.lg),

                // ── Dynamic option list — ZERO hardcoded buttons ───────
                // This is the quiz engine: option count comes from JSON.
                // Map each string to a button — supports 2, 3, 4, 5+ options.
                ...question.options.map(
                      (option) => Padding(
                    padding: const EdgeInsets.only(bottom: AppDimensions.sm),
                    child: QuizOptionButton(
                      option: option,
                      correctAnswer: question.answer,
                      onTap: () => ref
                          .read(quizControllerProvider.notifier)
                          .submitAnswer(option),
                    ),
                  ),
                ),

                // ── Feedback message ───────────────────────────────────
                const SizedBox(height: AppDimensions.sm),
                _FeedbackMessage(quizState: quizState),
              ],
            ),
          ),
        ],
      ),
    )
    // Quiz card reveal: fade + slide-up + scale from 90%
    // [easeOutBack] overshoots slightly — kids love the bouncy feel
        .animate()
        .fadeIn(
      duration: const Duration(milliseconds: AppDimensions.durationSlow),
      curve: Curves.easeOut,
    )
        .slideY(
      begin: 0.35,
      end: 0,
      duration: const Duration(milliseconds: 550),
      curve: Curves.easeOutBack,
    )
        .scaleXY(
      begin: 0.9,
      end: 1.0,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeOutBack,
    );
  }
}

class _QuizHeader extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.cardPadding,
        vertical: AppDimensions.md,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.secondary, AppColors.gradientTop],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLg - 1.5),
        ),
      ),
      child: Row(
        children: [
          const Text('🧠', style: TextStyle(fontSize: 22)),
          const SizedBox(width: AppDimensions.sm),
          Text(
            'Quiz Time!',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.textOnDark,
            ),
          ),
        ],
      ),
    );
  }
}

/// Shows contextual feedback after an answer attempt.
/// Animates in/out using [AnimatedSwitcher].
class _FeedbackMessage extends StatelessWidget {
  const _FeedbackMessage({required this.quizState});

  final QuizState quizState;

  @override
  Widget build(BuildContext context) {
    final (message, color, icon) = switch (quizState) {
      QuizAnswered(:final isCorrect) when isCorrect => (
      "Amazing! You're so smart! 🎉",
      AppColors.success,
      '🌟',
      ),
      QuizAnswered(:final isCorrect) when !isCorrect => (
      "Oops! Not quite — you've got this! 💪",
      AppColors.error,
      '💫',
      ),
      _ => ('', Colors.transparent, ''),
    };

    return AnimatedSwitcher(
      duration: const Duration(milliseconds: AppDimensions.durationMedium),
      transitionBuilder: (child, anim) => FadeTransition(
        opacity: anim,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.2),
            end: Offset.zero,
          ).animate(anim),
          child: child,
        ),
      ),
      child: message.isEmpty
          ? const SizedBox.shrink(key: ValueKey('empty'))
          : Container(
        key: ValueKey(message),
        padding: const EdgeInsets.symmetric(
          horizontal: AppDimensions.md,
          vertical: AppDimensions.sm + AppDimensions.xs,
        ),
        decoration: BoxDecoration(
          color: color.withOpacity(0.1),
          borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(icon, style: const TextStyle(fontSize: 18)),
            const SizedBox(width: AppDimensions.sm),
            Flexible(
              child: Text(
                message,
                style: AppTypography.bodyMedium.copyWith(
                  color: color,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}