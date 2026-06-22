import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../config/routes/app_routes.dart';
import '../../../controller/buddy_controller.dart';
import '../../../states/buddy_state.dart';
import '../widgets/buddy_widget.dart';

/// The first screen a child sees.
class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    try {
      debugPrint('Building WelcomeScreen...');
      final screenHeight = MediaQuery.sizeOf(context).height;
      
      return Scaffold(
        backgroundColor: Colors.white, // bright background to debug black screen
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              colors: [AppColors.gradientTop, AppColors.gradientBottom],
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              stops: [0.0, 1.0],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxWidth: AppDimensions.contentMaxWidth,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: AppDimensions.screenHorizontalPadding,
                      vertical: AppDimensions.xl,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(height: screenHeight * 0.04),

                        // ── Brand mark ───────────────────────────────────────
                        Text(
                          'peblo',
                          style: AppTypography.displayXL.copyWith(
                            letterSpacing: 3,
                            color: AppColors.accent,
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 600.ms, curve: Curves.easeOut)
                            .slideY(begin: -0.3, end: 0, duration: 600.ms),

                        SizedBox(height: screenHeight * 0.06),

                        // ── Pip the buddy ─────────────────────────────────────
                        BuddyWidget(size: AppDimensions.buddySize * 1.4)
                            .animate()
                            .fadeIn(
                              duration: 700.ms,
                              delay: 150.ms,
                              curve: Curves.easeOut,
                            )
                            .scale(
                              begin: const Offset(0.7, 0.7),
                              end: const Offset(1.0, 1.0),
                              duration: 700.ms,
                              delay: 150.ms,
                              curve: Curves.easeOutBack,
                            ),

                        SizedBox(height: screenHeight * 0.05),

                        // ── Welcome headline ─────────────────────────────────
                        Text(
                          'Hi! I\'m Pip,\nyour Story Buddy! 👋',
                          textAlign: TextAlign.center,
                          style: AppTypography.displayMedium.copyWith(
                            color: AppColors.textOnDark,
                            height: 1.3,
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 600.ms, delay: 300.ms)
                            .slideY(
                              begin: 0.3,
                              end: 0,
                              duration: 600.ms,
                              delay: 300.ms,
                              curve: Curves.easeOut,
                            ),

                        const SizedBox(height: AppDimensions.md),

                        // ── Subtitle ─────────────────────────────────────────
                        Text(
                          'I\'ll read you a story and then\nwe\'ll play a fun quiz together!',
                          textAlign: TextAlign.center,
                          style: AppTypography.bodyLarge.copyWith(
                            color: AppColors.textOnDarkMuted,
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 600.ms, delay: 450.ms)
                            .slideY(
                              begin: 0.3,
                              end: 0,
                              duration: 600.ms,
                              delay: 450.ms,
                              curve: Curves.easeOut,
                            ),

                        SizedBox(height: screenHeight * 0.07),

                        // ── CTA button ───────────────────────────────────────
                        SizedBox(
                          width: double.infinity,
                          child: _ReadStoryButton(
                            onPressed: () {
                              ref
                                  .read(buddyControllerProvider.notifier)
                                  .updateState(const BuddyThinking());
                              context.go(AppRoutes.story);
                            },
                          ),
                        )
                            .animate()
                            .fadeIn(duration: 600.ms, delay: 600.ms)
                            .slideY(
                              begin: 0.4,
                              end: 0,
                              duration: 600.ms,
                              delay: 600.ms,
                              curve: Curves.easeOutBack,
                            ),

                        SizedBox(height: screenHeight * 0.04),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    } catch (e, stack) {
      debugPrint('WelcomeScreen build error: $e');
      debugPrint(stack.toString());
      return Scaffold(
        body: Center(
          child: Text('Error: $e'),
        ),
      );
    }
  }
  }

class _ReadStoryButton extends StatefulWidget {
  const _ReadStoryButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  State<_ReadStoryButton> createState() => _ReadStoryButtonState();
}

class _ReadStoryButtonState extends State<_ReadStoryButton> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    return MouseRegion(
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: AnimatedScale(
        scale: _isHovered ? 1.03 : 1.0,
        duration: const Duration(milliseconds: 150),
        child: ElevatedButton(
          onPressed: widget.onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.textOnDark,
            minimumSize: const Size.fromHeight(AppDimensions.buttonHeight),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppDimensions.radiusCircle),
            ),
            elevation: 0,
            shadowColor: Colors.transparent,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('📚', style: TextStyle(fontSize: 22)),
              const SizedBox(width: AppDimensions.sm),
              Text(
                'Read Me A Story!',
                style: AppTypography.labelXL,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
