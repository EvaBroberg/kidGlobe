import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kid_globe/app/app.dart';

void main() {
  testWidgets('App launches and renders', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(child: KidGlobeApp()),
    );

    // pump() only — the globe has a repeating animation so pumpAndSettle never returns
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));

    expect(find.byType(KidGlobeApp), findsOneWidget);
    // The globe screen uses GestureDetector for touch input
    expect(find.byType(GestureDetector), findsWidgets);
  });
}
