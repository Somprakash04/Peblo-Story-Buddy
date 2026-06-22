import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../controller/quiz_controller.dart';
import '../../../states/quiz_state.dart';
import '../../../states/story_state.dart';
import '../controllers/story_controller.dart';
import '../widgets/buddy_widget.dart';
import '../widgets/confetti_overlay.dart';
import '../widgets/loading_overlay.dart';
import '../widgets/quiz_card_widget.dart';
import '../widgets/story_card_widget.dart';

/// Main story experience screen.
///
/// Architecture notes:
/// • [WidgetsBindingObserver] catches app lifecycle changes and pauses/resumes
///   TTS narration, preventing the story from playing in the background.
/// • Uses [ref.watch] with typed pattern matching on sealed states — every
///   branch is exhaustive and the compiler enforces it.
/// • [Stack] layers: background → scrollable content → confetti → loading.
///   This z-order means confetti always renders above cards but loading
///   always renders above everything (including confetti).
/// • All card widgets use lazy [AnimatedSwitcher] transitions — when the
///   quiz card appears it slides in from below without disturbing the story.
class StoryScreen extends ConsumerStatefulWidget {
  const StoryScreen({super.key});

  @override
  ConsumerState<StoryScreen> createState() => _StoryScreenState();
}

class _StoryScreenState extends ConsumerState<StoryScreen>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);

    // Schedule startStory after the first frame — the widget tree must be
    // fully built before reading providers that depend on context.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        ref.read(storyControllerProvider.notifier).startStory();
      }
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState lifecycle) {
    super.didChangeAppLifecycleState(lifecycle);
    final controller = ref.read(storyControllerProvider.notifier);
    switch (lifecycle) {
      case AppLifecycleState.paused:
      case AppLifecycleState.detached:
        controller.onAppPaused();
      case AppLifecycleState.resumed:
        controller.onAppResumed();
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final storyState = ref.watch(storyControllerProvider);
    final quizState = ref.watch(quizControllerProvider);
    final isLoading = storyState is StoryLoading;

    return Scaffold(
      body: Stack(
        children: [
          // ── Layer 0: Background ──────────────────────────────────────
          const _BackgroundGradient(),

          // ── Layer 1: Main content ────────────────────────────────────
          SafeArea(
            child: Column(
              children: [
                _TopBar(
                  onBack: () {
                    ref.read(storyControllerProvider.notifier).onAppPaused();
                    context.go('/');
                  },
                ),

                // Buddy — sits above the content scroll, always visible
                Padding(
                  padding: const EdgeInsets.symmetric(
                    vertical: AppDimensions.md,
                  ),
                  child: const BuddyWidget(),
                )
                    .animate()
                    .fadeIn(duration: 600.ms)
                    .slideY(begin: -0.2, end: 0, duration: 600.ms),

                // Scrollable story + quiz content
                Expanded(
                  child: _ContentArea(
                    storyState: storyState,
                    quizState: quizState,
                  ),
                ),
              ],
            ),
          ),

          // ── Layer 2: Confetti (above cards, below loading) ───────────
          const ConfettiOverlay(),

          // ── Layer 3: Loading overlay (top-most) ──────────────────────
          AnimatedSwitcher(
            duration: const Duration(milliseconds: AppDimensions.durationMedium),
            child: isLoading
                ? const LoadingOverlay(key: ValueKey('loading'))
                : const SizedBox.shrink(key: ValueKey('not-loading')),
          ),
        ],
      ),
    );
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// PRIVATE SUB-WIDGETS
// ─────────────────────────────────────────────────────────────────────────────

class _BackgroundGradient extends StatelessWidget {
  const _BackgroundGradient();

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFEDE9FE), // soft lavender top
            AppColors.background, // warm lavender bottom
          ],
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
        ),
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({required this.onBack});

  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.md,
        vertical: AppDimensions.xs,
      ),
      child: Row(
        children: [
          // Back button — large touch target for small fingers
          Semantics(
            label: 'Go back to welcome screen',
            button: true,
            child: GestureDetector(
              onTap: onBack,
              child: Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: AppColors.secondary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(AppDimensions.radiusMd),
                ),
                child: const Icon(
                  Icons.arrow_back_rounded,
                  color: AppColors.secondary,
                ),
              ),
            ),
          ),
          const Spacer(),
          Text(
            'Story Time',
            style: AppTypography.headlineMedium.copyWith(
              color: AppColors.secondary,
            ),
          ),
          const Spacer(),
          const SizedBox(width: 44), // Mirror the back button for centering
        ],
      ),
    );
  }
}

/// Renders story + quiz cards based on current state.
/// Uses [SingleChildScrollView] so long stories scroll naturally.
class _ContentArea extends StatelessWidget {
  const _ContentArea({
    required this.storyState,
    required this.quizState,
  });

  final StoryState storyState;
  final QuizState quizState;

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      physics: const BouncingScrollPhysics(),
      padding: const EdgeInsets.symmetric(
        horizontal: AppDimensions.screenHorizontalPadding,
        vertical: AppDimensions.sm,
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(
          maxWidth: AppDimensions.contentMaxWidth,
        ),
        child: Center(
          child: Column(
            children: [
              // ── Story card ───────────────────────────────────────────
              switch (storyState) {
                StoryInitial() || StoryLoading() => const SizedBox.shrink(),
                StoryPlaying(:final story) => StoryCardWidget(
                  story: story,
                  isPlaying: true,
                ),
                StoryCompleted(:final story) => StoryCardWidget(
                  story: story,
                  isPlaying: false,
                ),
                StoryError(:final failure) => _ErrorView(failure: failure),
              },

              // ── Quiz card (slides in below story) ────────────────────
              AnimatedSwitcher(
                duration:
                const Duration(milliseconds: AppDimensions.durationFast),
                child: switch (quizState) {
                  QuizHidden() => const SizedBox.shrink(key: ValueKey('q-hidden')),
                  QuizVisible() ||
                  QuizAnswered() =>
                      Padding(
                        key: const ValueKey('q-visible'),
                        padding: const EdgeInsets.only(top: AppDimensions.lg),
                        child: QuizCardWidget(
                          question: switch (quizState) {
                            QuizVisible(:final question) => question,
                            QuizAnswered(:final question) => question,
                            _ => throw StateError('Unexpected quiz state'),
                          },
                        ),
                      ),
                },
              ),

              const SizedBox(height: AppDimensions.xxl),
            ],
          ),
        ),
      ),
    );
  }
}

/// Error state shown when TTS or data loading fails.
class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.failure});

  final dynamic failure;

  @override
  Widget build(BuildContext context) {
    return Consumer(
      builder: (context, ref, _) {
        final storyState = ref.watch(storyControllerProvider);
        final errorMessage = storyState is StoryError
            ? storyState.failure.userMessage
            : 'Something went wrong!';

        return Container(
          padding: const EdgeInsets.all(AppDimensions.xl),
          decoration: BoxDecoration(
            color: AppColors.surfaceCard,
            borderRadius: BorderRadius.circular(AppDimensions.radiusLg),
            border: Border.all(color: AppColors.error.withOpacity(0.3)),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text('😟', style: TextStyle(fontSize: 56)),
              const SizedBox(height: AppDimensions.md),
              Text(
                errorMessage,
                textAlign: TextAlign.center,
                style: AppTypography.headlineMedium.copyWith(
                  color: AppColors.textHeading,
                ),
              ),
              const SizedBox(height: AppDimensions.lg),
              ElevatedButton.icon(
                onPressed: () =>
                    ref.read(storyControllerProvider.notifier).retryAfterError(),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(
                  'Try Again!',
                  style: AppTypography.labelLarge.copyWith(
                    color: AppColors.textOnDark,
                  ),
                ),
              ),
            ],
          ),
        )
            .animate()
            .fadeIn(duration: 500.ms)
            .shake(hz: 1.5, duration: 500.ms, delay: 200.ms);
      },
    );
  }
}