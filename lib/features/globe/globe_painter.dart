import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/geo_utils.dart';
import '../../data/models/continent.dart';

class GlobePainter extends CustomPainter {
  final double rotationY;
  final double rotationX;
  final List<Continent> continents;
  final String? highlightedContinent;
  final bool showDebug;
  final double? debugTapLat;
  final double? debugTapLon;

  GlobePainter({
    required this.rotationY,
    required this.rotationX,
    required this.continents,
    this.highlightedContinent,
    this.showDebug = false,
    this.debugTapLat,
    this.debugTapLon,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final cx = size.width / 2;
    final cy = size.height / 2;
    final radius = min(cx, cy) * 0.88;

    _drawAtmosphere(canvas, cx, cy, radius);
    _drawOcean(canvas, cx, cy, radius);
    _drawContinents(canvas, cx, cy, radius);
    _drawGlobeSheen(canvas, cx, cy, radius);

    if (showDebug && debugTapLat != null && debugTapLon != null) {
      _drawDebugInfo(canvas, size, cx, cy, radius);
    }
  }

  void _drawAtmosphere(Canvas canvas, double cx, double cy, double radius) {
    final atmospherePaint = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.lightBlue.withValues(alpha: 0.15),
          Colors.lightBlue.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        stops: const [0.85, 0.95, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius * 1.15));

    canvas.drawCircle(Offset(cx, cy), radius * 1.15, atmospherePaint);
  }

  void _drawOcean(Canvas canvas, double cx, double cy, double radius) {
    final oceanPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.3, -0.3),
        colors: [
          const Color(0xFF4A9BD9),
          const Color(0xFF2171B5),
          const Color(0xFF1A5276),
        ],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));

    canvas.drawCircle(Offset(cx, cy), radius, oceanPaint);
  }

  void _drawContinents(Canvas canvas, double cx, double cy, double radius) {
    for (final continent in continents) {
      final color = AppTheme.continentColor(continent.id);
      final isHighlighted = continent.id == highlightedContinent;

      final paint = Paint()
        ..color = isHighlighted ? color.withValues(alpha: 1.0) : color.withValues(alpha: 0.85)
        ..style = PaintingStyle.fill;

      if (isHighlighted) {
        paint.color = Color.lerp(color, Colors.white, 0.3)!;
      }

      final path = Path();
      bool started = false;

      for (final point in continent.boundaryPolygon) {
        final lat = point[0];
        final lon = point[1];
        final sphere = GeoUtils.latLonToSphere(lat, lon);
        final projected = GeoUtils.projectOrthographic(
          sphere[0], sphere[1], sphere[2],
          rotationY, rotationX,
          cx, cy, radius,
        );

        if (projected != null) {
          if (!started) {
            path.moveTo(projected[0], projected[1]);
            started = true;
          } else {
            path.lineTo(projected[0], projected[1]);
          }
        }
      }

      if (started) {
        path.close();
        canvas.drawPath(path, paint);

        // Outline
        final outlinePaint = Paint()
          ..color = color.withValues(alpha: 0.4)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5;
        canvas.drawPath(path, outlinePaint);
      }
    }
  }

  void _drawGlobeSheen(Canvas canvas, double cx, double cy, double radius) {
    final sheenPaint = Paint()
      ..shader = RadialGradient(
        center: const Alignment(-0.4, -0.5),
        radius: 0.8,
        colors: [
          Colors.white.withValues(alpha: 0.25),
          Colors.white.withValues(alpha: 0.05),
          Colors.transparent,
        ],
        stops: const [0.0, 0.3, 1.0],
      ).createShader(Rect.fromCircle(center: Offset(cx, cy), radius: radius));

    canvas.drawCircle(Offset(cx, cy), radius, sheenPaint);
  }

  void _drawDebugInfo(Canvas canvas, Size size, double cx, double cy, double radius) {
    final textPainter = TextPainter(
      text: TextSpan(
        text: 'Lat: ${debugTapLat!.toStringAsFixed(1)}, Lon: ${debugTapLon!.toStringAsFixed(1)}',
        style: const TextStyle(color: Colors.yellow, fontSize: 14),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(canvas, Offset(10, size.height - 30));

    // Draw tap point on globe
    final sphere = GeoUtils.latLonToSphere(debugTapLat!, debugTapLon!);
    final proj = GeoUtils.projectOrthographic(
      sphere[0], sphere[1], sphere[2],
      rotationY, rotationX,
      cx, cy, radius,
    );
    if (proj != null) {
      canvas.drawCircle(
        Offset(proj[0], proj[1]),
        6,
        Paint()..color = Colors.red,
      );
    }
  }

  @override
  bool shouldRepaint(covariant GlobePainter oldDelegate) {
    return oldDelegate.rotationY != rotationY ||
        oldDelegate.rotationX != rotationX ||
        oldDelegate.highlightedContinent != highlightedContinent ||
        oldDelegate.debugTapLat != debugTapLat;
  }
}
