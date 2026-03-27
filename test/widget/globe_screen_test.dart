import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:kid_globe/data/models/continent.dart';
import 'package:kid_globe/data/repositories/content_repository.dart';
import 'package:kid_globe/features/globe/globe_screen.dart';

class FakeContentRepository extends ContentRepository {
  @override
  Future<List<Continent>> loadContinents() async => [
        const Continent(
          id: 'africa',
          name: 'Africa',
          description: 'Test',
          centerLat: 0,
          centerLon: 20,
          boundaryPolygon: [
            [37.0, -10.0],
            [35.0, 10.0],
            [-35.0, 25.0],
            [-5.0, -10.0],
            [37.0, -10.0],
          ],
        ),
      ];
}

/// Helper to build testable globe wrapped in required providers.
Widget buildTestGlobe() {
  final router = GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const GlobeScreen()),
      GoRoute(
        path: '/continent/:id',
        builder: (_, __) => const Scaffold(body: Text('continent')),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      contentRepositoryProvider.overrideWithValue(FakeContentRepository()),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

void main() {
  group('GlobeScreen', () {
    testWidgets('renders CustomPaint and GestureDetector', (tester) async {
      await tester.pumpWidget(buildTestGlobe());
      // Use pump() — globe has a repeating AnimationController
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      expect(find.byType(CustomPaint), findsWidgets);
      expect(find.byType(GestureDetector), findsWidgets);
    });

    testWidgets('handles drag without crashing', (tester) async {
      await tester.pumpWidget(buildTestGlobe());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Start a drag, move, release
      final gesture = await tester.startGesture(const Offset(200, 400));
      await tester.pump();
      await gesture.moveBy(const Offset(80, 0));
      await tester.pump();
      await gesture.moveBy(const Offset(-40, 20));
      await tester.pump();
      await gesture.up();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Still rendering after drag
      expect(find.byType(CustomPaint), findsWidgets);
    });

    testWidgets('tap outside globe radius does not crash', (tester) async {
      await tester.pumpWidget(buildTestGlobe());
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Tap in the far corner (outside globe circle)
      await tester.tapAt(const Offset(5, 5));
      await tester.pump();

      expect(find.byType(CustomPaint), findsWidgets);
    });
  });
}
