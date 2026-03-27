import 'package:flutter/material.dart';
import '../core/theme/app_theme.dart';
import 'router.dart';

class KidGlobeApp extends StatelessWidget {
  const KidGlobeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'kidGlobe',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      routerConfig: appRouter,
    );
  }
}
