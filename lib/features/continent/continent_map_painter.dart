import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';
import '../../data/models/continent.dart';

class ContinentMapPainter extends CustomPainter {
  final Continent continent;

  ContinentMapPainter({required this.continent});

  @override
  void paint(Canvas canvas, Size size) {
    final color = AppTheme.continentColor(continent.id);

    // Draw background gradient
    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0.1),
          color.withValues(alpha: 0.05),
        ],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    // Draw continent shape
    if (continent.boundaryPolygon.isEmpty) return;

    // Find bounds for normalization
    double minLat = 90, maxLat = -90, minLon = 180, maxLon = -180;
    for (final p in continent.boundaryPolygon) {
      minLat = min(minLat, p[0]);
      maxLat = max(maxLat, p[0]);
      minLon = min(minLon, p[1]);
      maxLon = max(maxLon, p[1]);
    }

    final latRange = maxLat - minLat;
    final lonRange = maxLon - minLon;
    if (latRange == 0 || lonRange == 0) return;

    // Scale to fit with padding
    final padding = size.width * 0.1;
    final drawWidth = size.width - padding * 2;
    final drawHeight = size.height - padding * 2;

    final scaleX = drawWidth / lonRange;
    final scaleY = drawHeight / latRange;
    final scale = min(scaleX, scaleY);

    final offsetX = padding + (drawWidth - lonRange * scale) / 2;
    final offsetY = padding + (drawHeight - latRange * scale) / 2;

    final path = Path();
    for (int i = 0; i < continent.boundaryPolygon.length; i++) {
      final lat = continent.boundaryPolygon[i][0];
      final lon = continent.boundaryPolygon[i][1];
      final x = offsetX + (lon - minLon) * scale;
      final y = offsetY + (maxLat - lat) * scale; // Flip Y

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();

    // Fill
    final fillPaint = Paint()
      ..color = color.withValues(alpha: 0.6)
      ..style = PaintingStyle.fill;
    canvas.drawPath(path, fillPaint);

    // Outline
    final outlinePaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    canvas.drawPath(path, outlinePaint);

    // Inner glow
    final glowPaint = Paint()
      ..color = color.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6.0
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);
    canvas.drawPath(path, glowPaint);
  }

  @override
  bool shouldRepaint(covariant ContinentMapPainter oldDelegate) {
    return oldDelegate.continent.id != continent.id;
  }
}
