import 'package:flutter/material.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';

class ScanProgressIndicator extends StatefulWidget {
  final double progress;
  final int maxDuration;
  final int elapsedSeconds;
  final Function(int)? onTimeWarning;

  const ScanProgressIndicator({
    super.key,
    required this.progress,
    required this.maxDuration,
    required this.elapsedSeconds,
    this.onTimeWarning,
  });

  @override
  State<ScanProgressIndicator> createState() => _ScanProgressIndicatorState();
}

class _ScanProgressIndicatorState extends State<ScanProgressIndicator>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  int _lastWarningTime = -1;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 500),
      vsync: this,
    );
  }

  @override
  void didUpdateWidget(covariant ScanProgressIndicator oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    if (widget.progress != oldWidget.progress) {
      _controller.forward(from: 0);
    }
    
    _checkTimeWarnings();
  }

  void _checkTimeWarnings() {
    final remaining = widget.maxDuration - widget.elapsedSeconds;
    final warningTimes = [300, 240, 180, 120, 60, 30, 15, 10, 5, 4, 3, 2, 1];
    
    for (final time in warningTimes) {
      if (remaining <= time && remaining > _lastWarningTime) {
        _lastWarningTime = remaining;
        widget.onTimeWarning?.call(remaining);
        break;
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = widget.progress.clamp(0.0, 1.0);
    final remaining = widget.maxDuration - widget.elapsedSeconds;
    final isWarning = remaining <= 60;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainer.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(AppTheme.borderRadiusLarge),
        border: Border.all(
          color: theme.colorScheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Time display
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.timer_outlined,
                size: 18,
                color: isWarning ? theme.colorScheme.error : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 8),
              Text(
                _formatTime(remaining),
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                  color: isWarning ? theme.colorScheme.error : theme.colorScheme.onSurface,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '/ ${_formatTime(widget.maxDuration)}',
                style: theme.textTheme.labelMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          // Progress ring
          SizedBox(
            width: 80,
            height: 80,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Background ring
                CustomPaint(
                  size: const Size(80, 80),
                  painter: _ProgressRingPainter(
                    progress: 1.0,
                    strokeWidth: 6,
                    color: theme.colorScheme.outlineVariant,
                  ),
                ),
                // Progress ring with animation
                AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    return CustomPaint(
                      size: const Size(80, 80),
                      painter: _ProgressRingPainter(
                        progress: progress,
                        strokeWidth: 6,
                        color: isWarning
                            ? theme.colorScheme.error
                            : theme.colorScheme.primary,
                        gradient: !isWarning
                            ? LinearGradient(
                                colors: [
                                  theme.colorScheme.primary,
                                  theme.colorScheme.tertiary,
                                ],
                              )
                            : null,
                        animationValue: _controller.value,
                      ),
                    );
                  },
                ),
                // Center content
                Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '${(progress * 100).toInt()}%',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (isWarning)
                      Text(
                        'Hurry!',
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }
}

class _ProgressRingPainter extends CustomPainter {
  final double progress;
  final double strokeWidth;
  final Color color;
  final Gradient? gradient;
  final double animationValue;

  _ProgressRingPainter({
    required this.progress,
    required this.strokeWidth,
    required this.color,
    this.gradient,
    this.animationValue = 0,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (gradient != null) {
      paint.shader = gradient!.createShader(
        Rect.fromCircle(center: center, radius: radius),
      );
    } else {
      paint.color = color;
    }

    // Animated sweep effect
    if (animationValue > 0) {
      final sweepAngle = 2 * math.pi * progress * animationValue;
      final accentPaint = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth + 2
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.5 * (1 - animationValue));
      
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweepAngle,
        false,
        accentPaint,
      );
    }

    // Main progress arc
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _ProgressRingPainter &&
        (oldDelegate.progress != progress ||
         oldDelegate.color != color ||
         oldDelegate.animationValue != animationValue);
  }
}