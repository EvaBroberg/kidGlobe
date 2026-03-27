import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/audio/tts_service.dart';
import '../../core/logging/app_logger.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/geo_utils.dart';
import '../../data/models/continent.dart';
import '../../data/repositories/content_repository.dart';
import 'globe_painter.dart';

class GlobeScreen extends ConsumerStatefulWidget {
  const GlobeScreen({super.key});

  @override
  ConsumerState<GlobeScreen> createState() => _GlobeScreenState();
}

class _GlobeScreenState extends ConsumerState<GlobeScreen>
    with TickerProviderStateMixin {
  static const String _tag = 'Globe';

  double _rotationY = 0.0;
  double _rotationX = 0.3;
  double _velocityY = 0.005; // Idle rotation
  double _velocityX = 0.0;
  bool _isDragging = false;
  String? _highlightedContinent;
  double? _debugLat;
  double? _debugLon;

  late AnimationController _idleController;
  AnimationController? _zoomController;
  double _zoomScale = 1.0;
  double _zoomOpacity = 1.0;

  @override
  void initState() {
    super.initState();
    AppLogger.info(_tag, 'Globe screen initialized');

    _idleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1),
    )..addListener(_onIdleTick);
    _idleController.repeat();
  }

  void _onIdleTick() {
    if (!_isDragging) {
      setState(() {
        _rotationY += _velocityY;
        _rotationX += _velocityX;

        // Dampen velocity
        _velocityY *= 0.995;
        _velocityX *= 0.995;

        // Minimum idle rotation
        if (_velocityY.abs() < 0.003 && !_isDragging) {
          _velocityY = 0.003;
        }
        if (_velocityX.abs() < 0.0001) {
          _velocityX = 0.0;
        }

        // Clamp X rotation to avoid flipping over poles
        _rotationX = _rotationX.clamp(-1.2, 1.2);
      });
    }
  }

  void _onPanStart(DragStartDetails details) {
    _isDragging = true;
    _velocityY = 0;
    _velocityX = 0;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    setState(() {
      _rotationY += details.delta.dx * 0.005;
      _rotationX -= details.delta.dy * 0.005;
      _rotationX = _rotationX.clamp(-1.2, 1.2);
    });
  }

  void _onPanEnd(DragEndDetails details) {
    _isDragging = false;
    _velocityY = details.velocity.pixelsPerSecond.dx * 0.00003;
    _velocityX = -details.velocity.pixelsPerSecond.dy * 0.00003;
    AppLogger.debug(_tag, 'Drag ended with velocity: (${_velocityY.toStringAsFixed(4)}, ${_velocityX.toStringAsFixed(4)})');
  }

  void _onTapUp(TapUpDetails details, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = min(cx, cy) * 0.88;

    final latLon = GeoUtils.screenToLatLon(
      details.localPosition.dx,
      details.localPosition.dy,
      cx, cy, radius,
      _rotationY, _rotationX,
    );

    if (latLon == null) {
      AppLogger.debug(_tag, 'Tap outside globe');
      return;
    }

    final lat = latLon[0];
    final lon = latLon[1];
    AppLogger.info(_tag, 'Globe tapped at lat=${ lat.toStringAsFixed(1)}, lon=${lon.toStringAsFixed(1)}');

    setState(() {
      _debugLat = lat;
      _debugLon = lon;
    });

    // Find continent
    final continentsAsync = ref.read(continentsProvider);
    continentsAsync.whenData((continents) {
      final zones = continents
          .map((c) => ContinentHitZone(id: c.id, polygon: c.boundaryPolygon))
          .toList();
      final continentId = GeoUtils.findContinent(lat, lon, zones);

      if (continentId != null) {
        AppLogger.info(_tag, 'Continent detected: $continentId');
        _onContinentTapped(continentId, continents);
      } else {
        AppLogger.debug(_tag, 'Tap on ocean');
        setState(() => _highlightedContinent = null);
      }
    });
  }

  void _onContinentTapped(String continentId, List<Continent> continents) {
    final continent = continents.firstWhere((c) => c.id == continentId);

    setState(() => _highlightedContinent = continentId);

    // Speak continent name
    ref.read(ttsServiceProvider).speak(continent.name);

    // Animate zoom and navigate
    _zoomController?.dispose();
    _zoomController = AnimationController(
      vsync: this,
      duration: AppTheme.longAnimation,
    );

    final zoomAnimation = CurvedAnimation(
      parent: _zoomController!,
      curve: Curves.easeInCubic,
    );

    zoomAnimation.addListener(() {
      setState(() {
        _zoomScale = 1.0 + zoomAnimation.value * 3.0;
        _zoomOpacity = 1.0 - zoomAnimation.value;
      });
    });

    _zoomController!.forward().then((_) {
      if (mounted) {
        context.push('/continent/$continentId');
        // Reset zoom after navigation
        Future.delayed(const Duration(milliseconds: 100), () {
          if (mounted) {
            setState(() {
              _zoomScale = 1.0;
              _zoomOpacity = 1.0;
              _highlightedContinent = null;
            });
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _idleController.dispose();
    _zoomController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final continentsAsync = ref.watch(continentsProvider);

    return Scaffold(
      backgroundColor: AppTheme.spaceBlack,
      body: Container(
        decoration: const BoxDecoration(
          gradient: RadialGradient(
            center: Alignment.center,
            radius: 1.2,
            colors: [
              Color(0xFF0F1B3D),
              Color(0xFF0A0E27),
              Color(0xFF050510),
            ],
          ),
        ),
        child: continentsAsync.when(
          loading: () => const Center(
            child: CircularProgressIndicator(color: AppTheme.skyBlue),
          ),
          error: (e, _) => Center(
            child: Text('Failed to load: $e',
                style: const TextStyle(color: Colors.white)),
          ),
          data: (continents) => _buildGlobe(continents),
        ),
      ),
    );
  }

  Widget _buildGlobe(List<Continent> continents) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = Size(constraints.maxWidth, constraints.maxHeight);

        return Transform.scale(
          scale: _zoomScale,
          child: Opacity(
            opacity: _zoomOpacity.clamp(0.0, 1.0),
            child: GestureDetector(
              onPanStart: _onPanStart,
              onPanUpdate: _onPanUpdate,
              onPanEnd: _onPanEnd,
              onTapUp: (details) => _onTapUp(details, size),
              child: CustomPaint(
                size: size,
                painter: GlobePainter(
                  rotationY: _rotationY,
                  rotationX: _rotationX,
                  continents: continents,
                  highlightedContinent: _highlightedContinent,
                  showDebug: AppLogger.debugOverlay,
                  debugTapLat: _debugLat,
                  debugTapLon: _debugLon,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
