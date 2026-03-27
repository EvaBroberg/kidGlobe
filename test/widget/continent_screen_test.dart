import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:mocktail/mocktail.dart';
import 'package:kid_globe/core/audio/tts_service.dart';
import 'package:kid_globe/data/models/continent.dart';
import 'package:kid_globe/data/models/animal.dart';
import 'package:kid_globe/data/repositories/content_repository.dart';
import 'package:kid_globe/features/continent/continent_screen.dart';

// --- Fakes / Mocks ---

class MockTtsService extends Mock implements TtsService {
  @override
  bool get isSpeaking => false;
}

const testContinent = Continent(
  id: 'africa',
  name: 'Africa',
  description: 'Test continent',
  centerLat: 0,
  centerLon: 20,
  boundaryPolygon: [
    [37.0, -10.0],
    [-35.0, 25.0],
    [37.0, -10.0],
  ],
);

const testAnimal = Animal(
  id: 'african_lion',
  name: 'Lion',
  continentId: 'africa',
  species: 'Panthera leo',
  facts: ['Lions live in prides.', 'They roar loudly.'],
  mapX: 0.5,
  mapY: 0.5,
  voiceLabel: 'Lion',
  habitatNote: 'African savannas',
);

class FakeContentRepository extends ContentRepository {
  @override
  Future<List<Continent>> loadContinents() async => [testContinent];

  @override
  Future<Continent?> getContinentById(String id) async => testContinent;

  @override
  Future<List<Animal>> getAnimalsForContinent(String continentId) async =>
      [testAnimal];
}

// --- Helpers ---

Widget buildTestContinent(MockTtsService mockTts) {
  final router = GoRouter(
    initialLocation: '/continent/africa',
    routes: [
      GoRoute(path: '/', builder: (_, __) => const Scaffold()),
      GoRoute(
        path: '/continent/:id',
        builder: (_, state) =>
            ContinentScreen(continentId: state.pathParameters['id']!),
      ),
    ],
  );

  return ProviderScope(
    overrides: [
      contentRepositoryProvider.overrideWithValue(FakeContentRepository()),
      ttsServiceProvider.overrideWithValue(mockTts),
    ],
    child: MaterialApp.router(routerConfig: router),
  );
}

// --- Tests ---

void main() {
  late MockTtsService mockTts;

  setUp(() {
    mockTts = MockTtsService();
    when(() => mockTts.speak(any())).thenAnswer((_) async {});
    when(() => mockTts.speakSequence(any())).thenAnswer((_) async {});
    when(() => mockTts.stop()).thenAnswer((_) async {});
  });

  group('ContinentScreen', () {
    testWidgets('shows continent name', (tester) async {
      await tester.pumpWidget(buildTestContinent(mockTts));
      await tester.pumpAndSettle();

      expect(find.text('Africa'), findsOneWidget);
    });

    testWidgets('shows back button', (tester) async {
      await tester.pumpWidget(buildTestContinent(mockTts));
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.arrow_back_rounded), findsOneWidget);
    });

    testWidgets('shows animal card', (tester) async {
      await tester.pumpWidget(buildTestContinent(mockTts));
      await tester.pumpAndSettle();

      expect(find.text('Lion'), findsOneWidget);
    });

    testWidgets('tapping animal calls TTS speakSequence', (tester) async {
      await tester.pumpWidget(buildTestContinent(mockTts));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lion'));
      await tester.pump();

      verify(() => mockTts.speakSequence(any())).called(1);
    });

    testWidgets('tapping animal shows info panel with species and facts',
        (tester) async {
      await tester.pumpWidget(buildTestContinent(mockTts));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Lion'));
      await tester.pumpAndSettle();

      expect(find.text('Panthera leo'), findsOneWidget);
      expect(find.text('Lions live in prides.'), findsOneWidget);
      expect(find.text('They roar loudly.'), findsOneWidget);
      expect(find.text('African savannas'), findsOneWidget);
    });

    testWidgets('closing info panel hides it and stops TTS', (tester) async {
      await tester.pumpWidget(buildTestContinent(mockTts));
      await tester.pumpAndSettle();

      // Open info panel
      await tester.tap(find.text('Lion'));
      await tester.pumpAndSettle();
      expect(find.text('Panthera leo'), findsOneWidget);

      // Close it
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      // Species text should be gone (panel closed)
      expect(find.text('Panthera leo'), findsNothing);
      // stop() called on close
      verify(() => mockTts.stop()).called(greaterThanOrEqualTo(1));
    });
  });
}
