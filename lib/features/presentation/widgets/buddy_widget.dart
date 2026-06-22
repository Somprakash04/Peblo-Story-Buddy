import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_dimensions.dart';
import '../../../core/constants/app_typography.dart';
import '../../../controller/buddy_controller.dart';
import '../../../states/buddy_state.dart';

/// Renders Pip — the Peblo story buddy — with a continuous floating animation
/// and real-time emotional state expression.
///
/// Performance notes:
/// • [RepaintBoundary] isolates the animation from the rest of the tree,
///   preventing unnecessary parent repaints on every animation frame.
/// • [AnimatedBuilder] rebuilds only the [Transform.translate] leaf, not the
///   entire buddy body (which is a separate [child] passed in).
/// • [AnimatedContainer] on the glow ring uses the implicit animation system,
///   which runs on the raster thread and doesn't rebuild the widget tree.
/// • [ref.watch] with the full [buddyControllerProvider] is fine here because
///   the buddy widget *should* rebuild on every buddy state change — that's
///   its entire job.
class BuddyWidget extends ConsumerStatefulWidget {
  const BuddyWidget({super.key, this.size = AppDimensions.buddySize});

  /// Allows callers to size Pip differently (welcome screen vs story screen).
  final double size;

  @override
  ConsumerState<BuddyWidget> createState() => _BuddyWidgetState();
}

class _BuddyWidgetState extends ConsumerState<BuddyWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _floatController;
  late final Animation<double> _floatOffset;

  @override
  void initState() {
    super.initState();
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(
        milliseconds: AppDimensions.durationBuddyFloat,
      ),
    )..repeat(reverse: true);

    _floatOffset = Tween<double>(
      begin: 0,
      end: -AppDimensions.buddyFloatOffset,
    ).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _floatController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final buddyState = ref.watch(buddyControllerProvider);

    return RepaintBoundary(
      child: AnimatedBuilder(
        animation: _floatOffset,
        builder: (context, child) => Transform.translate(
          offset: Offset(0, _floatOffset.value),
          child: child,
        ),
        // [child] is built once and reused every frame — only the Transform
        // wrapper is invalidated by the animation.
        child: _BuddyBody(state: buddyState, size: widget.size),
      ),
    );
  }
}

/// Pure presentational widget — no animations, no providers.
/// Receives [BuddyState] from its parent and renders accordingly.
class _BuddyBody extends StatelessWidget {
  const _BuddyBody({required this.state, required this.size});

  final BuddyState state;
  final double size;

  @override
  Widget build(BuildContext context) {
    final config = _BuddyConfig.from(state);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // ── Glow ring + body ──────────────────────────────────────────
        AnimatedContainer(
          duration: const Duration(milliseconds: 500),
          curve: Curves.easeInOut,
          width: size + 16,
          height: size + 16,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // Outer glow — colour shifts with emotional state
            boxShadow: [
              BoxShadow(
                color: config.glowColor.withOpacity(0.55),
                blurRadius: 28,
                spreadRadius: 6,
              ),
              BoxShadow(
                color: config.glowColor.withOpacity(0.25),
                blurRadius: 50,
                spreadRadius: 12,
              ),
            ],
          ),
          child: _BuddyCircle(config: config, size: size),
        ),

        const SizedBox(height: AppDimensions.sm),

        // ── Emotional label ──────────────────────────────────────────
        AnimatedSwitcher(
          duration: const Duration(
            milliseconds: AppDimensions.durationMedium,
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.3),
                end: Offset.zero,
              ).animate(animation),
              child: child,
            ),
          ),
          child: Text(
            config.label,
            key: ValueKey(config.label),
            style: AppTypography.labelMedium.copyWith(
              color: AppColors.buddyRingIdle,
              letterSpacing: 0.5,
            ),
          ),
        ),
      ],
    );
  }
}

class _BuddyCircle extends StatelessWidget {
  const _BuddyCircle({required this.config, required this.size});

  final _BuddyConfig config;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            config.glowColor.withOpacity(0.3),
            AppColors.buddyBg,
          ],
          stops: const [0.0, 1.0],
        ),
        border: Border.all(
          color: config.glowColor,
          width: AppDimensions.buddyRingThickness,
        ),
      ),
      child: Center(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: Text(
            config.emoji,
            key: ValueKey(config.emoji),
            style: TextStyle(fontSize: size * 0.48),
          ),
        ),
      ),
    );
  }
}

/// Value object that maps each [BuddyState] to visual properties.
final class _BuddyConfig {
  const _BuddyConfig({
    required this.emoji,
    required this.glowColor,
    required this.label,
  });

  final String emoji;
  final Color glowColor;
  final String label;

  factory _BuddyConfig.from(BuddyState state) => switch (state) {
    BuddyIdle() => const _BuddyConfig(
      emoji: '🤖',
      glowColor: AppColors.buddyRingIdle,
      label: 'HI, I\'M PIP!',
    ),
    BuddyListening() => const _BuddyConfig(
      emoji: '🎧',
      glowColor: AppColors.buddyRingListening,
      label: 'LISTENING...',
    ),
    BuddyThinking() => const _BuddyConfig(
      emoji: '🤔',
      glowColor: AppColors.buddyRingThinking,
      label: 'THINKING...',
    ),
    BuddyCelebrating() => const _BuddyConfig(
      emoji: '🎉',
      glowColor: AppColors.buddyRingCelebrating,
      label: 'AMAZING!',
    ),
  };
}