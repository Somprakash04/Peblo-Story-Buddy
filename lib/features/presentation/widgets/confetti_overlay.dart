import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../controller/quiz_controller.dart';
import '../../../states/quiz_state.dart';

/// Full-screen confetti layer that sits atop the story screen Stack.
///
/// Listens to [quizControllerProvider] and plays the ConfettiController
/// when a correct answer is registered.  Placed in a Stack so it doesn't
/// affect layout — purely overlay.
///
/// Performance: [ConfettiWidget] handles its own repaint boundary internally.
/// We create exactly one [ConfettiController] per widget lifetime.
class ConfettiOverlay extends ConsumerStatefulWidget {
  const ConfettiOverlay({super.key});

  @override
  ConsumerState<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends ConsumerState<ConfettiOverlay> {
  late final ConfettiController _controller;

  @override
  void initState() {
    super.initState();
    _controller = ConfettiController(
      duration: const Duration(seconds: 4),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ref.listen is the correct place to trigger side-effects from state changes.
    ref.listen<QuizState>(quizControllerProvider, (prev, next) {
      if (next is QuizAnswered && next.isCorrect) {
        _controller.play();
      }
    });

    return IgnorePointer(
      // Confetti should never block taps on the UI below it
      child: Align(
        alignment: Alignment.topCenter,
        child: ConfettiWidget(
          confettiController: _controller,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          numberOfParticles: 45,
          maxBlastForce: 28,
          minBlastForce: 12,
          gravity: 0.22,
          emissionFrequency: 0.05,
          colors: const [
            AppColors.primary,       // coral
            AppColors.secondary,     // purple
            AppColors.accent,        // gold
            Color(0xFF10B981),       // emerald
            Color(0xFFF43F5E),       // rose
            Color(0xFF06B6D4),       // cyan
            Color(0xFFFFFFFF),       // white sparkles
          ],
          strokeWidth: 1.5,
          strokeColor: Colors.white30,
        ),
      ),
    );
  }
}