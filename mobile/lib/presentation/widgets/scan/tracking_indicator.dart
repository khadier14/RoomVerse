import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';
import 'package:roomverse_ai/presentation/providers/scan_provider.dart';
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart';

class PointCloudVisualization extends ConsumerWidget {
  final int pointCount;

  const PointCloudVisualization({
    super.key,
    required this.pointCount,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    return Positioned.fill(
      child: CustomPaint(
        painter: _PointCloudPainter(
          pointCount: math.min(pointCount, 2000),
          color: theme.colorScheme.primary.withValues(alpha: 0.3),
        ),
      ),
    );
  }
}

class _PointCloudPainter extends CustomPainter {
  final int pointCount;
  final Color color;

  _PointCloudPainter({
    required this.pointCount,
    required this.color,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final random = math.Random(123);
    final centerX = size.width / 2;
    final centerY = size.height / 2;

    for (int i = 0; i < pointCount; i++) {
      final angle = random.nextDouble() * 2 * math.pi;
      final radius = random.nextDouble() * math.min(size.width, size.height) * 0.4;
      final x = centerX + radius * math.cos(angle);
      final y = centerY + radius * math.sin(angle);
      
      final pointSize = 0.5 + random.nextDouble() * 1.5;
      canvas.drawCircle(Offset(x, y), pointSize, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _PointCloudPainter &&
        oldDelegate.pointCount != pointCount &&
        oldDelegate.color != color;
  }
}

class TrackingIndicator extends ConsumerWidget {
  final TrackingState state;
  final Offset position;

  const TrackingIndicator({
    super.key,
    required this.state,
    required this.position,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    
    Color indicatorColor;
    String label;
    IconData icon;

    switch (state) {
      case TrackingState.normal:
        indicatorColor = theme.colorScheme.tertiary;
        label = 'Tracking';
        icon = Icons.gps_fixed_rounded;
        break;
      case TrackingState.limited:
        indicatorColor = theme.colorScheme.secondary;
        label = 'Limited';
        icon = Icons.gps_not_fixed_rounded;
        break;
      case TrackingState.initializing:
        indicatorColor = theme.colorScheme.primary;
        label = 'Initializing';
        icon = Icons.sync_rounded;
        break;
      case TrackingState.paused:
        indicatorColor = theme.colorScheme.error;
        label = 'Paused';
        icon = Icons.pause_circle_rounded;
        break;
    }

    return Positioned(
      left: position.dx,
      top: position.dy,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 14, color: indicatorColor),
            const SizedBox(width: 6),
            Text(
              label,
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: indicatorColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

import 'dart:math' as math;