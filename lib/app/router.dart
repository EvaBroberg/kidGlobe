import 'package:go_router/go_router.dart';
import '../features/globe/globe_screen.dart';
import '../features/continent/continent_screen.dart';

final appRouter = GoRouter(
  initialLocation: '/',
  routes: [
    GoRoute(
      path: '/',
      builder: (context, state) => const GlobeScreen(),
    ),
    GoRoute(
      path: '/continent/:id',
      builder: (context, state) {
        final continentId = state.pathParameters['id']!;
        return ContinentScreen(continentId: continentId);
      },
    ),
  ],
);
