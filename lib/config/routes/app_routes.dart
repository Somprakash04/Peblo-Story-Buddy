import 'package:go_router/go_router.dart';

import '../../features/presentation/screens/story_screen.dart';
import '../../features/presentation/screens/welcome_screen.dart';

/// Application router — all routes defined in one file.
///
/// GoRouter is preferred over Navigator 2.0 boilerplate because:
/// • Declarative routes survive deep-linking and hot-reload cleanly
/// • Typed params via [GoRouterState.extra] avoids string-based casting
/// • redirect hooks can later enforce auth / parental gate without
///   touching individual screens
final appRouter = GoRouter(
  initialLocation: AppRoutes.welcome,
  debugLogDiagnostics: false, // set true during development
  routes: [
    GoRoute(
      path: AppRoutes.welcome,
      name: 'welcome',
      builder: (_, __) => const WelcomeScreen(),
    ),
    GoRoute(
      path: AppRoutes.story,
      name: 'story',
      builder: (_, __) => const StoryScreen(),
    ),
  ],
);

/// Route path constants — never use raw string literals at call sites.
abstract final class AppRoutes {
  static const welcome = '/';
  static const story = '/story';
}