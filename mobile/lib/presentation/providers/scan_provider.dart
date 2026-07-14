import 'dart:async';
import 'dart:math' as math;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roomverse_ai/core/services/ar/ar_service.dart';
import 'package:roomverse_ai/domain/entities/scan/scan_session.dart';

enum ScanStatus {
  idle,
  initializing,
  ready,
  scanning,
  processing,
  completed,
  error,
  cancelled,
}

enum TrackingState {
  initializing,
  limited,
  normal,
  paused,
}

class ScanState {
  final ScanStatus status;
  final TrackingState trackingState;
  final int framesCaptured;
  final int detectedPlanes;
  final int pointCount;
  final double scanProgress;
  final int elapsedSeconds;
  final bool isFlashOn;
  final bool canUndo;
  final String? errorMessage;
  final double processingProgress;
  final String? processingStage;
  final ScanSession? session;
  final ARFrame? lastFrame;

  const ScanState({
    this.status = ScanStatus.idle,
    this.trackingState = TrackingState.initializing,
    this.framesCaptured = 0,
    this.detectedPlanes = 0,
    this.pointCount = 0,
    this.scanProgress = 0.0,
    this.elapsedSeconds = 0,
    this.isFlashOn = false,
    this.canUndo = false,
    this.errorMessage,
    this.processingProgress = 0.0,
    this.processingStage,
    this.session,
    this.lastFrame,
  });

  ScanState copyWith({
    ScanStatus? status,
    TrackingState? trackingState,
    int? framesCaptured,
    int? detectedPlanes,
    int? pointCount,
    double? scanProgress,
    int? elapsedSeconds,
    bool? isFlashOn,
    bool? canUndo,
    String? errorMessage,
    double? processingProgress,
    String? processingStage,
    ScanSession? session,
    ARFrame? lastFrame,
  }) {
    return ScanState(
      status: status ?? this.status,
      trackingState: trackingState ?? this.trackingState,
      framesCaptured: framesCaptured ?? this.framesCaptured,
      detectedPlanes: detectedPlanes ?? this.detectedPlanes,
      pointCount: pointCount ?? this.pointCount,
      scanProgress: scanProgress ?? this.scanProgress,
      elapsedSeconds: elapsedSeconds ?? this.elapsedSeconds,
      isFlashOn: isFlashOn ?? this.isFlashOn,
      canUndo: canUndo ?? this.canUndo,
      errorMessage: errorMessage ?? this.errorMessage,
      processingProgress: processingProgress ?? this.processingProgress,
      processingStage: processingStage ?? this.processingStage,
      session: session ?? this.session,
      lastFrame: lastFrame ?? this.lastFrame,
    );
  }
}

class ScanNotifier extends StateNotifier<ScanState> {
  final ARService _arService;
  
  Timer? _elapsedTimer;
  Timer? _progressTimer;
  ScanSession? _currentSession;
  final List<ARFrame> _capturedFrames = [];
  final List<ARPlane> _detectedPlanes = [];
  int _pointCloudCount = 0;
  bool _isFlashOn = false;

  ScanNotifier(this._arService) : super(const ScanState());

  Future<void> initializeAR() async {
    state = state.copyWith(status: ScanStatus.initializing);
    
    try {
      await _arService.initialize(
        onPlaneDetected: _onPlaneDetected,
        onFrameUpdate: _onFrameUpdate,
        onTrackingStateChanged: _onTrackingStateChanged,
        onPointCloudUpdate: _onPointCloudUpdate,
      );
      
      state = state.copyWith(
        status: ScanStatus.ready,
        trackingState: TrackingState.normal,
      );
    } catch (e) {
      state = state.copyWith(
        status: ScanStatus.error,
        errorMessage: 'Failed to initialize AR: $e',
      );
    }
  }

  void _onTrackingStateChanged(TrackingState trackingState) {
    state = state.copyWith(trackingState: trackingState);
  }

  void _onPlaneDetected(ARPlane plane) {
    _detectedPlanes.add(plane);
    state = state.copyWith(detectedPlanes: _detectedPlanes.length);
  }

  void _onFrameUpdate(ARFrame frame) {
    if (state.status == ScanStatus.scanning) {
      _capturedFrames.add(frame);
      state = state.copyWith(
        framesCaptured: _capturedFrames.length,
        lastFrame: frame,
        canUndo: _capturedFrames.length > 1,
      );
    }
  }

  void _onPointCloudUpdate(int pointCount) {
    _pointCloudCount = pointCount;
    state = state.copyWith(pointCount: pointCount);
  }

  void startScan() {
    if (state.status != ScanStatus.ready && state.status != ScanStatus.scanning) return;
    
    _capturedFrames.clear();
    _detectedPlanes.clear();
    _pointCloudCount = 0;
    _currentSession = ScanSession(
      id: 'scan_${DateTime.now().millisecondsSinceEpoch}',
      startTime: DateTime.now(),
      roomType: RoomType.unknown,
    );

    state = state.copyWith(
      status: ScanStatus.scanning,
      framesCaptured: 0,
      detectedPlanes: 0,
      pointCount: 0,
      scanProgress: 0.0,
      elapsedSeconds: 0,
      canUndo: false,
      errorMessage: null,
      session: _currentSession,
    );

    _arService.startSession();
    _startTimers();
  }

  void _startTimers() {
    _elapsedTimer?.cancel();
    _elapsedTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted || state.status != ScanStatus.scanning) {
        timer.cancel();
        return;
      }
      final elapsed = state.elapsedSeconds + 1;
      final progress = math.min(elapsed / 300, 1.0); // 5 min max
      
      state = state.copyWith(
        elapsedSeconds: elapsed,
        scanProgress: progress,
      );

      if (elapsed >= 300) {
        stopScan();
      }
    });

    _progressTimer?.cancel();
    _progressTimer = Timer.periodic(const Duration(milliseconds: 100), (timer) {
      if (!mounted || state.status != ScanStatus.scanning) {
        timer.cancel();
        return;
      }
      // Smooth progress animation
      state = state.copyWith(
        scanProgress: math.min(
          state.scanProgress + 0.00033,
          1.0,
        ),
      );
    });
  }

  void stopScan() {
    if (state.status != ScanStatus.scanning) return;
    
    _elapsedTimer?.cancel();
    _progressTimer?.cancel();
    _arService.stopSession();
    
    if (_capturedFrames.length < 30) {
      state = state.copyWith(
        status: ScanStatus.error,
        errorMessage: 'Not enough frames captured. Please scan longer.',
      );
      return;
    }

    _processScan();
  }

  void cancelScan() {
    _elapsedTimer?.cancel();
    _progressTimer?.cancel();
    _arService.stopSession();
    _capturedFrames.clear();
    _detectedPlanes.clear();
    _pointCloudCount = 0;
    _currentSession = null;

    state = state.copyWith(
      status: ScanStatus.cancelled,
      framesCaptured: 0,
      detectedPlanes: 0,
      pointCount: 0,
      scanProgress: 0.0,
      elapsedSeconds: 0,
      canUndo: false,
      session: null,
      lastFrame: null,
    );
  }

  void retry() {
    cancelScan();
    initializeAR();
  }

  Future<void> _processScan() async {
    state = state.copyWith(
      status: ScanStatus.processing,
      processingProgress: 0.0,
      processingStage: 'Preparing frames...',
    );

    final stages = [
      (0.1, 'Aligning frames...'),
      (0.3, 'Building point cloud...'),
      (0.5, 'Reconstructing mesh...'),
      (0.7, 'Generating textures...'),
      (0.85, 'Detecting objects...'),
      (0.95, 'Optimizing model...'),
      (1.0, 'Finalizing...'),
    ];

    for (final (progress, stage) in stages) {
      if (!mounted) return;
      state = state.copyWith(
        processingProgress: progress,
        processingStage: stage,
      );
      await Future.delayed(const Duration(milliseconds: 800));
      
      // Simulate actual processing
      if (progress == 0.3) {
        await _buildPointCloud();
      } else if (progress == 0.5) {
        await _reconstructMesh();
      } else if (progress == 0.7) {
        await _generateTextures();
      } else if (progress == 0.85) {
        await _detectObjects();
      }
    }

    if (!mounted) return;
    
    _currentSession = _currentSession!.copyWith(
      endTime: DateTime.now(),
      frameCount: _capturedFrames.length,
      planeCount: _detectedPlanes.length,
      pointCount: _pointCloudCount,
      status: ScanSessionStatus.completed,
    );

    state = state.copyWith(
      status: ScanStatus.completed,
      processingProgress: 1.0,
      processingStage: 'Complete',
      session: _currentSession,
    );
  }

  Future<void> _buildPointCloud() async {
    // Simulate point cloud fusion
    await Future.delayed(const Duration(milliseconds: 500));
  }

  Future<void> _reconstructMesh() async {
    // Simulate mesh reconstruction (TSDF/Gaussian Splatting)
    await Future.delayed(const Duration(milliseconds: 800));
  }

  Future<void> _generateTextures() async {
    // Simulate texture generation
    await Future.delayed(const Duration(milliseconds: 600));
  }

  Future<void> _detectObjects() async {
    // Simulate object detection (YOLO + SAM)
    await Future.delayed(const Duration(milliseconds: 700));
  }

  void cancelProcessing() {
    _elapsedTimer?.cancel();
    _progressTimer?.cancel();
    
    state = state.copyWith(
      status: ScanStatus.cancelled,
      processingProgress: 0.0,
      processingStage: null,
    );
  }

  void undoLastCapture() {
    if (_capturedFrames.isNotEmpty && state.status == ScanStatus.scanning) {
      _capturedFrames.removeLast();
      state = state.copyWith(
        framesCaptured: _capturedFrames.length,
        canUndo: _capturedFrames.length > 1,
      );
    }
  }

  void toggleFlash() {
    _isFlashOn = !_isFlashOn;
    _arService.setFlashEnabled(_isFlashOn);
    state = state.copyWith(isFlashOn: _isFlashOn);
  }

  void onPlaneDetected(ARPlane plane) {
    _onPlaneDetected(plane);
  }

  void onFrameCaptured(ARFrame frame) {
    if (state.status == ScanStatus.scanning) {
      _capturedFrames.add(frame);
      state = state.copyWith(
        framesCaptured: _capturedFrames.length,
        lastFrame: frame,
        canUndo: _capturedFrames.length > 1,
      );
    }
  }

  @override
  void dispose() {
    _elapsedTimer?.cancel();
    _progressTimer?.cancel();
    _arService.dispose();
    super.dispose();
  }
}

final scanProvider = StateNotifierProvider<ScanNotifier, ScanState>((ref) {
  final arService = ref.watch(arServiceProvider);
  return ScanNotifier(arService);
});

final arServiceProvider = Provider<ARService>((ref) => ARService());