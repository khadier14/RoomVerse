import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:roomverse_ai/core/constants/app_constants.dart';
import 'package:roomverse_ai/core/theme/app_theme.dart';
import 'package:roomverse_ai/presentation/providers/scan_provider.dart';
import 'package:roomverse_ai/presentation/widgets/scan/ar_view_widget.dart';
import 'package:roomverse_ai/presentation/widgets/scan/scan_controls.dart';
import 'package:roomverse_ai/presentation/widgets/scan/scan_progress_indicator.dart';
import 'package:roomverse_ai/presentation/widgets/scan/scan_instructions.dart';
import 'package:roomverse_ai/presentation/widgets/common/glass_card.dart';

class ScanRoomScreen extends ConsumerStatefulWidget {
  const ScanRoomScreen({super.key});

  @override
  ConsumerState<ScanRoomScreen> createState() => _ScanRoomScreenState();
}

class _ScanRoomScreenState extends ConsumerState<ScanRoomScreen>
    with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late AnimationController _instructionController;
  late Animation<double> _pulseAnimation;
  late Animation<Offset> _instructionAnimation;
  
  Timer? _instructionTimer;
  int _currentInstructionIndex = 0;
  bool _permissionsGranted = false;
  bool _showInstructions = true;

  final List<ScanInstruction> _instructions = [
    ScanInstruction(
      title: 'Find a well-lit area',
      description: 'Good lighting helps detect surfaces accurately',
      icon: Icons.wb_sunny_outlined,
      duration: const Duration(seconds: 4),
    ),
    ScanInstruction(
      title: 'Point at the floor',
      description: 'Slowly move your phone to find the floor plane',
      icon: Icons.arrow_downward,
      duration: const Duration(seconds: 5),
    ),
    ScanInstruction(
      title: 'Walk around the room',
      description: 'Capture all walls, corners, and features',
      icon: Icons.directions_walk,
      duration: const Duration(seconds: 6),
    ),
    ScanInstruction(
      title: 'Include ceiling & details',
      description: 'Tilt up for ceiling, get close to windows/doors',
      icon: Icons.zoom_in,
      duration: const Duration(seconds: 5),
    ),
  ];

  @override
  void initState() {
    super.initState();
    _initializeAnimations();
    _checkPermissions();
    _startInstructionCycle();
  }

  void _initializeAnimations() {
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 1500),
      vsync: this,
    )..repeat(reverse: true);

    _pulseAnimation = Tween<double>(begin: 0.8, end: 1.2).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut),
    );

    _instructionController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );

    _instructionAnimation = Tween<Offset>(
      begin: const Offset(0, 1),
      end: Offset.zero,
    ).animate(CurvedAnimation(
      parent: _instructionController,
      curve: Curves.easeOutCubic,
    ));

    _instructionController.forward();
  }

  Future<void> _checkPermissions() async {
    final cameraStatus = await Permission.camera.status;
    final sensorsStatus = await Permission.sensors.status;
    
    if (cameraStatus.isGranted && sensorsStatus.isGranted) {
      setState(() => _permissionsGranted = true);
      ref.read(scanProvider.notifier).initializeAR();
    } else {
      final results = await [
        Permission.camera,
        Permission.sensors,
      ].request();
      
      setState(() {
        _permissionsGranted = results[Permission.camera]!.isGranted &&
                              results[Permission.sensors]!.isGranted;
      });
      
      if (_permissionsGranted) {
        ref.read(scanProvider.notifier).initializeAR();
      }
    }
  }

  void _startInstructionCycle() {
    _instructionTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_showInstructions && _currentInstructionIndex < _instructions.length - 1) {
        _transitionToNextInstruction();
      }
    });
  }

  void _transitionToNextInstruction() {
    _instructionController.reverse().then((_) {
      if (!mounted) return;
      setState(() {
        _currentInstructionIndex = math.min(
          _currentInstructionIndex + 1,
          _instructions.length - 1,
        );
      });
      _instructionController.forward();
    });
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _instructionController.dispose();
    _instructionTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scanState = ref.watch(scanProvider);
    final theme = Theme.of(context);
    final isScanning = scanState.status == ScanStatus.scanning;
    final isProcessing = scanState.status == ScanStatus.processing;
    final hasError = scanState.status == ScanStatus.error;

    return PopScope(
      canPop: !isScanning && !isProcessing,
      onPopInvoked: (didPop) {
        if (!didPop && (isScanning || isProcessing)) {
          _showStopConfirmation();
        }
      },
      child: Scaffold(
        extendBodyBehindAppBar: true,
        appBar: _buildAppBar(theme, isScanning, isProcessing),
        body: Stack(
          children: [
            // AR View
            if (_permissionsGranted && !hasError)
              ARViewWidget(
                onPlaneDetected: (plane) => ref.read(scanProvider.notifier).onPlaneDetected(plane),
                onFrameCaptured: (frame) => ref.read(scanProvider.notifier).onFrameCaptured(frame),
                trackingState: scanState.trackingState,
              )
            else
              _buildPermissionView(theme),

            // Top Instructions
            if (_showInstructions && !isProcessing)
              _buildInstructionOverlay(theme),

            // Bottom Controls
            if (!isProcessing)
              _buildBottomControls(theme, scanState, isScanning),

            // Scan Progress Ring
            if (isScanning)
              _buildProgressRing(theme, scanState),

            // Stats Overlay
            if (isScanning)
              _buildStatsOverlay(theme, scanState),

            // Error Overlay
            if (hasError)
              _buildErrorOverlay(theme, scanState.errorMessage),

            // Processing Overlay
            if (isProcessing)
              ProcessingScreen(
                progress: scanState.processingProgress,
                stage: scanState.processingStage,
                onCancel: () => ref.read(scanProvider.notifier).cancelProcessing(),
              ),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar(
    ThemeData theme,
    bool isScanning,
    bool isProcessing,
  ) {
    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      surfaceTintColor: Colors.transparent,
      leading: IconButton(
        icon: const Icon(Icons.close_rounded),
        onPressed: isScanning || isProcessing
            ? _showStopConfirmation
            : () => context.pop(),
        tooltip: 'Exit Scan',
      ),
      title: Text(
        isScanning ? 'Scanning Room' : isProcessing ? 'Processing' : 'Room Scan',
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurface,
        ),
      ),
      centerTitle: true,
      actions: [
        if (isScanning)
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(AppTheme.borderRadiusCircular),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.videocam_rounded,
                      size: 16,
                      color: theme.colorScheme.onPrimaryContainer,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      _formatDuration(scanState.elapsedSeconds),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.onPrimaryContainer,
                        fontWeight: FontWeight.w600,
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPermissionView(ThemeData theme) {
    return Container(
      color: theme.colorScheme.surface,
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.camera_alt_outlined,
                size: 80,
                color: theme.colorScheme.onSurfaceVariant,
              ),
              const SizedBox(height: 24),
              Text(
                'Camera Permission Required',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                'RoomVerse needs camera access to scan your room and create a 3D model.',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 32),
              FilledButton.icon(
                icon: const Icon(Icons.settings_outlined),
                label: const Text('Open Settings'),
                onPressed: () => openAppSettings(),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 16),
                ),
              ),
              const SizedBox(height: 16),
              TextButton(
                onPressed: _checkPermissions,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInstructionOverlay(ThemeData theme) {
    final instruction = _instructions[_currentInstructionIndex];
    
    return SlideTransition(
      position: _instructionAnimation,
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 100, 24, 0),
          child: GlassCard(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(AppTheme.borderRadiusMedium),
                  ),
                  child: Icon(
                    instruction.icon,
                    color: theme.colorScheme.onPrimaryContainer,
                    size: 28,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        instruction.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        instruction.description,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.close_rounded,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () {
                    setState(() => _showInstructions = false);
                    _instructionTimer?.cancel();
                  },
                  tooltip: 'Dismiss',
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildBottomControls(
    ThemeData theme,
    ScanState scanState,
    bool isScanning,
  ) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
        child: ScanControls(
          isScanning: isScanning,
          trackingState: scanState.trackingState,
          framesCaptured: scanState.framesCaptured,
          onStartScan: () => ref.read(scanProvider.notifier).startScan(),
          onStopScan: () => ref.read(scanProvider.notifier).stopScan(),
          onUndo: scanState.canUndo
              ? () => ref.read(scanProvider.notifier).undoLastCapture()
              : null,
          onFlashToggle: () => ref.read(scanProvider.notifier).toggleFlash(),
          isFlashOn: scanState.isFlashOn,
        ),
      ),
    );
  }

  Widget _buildProgressRing(ThemeData theme, ScanState scanState) {
    return SafeArea(
      child: Align(
        alignment: Alignment.topCenter,
        child: Padding(
          padding: const EdgeInsets.only(top: 100),
          child: ScanProgressIndicator(
            progress: scanState.scanProgress,
            maxDuration: AppConstants.maxScanDurationSeconds,
            elapsedSeconds: scanState.elapsedSeconds,
            onTimeWarning: (secondsLeft) {
              if (secondsLeft == 30) {
                _showTimeWarning(secondsLeft);
              }
            },
          ),
        ),
      ),
    );
  }

  Widget _buildStatsOverlay(ThemeData theme, ScanState scanState) {
    return SafeArea(
      child: Align(
        alignment: Alignment.bottomLeft,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 120),
          child: GlassCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _StatChip(
                  icon: Icons.photo_camera_outlined,
                  label: 'Frames',
                  value: scanState.framesCaptured.toString(),
                  color: theme.colorScheme.primary,
                ),
                const SizedBox(width: 12),
                _StatChip(
                  icon: Icons.grid_on_outlined,
                  label: 'Planes',
                  value: scanState.detectedPlanes.toString(),
                  color: theme.colorScheme.tertiary,
                ),
                const SizedBox(width: 12),
                _StatChip(
                  icon: Icons.points_outlined,
                  label: 'Points',
                  value: _formatNumber(scanState.pointCount),
                  color: theme.colorScheme.secondary,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildErrorOverlay(ThemeData theme, String? message) {
    return Container(
      color: theme.colorScheme.surface.withValues(alpha: 0.95),
      child: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.error_outline_rounded,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text(
                'Scan Failed',
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                  color: theme.colorScheme.error,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                message ?? 'An unknown error occurred',
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton.icon(
                    icon: const Icon(Icons.refresh_rounded),
                    label: const Text('Retry'),
                    onPressed: () => ref.read(scanProvider.notifier).retry(),
                  ),
                  const SizedBox(width: 12),
                  FilledButton.icon(
                    icon: const Icon(Icons.home_rounded),
                    label: const Text('Exit'),
                    onPressed: () => context.pop(),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _showStopConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Stop Scanning?'),
        content: const Text(
          'Your current scan progress will be lost. Are you sure you want to exit?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Continue Scanning'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.pop(context);
              ref.read(scanProvider.notifier).cancelScan();
              context.pop();
            },
            child: const Text('Exit'),
          ),
        ],
      ),
    );
  }

  void _showTimeWarning(int secondsLeft) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('$secondsLeft seconds remaining'),
        duration: Duration(seconds: secondsLeft),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String _formatDuration(int seconds) {
    final minutes = seconds ~/ 60;
    final remainingSeconds = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${remainingSeconds.toString().padLeft(2, '0')}';
  }

  String _formatNumber(int number) {
    if (number >= 1000000) {
      return '${(number / 1000000).toStringAsFixed(1)}M';
    } else if (number >= 1000) {
      return '${(number / 1000).toStringAsFixed(1)}K';
    }
    return number.toString();
  }
}

class _StatChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatChip({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(
              value,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w600,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class ScanInstruction {
  final String title;
  final String description;
  final IconData icon;
  final Duration duration;

  const ScanInstruction({
    required this.title,
    required this.description,
    required this.icon,
    required this.duration,
  });
}