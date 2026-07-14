import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';
import 'package:roomverse_ai/presentation/providers/scan_provider.dart';
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart';

class ProcessingScreen extends ConsumerStatefulWidget {
  final double progress;
  final String? stage;
  final VoidCallback onCancel;

  const ProcessingScreen({
    super.key,
    required this.progress,
    this.stage,
    required this.onCancel,
  });

  @override
  ConsumerState<ProcessingScreen> createState() => _ProcessingScreenState();
}

class _ProcessingScreenState extends ConsumerState<ProcessingScreen>
    with TickerProviderStateMixin {
  late AnimationController _mainController;
  late AnimationController _particleController;
  int _currentStageIndex = 0;

  final List<ProcessingStage> _stages = [
    ProcessingStage(
      title: 'Preparing',
      description: 'Organizing captured frames',
      icon: Icons.photo_library_outlined,
      progress: 0.1,
    ),
    ProcessingStage(
      title: 'Aligning',
      description: 'Matching frames with SLAM',
      icon: Icons.center_focus_strong_outlined,
      progress: 0.3,
    ),
    ProcessingStage(
      title: 'Point Cloud',
      description: 'Building 3D point cloud',
      icon: Icons.scatter_plot_outlined,
      progress: 0.5,
    ),
    ProcessingStage(
      title: 'Meshing',
      description: 'Reconstructing surfaces',
      icon: Icons.crop_free_outlined,
      progress: 0.7,
    ),
    ProcessingStage(
      title: 'Texturing',
      description: 'Applying photorealistic materials',
      icon: Icons.palette_outlined,
      progress: 0.85,
    ),
    ProcessingStage(
      title: 'Detection',
      description: 'Identifying furniture & objects',
      icon: Icons.search_outlined,
      progress: 0.95,
    ),
    ProcessingStage(
      title: 'Finalizing',
      description: 'Optimizing for AR viewing',
      icon: Icons.check_circle_outline,
      progress: 1.0,
    ),
  ];

  @override
  void initState() {
    super.initState();
    _mainController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _particleController = AnimationController(
      duration: const Duration(seconds: 3),
      vsync: this,
    )..repeat();
  }

  @override
  void didUpdateWidget(covariant ProcessingScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Update stage based on progress
    final newIndex = _stages.indexWhere((s) => s.progress > widget.progress);
    if (newIndex != -1 && newIndex != _currentStageIndex) {
      setState(() => _currentStageIndex = newIndex);
    } else if (newIndex == -1 && _currentStageIndex != _stages.length - 1) {
      setState(() => _currentStageIndex = _stages.length - 1);
    }
  }

  @override
  void dispose() {
    _mainController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = widget.progress.clamp(0.0, 1.0);
    final currentStage = _stages[_currentStageIndex.clamp(0, _stages.length - 1)];

    return Container(
      color: theme.colorScheme.surface,
      child: Stack(
        children: [
          // Background particles
          _buildParticles(theme),

          // Main content
          Center(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Processing animation
                  _buildProcessingAnimation(theme, progress)
                      .animate()
                      .fadeIn(duration: 500.ms)
                      .scale(delay: 200.ms),

                  const SizedBox(height: 40),

                  // Stage info
                  GlassCard(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.primaryContainer,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Icon(
                                currentStage.icon,
                                color: theme.colorScheme.onPrimaryContainer,
                                size: 28,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    currentStage.title,
                                    style: theme.textTheme.titleLarge?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    currentStage.description,
                                    style: theme.textTheme.bodyMedium?.copyWith(
                                      color: theme.colorScheme.onSurfaceVariant,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        
                        // Progress bar
                        _buildProgressBar(theme, progress),
                        const SizedBox(height: 12),
                        
                        // Percentage
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Overall Progress',
                              style: theme.textTheme.labelMedium?.copyWith(
                                color: theme.colorScheme.onSurfaceVariant,
                              ),
                            ),
                            Text(
                              '${(progress * 100).toInt()}%',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  // Stage indicators
                  _buildStageIndicators(theme, progress),

                  const SizedBox(height: 32),

                  // Cancel button
                  TextButton.icon(
                    onPressed: widget.onCancel,
                    icon: const Icon(Icons.cancel_outlined),
                    label: const Text('Cancel Processing'),
                    style: TextButton.styleFrom(
                      foregroundColor: theme.colorScheme.error,
                    ),
                  ).animate().fadeIn(delay: 600.ms),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildParticles(ThemeData theme) {
    return AnimatedBuilder(
      animation: _particleController,
      builder: (context, child) {
        return CustomPaint(
          size: Size.infinite,
          painter: _ParticlePainter(
            progress: _particleController.value,
            color: theme.colorScheme.primary.withValues(alpha: 0.3),
            count: 30,
          ),
        );
      },
    );
  }

  Widget _buildProcessingAnimation(ThemeData theme, double progress) {
    return AnimatedBuilder(
      animation: _mainController,
      builder: (context, child) {
        final pulse = 1.0 + _mainController.value * 0.1;
        
        return Transform.scale(
          scale: pulse,
          child: Stack(
            alignment: Alignment.center,
            children: [
              // Outer rings
              ...List.generate(3, (i) {
                final delay = i * 0.2;
                final ringProgress = (progress - delay).clamp(0.0, 1.0);
                return SizedBox(
                  width: 120 + i * 30,
                  height: 120 + i * 30,
                  child: CustomPaint(
                    painter: _ProcessingRingPainter(
                      progress: ringProgress,
                      color: theme.colorScheme.primary.withValues(
                        alpha: 0.3 - i * 0.08,
                      ),
                      strokeWidth: 3,
                    ),
                  ),
                );
              }),
              
              // Main circle
              SizedBox(
                width: 120,
                height: 120,
                child: CircularProgressIndicator(
                  value: progress,
                  strokeWidth: 6,
                  backgroundColor: theme.colorScheme.primaryContainer,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    theme.colorScheme.primary,
                  ),
                ),
              ),
              
              // Center icon
              Container(
                width: 60,
                height: 60,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: theme.colorScheme.primaryContainer,
                ),
                child: Icon(
                  _getStageIcon(progress),
                  size: 30,
                  color: theme.colorScheme.onPrimaryContainer,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  IconData _getStageIcon(double progress) {
    if (progress < 0.2) return Icons.photo_library_outlined;
    if (progress < 0.4) return Icons.center_focus_strong_outlined;
    if (progress < 0.6) return Icons.scatter_plot_outlined;
    if (progress < 0.8) return Icons.crop_free_outlined;
    if (progress < 0.95) return Icons.palette_outlined;
    if (progress < 1.0) return Icons.search_outlined;
    return Icons.check_circle;
  }

  Widget _buildProgressBar(ThemeData theme, double progress) {
    return Stack(
      children: [
        Container(
          height: 8,
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(4),
          ),
        ),
        FractionallySizedBox(
          widthFactor: progress,
          child: Container(
            height: 8,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(4),
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.tertiary,
                ],
              ),
            ),
          ),
        ),
        // Stage markers
        ..._stages.map((stage) {
          final isReached = progress >= stage.progress;
          return Positioned(
            left: stage.progress,
            top: -2,
            bottom: -2,
            child: Container(
              width: 4,
              height: 12,
              decoration: BoxDecoration(
                color: isReached ? theme.colorScheme.primary : theme.colorScheme.outline,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildStageIndicators(ThemeData theme, double progress) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: _stages.asMap().entries.map((entry) {
        final index = entry.key;
        final stage = entry.value;
        final isCompleted = progress >= stage.progress;
        final isCurrent = index == _currentStageIndex && !isCompleted;
        
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            color: isCompleted
                ? theme.colorScheme.primaryContainer
                : isCurrent
                    ? theme.colorScheme.secondaryContainer
                    : theme.colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            border: Border.all(
              color: isCompleted
                  ? theme.colorScheme.primary
                  : isCurrent
                      ? theme.colorScheme.secondary
                      : theme.colorScheme.outlineVariant,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                isCompleted ? Icons.check_rounded : stage.icon,
                size: 16,
                color: isCompleted
                    ? theme.colorScheme.onPrimaryContainer
                    : isCurrent
                        ? theme.colorScheme.onSecondaryContainer
                        : theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(width: 6),
              Text(
                stage.title,
                style: theme.textTheme.labelMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: isCompleted
                      ? theme.colorScheme.onPrimaryContainer
                      : isCurrent
                          ? theme.colorScheme.onSecondaryContainer
                          : theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}

class ProcessingStage {
  final String title;
  final String description;
  final IconData icon;
  final double progress;

  const ProcessingStage({
    required this.title,
    required this.description,
    required this.icon,
    required this.progress,
  });
}

class _ProcessingRingPainter extends CustomPainter {
  final double progress;
  final Color color;
  final double strokeWidth;

  _ProcessingRingPainter({
    required this.progress,
    required this.color,
    required this.strokeWidth,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = (size.width - strokeWidth) / 2;
    
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..color = color;

    final sweepAngle = 2 * math.pi * progress;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: radius),
      -math.pi / 2,
      sweepAngle,
      false,
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ParticlePainter extends CustomPainter {
  final double progress;
  final Color color;
  final int count;

  _ParticlePainter({
    required this.progress,
    required this.color,
    required this.count,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    final random = math.Random(42);

    for (int i = 0; i < count; i++) {
      final x = random.nextDouble() * size.width;
      final y = (random.nextDouble() * size.height + progress * size.height) % size.height;
      final radius = 1 + random.nextDouble() * 3;
      final opacity = 0.1 + random.nextDouble() * 0.4;
      
      paint.color = color.withValues(alpha: opacity);
      canvas.drawCircle(Offset(x, y), radius, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _ParticlePainter && oldDelegate.progress != progress;
  }
}

import 'dart:math' as math;