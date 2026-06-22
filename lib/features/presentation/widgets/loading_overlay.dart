import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_dimensions.dart';
import '../../../../../core/constants/app_typography.dart';

/// Semi-transparent overlay shown while the story is loading.
///
/// Uses a pulsing Pip robot emoji with animated loading dots.
/// Child-friendly: no spinners, no technical language.
class LoadingOverlay extends StatelessWidget {
  const LoadingOverlay({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: AppColors.gradientBottom.withOpacity(0.88),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Pulsing buddy indicator
            Text(
              '🤖',
              style: const TextStyle(fontSize: 72),
            )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .scale(
              begin: const Offset(0.9, 0.9),
              end: const Offset(1.1, 1.1),
              duration: 800.ms,
              curve: Curves.easeInOut,
            ),

            const SizedBox(height: AppDimensions.lg),

            Text(
              'Getting your story ready...',
              style: AppTypography.headlineMedium.copyWith(
                color: AppColors.textOnDark,
              ),
            )
                .animate()
                .fadeIn(duration: 500.ms),

            const SizedBox(height: AppDimensions.md),

            // Animated dots row
            _AnimatedDots()
                .animate()
                .fadeIn(delay: 300.ms, duration: 400.ms),
          ],
        ),
      ),
    );
  }
}

class _AnimatedDots extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: List.generate(3, (i) {
        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 5),
          width: 10,
          height: 10,
          decoration: const BoxDecoration(
            color: AppColors.accent,
            shape: BoxShape.circle,
          ),
        )
            .animate(onPlay: (c) => c.repeat(reverse: true))
            .scaleXY(
          begin: 0.6,
          end: 1.4,
          duration: 600.ms,
          delay: Duration(milliseconds: i * 160),
          curve: Curves.easeInOut,
        );
      }),
    );
  }
}