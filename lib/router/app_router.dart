import 'package:go_router/go_router.dart';
import '../screens/screen_a.dart';
import '../screens/screen_b.dart';
import '../screens/screen_c.dart';

final GoRouter appRouter = GoRouter(
  initialLocation: '/a',
  routes: [
    GoRoute(
      path: '/a',
      builder: (context, state) {
        final extra = state.extra as Map<String, dynamic>?;
        return ScreenA(
          showCongratulations: extra?['showCongratulations'] ?? false,
        );
      },
    ),
    GoRoute(
      path: '/b',
      builder: (context, state) {
        final extra = state.extra as Map<String, String>?;
        return ScreenB(
          phrase: extra?['phrase'],
          hashtags: extra?['hashtags'],
        );
      },
    ),
    GoRoute(
      path: '/c',
      builder: (context, state) => const ScreenC(),
    ),
  ],
);

