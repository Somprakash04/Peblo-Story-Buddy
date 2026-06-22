import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_dimensions.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../controller/quiz_controller.dart';
import '../../../states/quiz_state.dart';

/// A single quiz answer option button.
///
/// Responsibilities:
/// • Derive its visual state (idle / selected-correct / selected-wrong /
///   disabled) entirely from [QuizState] — zero local state for colours.
/// • Play the shake animation exactly once when it is the wrong-selected
///   button, using a manual [AnimationController] + [TweenSequence].
/// • Prevent over-rebuilding: uses [ref.watch] because the whole quiz
///   invalidates when state changes, which is expected and cheap.
class QuizOptionButton extends ConsumerStatefulWidget {
  const QuizOptionButton({
    super.key,
    required this.option,
    required this.correctAnswer,
    required this.onTap,
  });

  final String option;
  final String correctAnswer;
  final VoidCallback onTap;

  @override
  ConsumerState<QuizOptionButton> createState() => _QuizOptionButtonState();
}

class _QuizOptionButtonState extends ConsumerState<QuizOptionButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shakeController;
  late final Animation<double> _shakeAnimation;

  // Tap scale — gives physical feedback on press without a press ripple
  double _scale = 1.0;

  @override
  void initState() {
    super.initState();
    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: AppDimensions.durationShake,
      ),
    );

    // 5-step TweenSequence produces a convincing left-right shake
    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -10.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: -10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -10.0, end: 10.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 10.0, end: 0.0), weight: 1),
    ]).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _shakeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Listen for wrong-answer events to trigger shake
    ref.listen<QuizState>(quizControllerProvider, (_, next) {
      if (next is QuizAnswered &&
          !next.isCorrect &&
          next.selectedOption == widget.option) {
        _shakeController.forward(from: 0);
      }
    });

    final quizState = ref.watch(quizControllerProvider);
    final visual = _OptionVisual.resolve(
      option: widget.option,
      correctAnswer: widget.correctAnswer,
      quizState: quizState,
    );

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) => Transform.translate(
        offset: Offset(_shakeAnimation.value, 0),
        child: child,
      ),
      child: GestureDetector(
        onTapDown: visual.isEnabled ? (_) => _setScale(0.96) : null,
        onTapUp: visual.isEnabled ? (_) => _setScale(1.0) : null,
        onTapCancel: visual.isEnabled ? () => _setScale(1.0) : null,
        onTap: visual.isEnabled ? widget.onTap : null,
        child: AnimatedScale(
          scale: _scale,
          duration: const Duration(milliseconds: 100),
          child: _OptionButtonBody(visual: visual, option: widget.option),
        ),
      ),
    );
  }

  void _setScale(double value) => setState(() => _scale = value);
}

/// Presentational body — const-safe, no provider access.
class _OptionButtonBody extends StatelessWidget {
  const _OptionButtonBody({required this.visual, required this.option});

  final _OptionVisual visual;
  final String option;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: AppDimensions.durationMedium),
      curve: Curves.easeOut,
      height: AppDimensions.optionButtonHeight,
      decoration: BoxDecoration(
        color: visual.backgroundColor,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: visual.borderColor, width: 2),
        boxShadow: visual.isEnabled
            ? [
          BoxShadow(
            color: visual.borderColor.withOpacity(0.3),
            blurRadius: 8,
            offset: const Offset(0, 3),
          ),
        ]
            : null,
      ),
      child: Row(
        children: [
          const SizedBox(width: AppDimensions.md),
          // State icon
          AnimatedSwitcher(
            duration: const Duration(milliseconds: AppDimensions.durationFast),
            child: Text(
              visual.icon,
              key: ValueKey(visual.icon),
              style: const TextStyle(fontSize: 20),
            ),
          ),
          const SizedBox(width: AppDimensions.sm),
          // Option text
          Expanded(
            child: Text(
              option,
              style: AppTypography.labelLarge.copyWith(
                color: visual.textColor,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Value object that resolves button visual properties from [QuizState].
final class _OptionVisual {
  const _OptionVisual({
    required this.backgroundColor,
    required this.borderColor,
    required this.textColor,
    required this.icon,
    required this.isEnabled,
  });

  final Color backgroundColor;
  final Color borderColor;
  final Color textColor;
  final String icon;
  final bool isEnabled;

  factory _OptionVisual.resolve({
    required String option,
    required String correctAnswer,
    required QuizState quizState,
  }) {
    if (quizState is! QuizAnswered) {
      // Idle — not yet answered
      return const _OptionVisual(
        backgroundColor: AppColors.optionIdle,
        borderColor: AppColors.optionIdleBorder,
        textColor: AppColors.textHeading,
        icon: '◦',
        isEnabled: true,
      );
    }

    final isThisSelected = quizState.selectedOption == option;
    final isThisCorrect = option == correctAnswer;

    if (isThisCorrect) {
      return const _OptionVisual(
        backgroundColor: AppColors.optionCorrectBg,
        borderColor: AppColors.optionCorrect,
        textColor: AppColors.optionCorrect,
        icon: '✓',
        isEnabled: false,
      );
    }

    if (isThisSelected && !quizState.isCorrect) {
      return const _OptionVisual(
        backgroundColor: AppColors.optionIncorrectBg,
        borderColor: AppColors.optionIncorrect,
        textColor: AppColors.optionIncorrect,
        icon: '✗',
        isEnabled: false,
      );
    }

    // Other options — faded out
    return _OptionVisual(
      backgroundColor: AppColors.optionIdle.withOpacity(0.4),
      borderColor: AppColors.optionIdleBorder.withOpacity(0.4),
      textColor: AppColors.textHeading.withOpacity(0.4),
      icon: '◦',
      isEnabled: false,
    );
  }
}