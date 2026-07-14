import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';
import 'package:roomverse_ai/presentation/providers/scan_provider.dart';
import 'package:roomverse_ai/presentation/widgets/scan/plane_visualization.dart';
import 'package:roomverse_ai/presentation/widgets/scan/point_cloud_visualization.dart';
import 'package:roomverse_ai/presentation/widgets/scan/tracking_indicator.dart';

class ARViewWidget extends ConsumerStatefulWidget {
  final void Function(dynamic) onPlaneDetected;
  final void Function(dynamic) onFrameCaptured;
  final TrackingState trackingState;

  const ARViewWidget({
    super.key,
    required this.onPlaneDetected,
    required this.onFrameCaptured,
    required this.trackingState,
  });

  @override
  ConsumerState<ARViewWidget> createState() => _ARViewWidgetState();
}

class _ARViewWidgetState extends ConsumerState<ARViewWidget>
    with TickerProviderStateMixin {
  late AnimationController _crosshairController;
  late AnimationController _scanLineController;
  late Animation<double> _crosshairScale;
  late Animation<double> _scanLinePosition;
  bool _showDebugInfo = false;

  @override
  void initState() {
    super.initState();
    _crosshairController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);

    _scanLineController = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();

    _crosshairScale = Tween<double>(begin: 1.0, end: 1.15).animate(
      CurvedAnimation(parent: _crosshairController, curve: Curves.easeInOut),
    );

    _scanLinePosition = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _scanLineController, curve: Curves.linear),
    );
  }

  @override
  void dispose() {
    _crosshairController.dispose();
    _scanLineController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);
    final theme = Theme.of(context);
    final isScanning = scanState.status == ScanStatus.scanning;
    final isProcessing = scanState.status == ScanStatus.processing;

    return Stack(
      children: [
        // Camera background (would be PlatformView in real implementation)
        _buildCameraBackground(theme),

        // Debug point cloud overlay
        if (_showDebugInfo && scanState.pointCount > 0)
          PointCloudVisualization(pointCount: scanState.pointCount),

        // Plane visualization
        if (isScanning)
          PlaneVisualization(
            planes: ref.read(scanProvider.notifier).state.currentSession?.detectedPlanes ?? [],
            trackingState: widget.trackingState,
          ),

        // Grid overlay for reference
        if (isScanning)
          _buildGridOverlay(theme),

        // Crosshair
        _buildCrosshair(theme),

        // Scan line animation
        if (isScanning)
          _buildScanLine(theme),

        // Tracking quality indicator
        TrackingIndicator(
          state: widget.trackingState,
          position: const Offset(20, 20),
        ),

        // Debug toggle
        Positioned(
          top: 100,
          right: 16,
          child: IconButton(
            icon: Icon(
              _showDebugInfo ? Icons.visibility : Icons.visibility_off,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
            ),
            onPressed: () => setState(() => _showDebugInfo = !_showDebugInfo),
            tooltip: 'Toggle debug view',
          ),
        ),

        // Edge fade for comfort
        _buildEdgeFade(theme),

        // Bottom safe area indicator
        _buildBottomSafeArea(theme),
      ],
    );
  }

  Widget _buildCameraBackground(ThemeData theme) {
    return Container(
      color: theme.colorScheme.surface,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.camera_alt_outlined,
              size: 80,
              color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.3),
            ),
            const SizedBox(height: 16),
            Text(
              'AR Camera View',
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.5),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'PlatformView would be here\n(ARCore/ARKit camera feed)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4),
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGridOverlay(ThemeData theme) {
    return CustomPaint(
      painter: _GridPainter(
        color: theme.colorScheme.primary.withValues(alpha: 0.1),
        lineWidth: 1,
        spacing: 50,
      ),
      size: Size.infinite,
    );
  }

  Widget _buildCrosshair(ThemeData theme) {
    return Center(
      child: AnimatedBuilder(
        animation: _crosshairScale,
        builder: (context, child) {
          return Transform.scale(
            scale: _crosshairScale.value,
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: theme.colorScheme.primary,
                  width: 2,
                ),
              ),
              child: Center(
                child: Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: theme.colorScheme.primary,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildScanLine(ThemeData theme) {
    return AnimatedBuilder(
      animation: _scanLinePosition,
      builder: (context, child) {
        return Positioned.fill(
          child: CustomPaint(
            painter: _ScanLinePainter(
              progress: _scanLinePosition.value,
              color: theme.colorScheme.primary.withValues(alpha: 0.6),
              lineWidth: 2,
            ),
          ),
        );
      },
    );
  }

  Widget _buildEdgeFade(ThemeData theme) {
    return Container(
      decoration: BoxDecoration(
        gradient: RadialGradient(
          center: Alignment.center,
          radius: 0.8,
          colors: [
            Colors.transparent,
            theme.colorScheme.surface.withValues(alpha: 0.3),
          ],
          stops: const [0.6, 1.0],
        ),
      ),
    );
  }

  Widget _buildBottomSafeArea(ThemeData theme) {
    return Positioned(
      bottom: 0,
      left: 0,
      right: 0,
      child: Container(
        height: MediaQuery.of(context).padding.bottom + 20,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.bottomCenter,
            end: Alignment.topCenter,
            colors: [
              theme.colorScheme.surface.withValues(alpha: 0.8),
              Colors.transparent,
            ],
          ),
        ),
      ),
    );
  }
}

class _GridPainter extends CustomPainter {
  final Color color;
  final double lineWidth;
  final double spacing;

  _GridPainter({
    required this.color,
    required this.lineWidth,
    required this.spacing,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke;

    // Vertical lines
    for (double x = 0; x < size.width; x += spacing) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }

    // Horizontal lines
    for (double y = 0; y < size.height; y += spacing) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ScanLinePainter extends CustomPainter {
  final double progress;
  final Color color;
  final double lineWidth;

  _ScanLinePainter({
    required this.progress,
    required this.color,
    required this.lineWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = lineWidth
      ..style = PaintingStyle.stroke
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          color.withValues(alpha: 0),
          color,
          color.withValues(alpha: 0),
        ],
        stops: const [0, 0.5, 1],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

    final y = size.height * progress;
    
    // Main scan line
    canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    
    // Trailing glow
    for (int i = 1; i <= 3; i++) {
      final trailY = y - (i * 20);
      if (trailY > 0) {
        final trailPaint = Paint()
          ..color = color.withValues(alpha: 0.1 * (1 - i * 0.2))
          ..strokeWidth = lineWidth + i * 2;
        canvas.drawLine(Offset(0, trailY), Offset(size.width, trailY), trailPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _ScanLinePainter && oldDelegate.progress != progress;
  }
}