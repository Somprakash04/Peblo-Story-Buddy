import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/constants/app_dimensions.dart';
import '../../../../../core/constants/app_typography.dart';
import '../../../domain/entities/story.dart';

/// Renders the story content with a visual audio indicator.
///
/// The audio indicator (pulsing dots) communicates to the child that narration
/// is actively happening — important for children who may not immediately
/// associate the audio with this card.
class StoryCardWidget extends StatelessWidget {
  const StoryCardWidget({
    super.key,
    required this.story,
    required this.isPlaying,
  });

  final Story story;

  /// When true, shows the animated audio indicator.
  /// False when narration is complete (story stays visible below the quiz).
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.surfaceCard,
        borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
        border: Border.all(color: AppColors.cardBorder, width: 1.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withOpacity(0.12),
            blurRadius: AppDimensions.shadowBlurCard,
            offset: const Offset(0, AppDimensions.shadowOffsetCard),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          // ── Story header ───────────────────────────────────────────────
          _StoryHeader(title: story.title, isPlaying: isPlaying),

          // ── Body text ──────────────────────────────────────────────────
          Padding(
            padding: const EdgeInsets.all(AppDimensions.cardPadding),
            child: Text(
              story.content,
              style: AppTypography.bodyLarge,
            ),
          ),
        ],
      ),
    )
        .animate()
        .fadeIn(
      duration: const Duration(milliseconds: AppDimensions.durationSlow),
      curve: Curves.easeOut,
    )
        .slideY(
      begin: 0.2,
      end: 0,
      duration: const Duration(milliseconds: AppDimensions.durationSlow),
      curve: Curves.easeOut,
    );
  }
}

class _StoryHeader extends StatelessWidget {
  const _StoryHeader({required this.title, required this.isPlaying});

  final String title;
  final bool isPlaying;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.cardPadding,
        vertical: AppDimensions.md,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryLight],
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
        ),
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(AppDimensions.radiusLg - 1.5),
        ),
      ),
      child: Row(
        children: [
          const Text('📖', style: TextStyle(fontSize: 22)),
          const SizedBox(width: AppDimensions.sm),
          Expanded(
            child: Text(
              title,
              style: AppTypography.headlineMedium.copyWith(
                color: AppColors.textOnDark,
              ),
            ),
          ),
          if (isPlaying) ...[
            const SizedBox(width: AppDimensions.sm),
            const _AudioIndicator(),
          ],
        ],
      ),
    );
  }
}

/// Pulsing dots that signal active audio narration.
/// Three dots animate sequentially — universally understood as "audio playing."
class _AudioIndicator extends StatelessWidget {
  const _AudioIndicator();

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(3, (i) {
          return Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            width: 5,
            height: 5,
            decoration: const BoxDecoration(
              color: AppColors.textOnDark,
              shape: BoxShape.circle,
            ),
          )
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(
            begin: 0.5,
            end: 1.4,
            duration: 500.ms,
            delay: Duration(milliseconds: i * 140),
            curve: Curves.easeInOut,
          );
        }),
      ),
    );
  }
}