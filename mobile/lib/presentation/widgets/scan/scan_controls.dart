import 'package:flutter/material.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart';

class ScanControls extends StatelessWidget {
  final bool isScanning;
  final TrackingState trackingState;
  final int framesCaptured;
  final VoidCallback onStartScan;
  final VoidCallback onStopScan;
  final VoidCallback? onUndo;
  final VoidCallback onFlashToggle;
  final bool isFlashOn;

  const ScanControls({
    super.key,
    required this.isScanning,
    required this.trackingState,
    required this.framesCaptured,
    required this.onStartScan,
    required this.onStopScan,
    this.onUndo,
    required this.onFlashToggle,
    required this.isFlashOn,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Main action button
        _buildMainButton(theme),

        const SizedBox(height: 16),

        // Secondary controls
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            // Undo
            _SecondaryControlButton(
              icon: Icons.undo_rounded,
              label: 'Undo',
              onPressed: onUndo,
              enabled: onUndo != null,
              tooltip: 'Remove last capture',
            ),

            const SizedBox(width: 16),

            // Flash
            _SecondaryControlButton(
              icon: isFlashOn ? Icons.flash_on_rounded : Icons.flash_off_rounded,
              label: 'Flash',
              onPressed: onFlashToggle,
              enabled: true,
              isActive: isFlashOn,
              tooltip: isFlashOn ? 'Turn off flash' : 'Turn on flash',
            ),

            const SizedBox(width: 16),

            // Frame count
            _SecondaryControlButton(
              icon: Icons.photo_camera_outlined,
              label: '$framesCaptured',
              onPressed: null,
              enabled: false,
              showAsInfo: true,
              tooltip: 'Frames captured',
            ),
          ],
        ),

        const SizedBox(height: 12),

        // Tracking status
        _TrackingStatusChip(trackingState: trackingState),
      ],
    );
  }

  Widget _buildMainButton(ThemeData theme) {
    return GestureDetector(
      onTap: isScanning ? onStopScan : onStartScan,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOutCubic,
        width: isScanning ? 120 : 80,
        height: 80,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: isScanning
                ? [
                    theme.colorScheme.error,
                    theme.colorScheme.error.withValues(alpha: 0.8),
                  ]
                : [
                    theme.colorScheme.primary,
                    theme.colorScheme.primaryContainer,
                  ],
          ),
          boxShadow: [
            BoxShadow(
              color: (isScanning ? theme.colorScheme.error : theme.colorScheme.primary)
                  .withValues(alpha: 0.4),
              blurRadius: 20,
              spreadRadius: isScanning ? 5 : 0,
              offset: const Offset(0, 8),
            ),
          ],
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            // Pulse ring when scanning
            if (isScanning)
              _PulseRing(
                color: theme.colorScheme.error,
              ),

            // Icon
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 200),
              child: Icon(
                isScanning ? Icons.stop_rounded : Icons.play_arrow_rounded,
                key: ValueKey(isScanning),
                size: 32,
                color: isScanning ? Colors.white : theme.colorScheme.onPrimary,
              ),
            ),

            // Recording indicator
            if (isScanning)
              Positioned(
                top: 12,
                right: 12,
                child: _RecordingDot(),
              ),
          ],
        ),
      ),
    );
  }
}

class _PulseRing extends StatefulWidget {
  final Color color;

  const _PulseRing({required this.color});

  @override
  State<_PulseRing> createState() => _PulseRingState();
}

class _PulseRingState extends State<_PulseRing> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(seconds: 2),
      vsync: this,
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Container(
          width: double.infinity,
          height: double.infinity,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(
              color: widget.color.withValues(alpha: 1 - _controller.value),
              width: 2 * _controller.value,
            ),
          ),
        );
      },
    );
  }
}

class _RecordingDot extends StatefulWidget {
  @override
  State<_RecordingDot> createState() => _RecordingDotState();
}

class _RecordingDotState extends State<_RecordingDot> with SingleTickerProviderStateMixin {
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Opacity(
          opacity: _controller.value,
          child: Container(
            width: 10,
            height: 10,
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.red,
            ),
          ),
        );
      },
    );
  }
}

class _SecondaryControlButton extends StatelessWidget {
  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool enabled;
  final bool isActive;
  final bool showAsInfo;
  final String? tooltip;

  const _SecondaryControlButton({
    required this.icon,
    required this.label,
    this.onPressed,
    required this.enabled,
    this.isActive = false,
    this.showAsInfo = false,
    this.tooltip,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isEnabled = enabled && onPressed != null;

    return Tooltip(
      message: tooltip,
      child: GlassCard(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isEnabled ? onPressed : null,
            borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    icon,
                    size: 22,
                    color: _getIconColor(theme),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: theme.textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w600,
                      color: _getTextColor(theme),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Color _getIconColor(ThemeData theme) {
    if (!enabled || onPressed == null) {
      return theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4);
    }
    if (isActive) {
      return theme.colorScheme.primary;
    }
    if (showAsInfo) {
      return theme.colorScheme.onSurfaceVariant;
    }
    return theme.colorScheme.onSurface;
  }

  Color _getTextColor(ThemeData theme) {
    if (!enabled || onPressed == null) {
      return theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.4);
    }
    if (isActive) {
      return theme.colorScheme.primary;
    }
    return theme.colorScheme.onSurface;
  }
}

class _TrackingStatusChip extends StatelessWidget {
  final TrackingState trackingState;

  const _TrackingStatusChip({required this.trackingState});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    String label;
    IconData icon;
    Color color;

    switch (trackingState) {
      case TrackingState.initializing:
        label = 'Initializing...';
        icon = Icons.hourglass_empty_rounded;
        color = theme.colorScheme.tertiary;
        break;
      case TrackingState.limited:
        label = 'Limited Tracking';
        icon = Icons.signal_wifi_statusbar_connected_no_internet_4_rounded;
        color = theme.colorScheme.tertiary;
        break;
      case TrackingState.normal:
        label = 'Good Tracking';
        icon = Icons.signal_cellular_alt_rounded;
        color = theme.colorScheme.primary;
        break;
      case TrackingState.paused:
        label = 'Tracking Paused';
        icon = Icons.pause_circle_outline_rounded;
        color = theme.colorScheme.error;
        break;
    }

    return GlassCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: color),
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.labelMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}