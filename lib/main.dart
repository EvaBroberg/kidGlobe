import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'app/app.dart';
import 'core/logging/app_logger.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  // Configure logging (set debugOverlay: true for development)
  AppLogger.configure(
    minLevel: LogLevel.debug,
    debugOverlay: false,
  );
  AppLogger.info('App', 'kidGlobe launching');

  // Immersive full-screen mode
  SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);

  runApp(
    const ProviderScope(
      child: KidGlobeApp(),
    ),
  );
}
