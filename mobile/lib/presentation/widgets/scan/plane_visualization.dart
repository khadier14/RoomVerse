import 'package:flutter/material.dart';
import 'package:roomverse_ai/core/services/ar/ar_service.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';

class PlaneVisualization extends StatelessWidget {
  final List<ARPlane> planes;
  final TrackingState trackingState;

  const PlaneVisualization({
    super.key,
    required this.planes,
    required this.trackingState,
  });

  @override
  Widget build(BuildContext context) {
    if (planes.isEmpty || trackingState != TrackingState.normal) {
      return const SizedBox.shrink();
    }

    return Stack(
      children: planes.map((plane) => _PlaneOverlay(plane: plane)).toList(),
    );
  }
}

class _PlaneOverlay extends StatelessWidget {
  final ARPlane plane;

  const _PlaneOverlay({required this.plane});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = _getPlaneColor(theme);

    return Positioned.fill(
      child: CustomPaint(
        painter: _PlanePainter(
          plane: plane,
          color: color,
        ),
      ),
    );
  }

  Color _getPlaneColor(ThemeData theme) {
    switch (plane.classification) {
      case PlaneClassification.floor:
        return theme.colorScheme.primary;
      case PlaneClassification.ceiling:
        return theme.colorScheme.tertiary;
      case PlaneClassification.wall:
        return theme.colorScheme.secondary;
      case PlaneClassification.table:
        return theme.colorScheme.primaryContainer;
      case PlaneClassification.seat:
        return theme.colorScheme.secondaryContainer;
      default:
        return theme.colorScheme.outline;
    }
  }
}

class _PlanePainter extends CustomPainter {
  final ARPlane plane;
  final Color color;

  _PlanePainter({
    required this.plane,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // In a real implementation, this would project 3D plane to 2D screen
    // For now, we draw a visual representation
    
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..color = color;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = color.withValues(alpha: 0.1);

    // Draw a simple rectangle representation
    final center = Offset(size.width / 2, size.height / 2);
    final width = size.width * 0.4;
    final height = size.height * 0.3;
    
    final rect = Rect.fromCenter(
      center: center,
      width: width,
      height: height,
    );

    canvas.drawRect(rect, fillPaint);
    canvas.drawRect(rect, paint);

    // Draw classification label
    final textPainter = TextPainter(
      text: TextSpan(
        text: plane.classification.name.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.w600,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    textPainter.layout();
    textPainter.paint(
      canvas,
      Offset(center.dx - textPainter.width / 2, rect.top - 20),
    );

    // Draw confidence
    final confPainter = TextPainter(
      text: TextSpan(
        text: '${(plane.confidence * 100).toInt()}%',
        style: TextStyle(
          color: color.withValues(alpha: 0.7),
          fontSize: 9,
        ),
      ),
      textDirection: TextDirection.ltr,
    );
    confPainter.layout();
    confPainter.paint(
      canvas,
      Offset(center.dx - confPainter.width / 2, rect.bottom + 4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _PlanePainter && 
        oldDelegate.plane.id != plane.id ||
        oldDelegate.color != color;
  }
}