import 'package:equatable/equatable.dart';

enum ScanSessionStatus {
  pending,
  scanning,
  processing,
  completed,
  failed,
}

class ScanSession extends Equatable {
  final String id;
  final DateTime startTime;
  final DateTime? endTime;
  final ScanSessionStatus status;
  final int frameCount;
  final int planeCount;
  final String? roomId;
  final String? errorMessage;
  final Map<String, dynamic> deviceInfo;

  const ScanSession({
    required this.id,
    required this.startTime,
    this.endTime,
    this.status = ScanSessionStatus.pending,
    this.frameCount = 0,
    this.planeCount = 0,
    this.roomId,
    this.errorMessage,
    this.deviceInfo = const {},
  });

  ScanSession copyWith({
    String? id,
    DateTime? startTime,
    DateTime? endTime,
    ScanSessionStatus? status,
    int? frameCount,
    int? planeCount,
    String? roomId,
    String? errorMessage,
    Map<String, dynamic>? deviceInfo,
  }) {
    return ScanSession(
      id: id ?? this.id,
      startTime: startTime ?? this.startTime,
      endTime: endTime ?? this.endTime,
      status: status ?? this.status,
      frameCount: frameCount ?? this.frameCount,
      planeCount: planeCount ?? this.planeCount,
      roomId: roomId ?? this.roomId,
      errorMessage: errorMessage ?? this.errorMessage,
      deviceInfo: deviceInfo ?? this.deviceInfo,
    );
  }

  Duration? get duration {
    if (endTime == null) return null;
    return endTime!.difference(startTime);
  }

  @override
  List<Object?> get props => [
        id,
        startTime,
        endTime,
        status,
        frameCount,
        planeCount,
        roomId,
        errorMessage,
        deviceInfo,
      ];
}

class ARFrame extends Equatable {
  final String id;
  final DateTime timestamp;
  final Uint8List? colorImage;
  final Float32List? depthMap;
  final Float32List? confidenceMap;
  final Matrix4? cameraTransform;
  final CameraIntrinsics? intrinsics;
  final List<Vector3>? pointCloud;
  final LightEstimate? lightEstimate;

  const ARFrame({
    required this.id,
    required this.timestamp,
    this.colorImage,
    this.depthMap,
    this.confidenceMap,
    this.cameraTransform,
    this.intrinsics,
    this.pointCloud,
    this.lightEstimate,
  });

  @override
  List<Object?> get props => [
        id,
        timestamp,
        colorImage,
        depthMap,
        confidenceMap,
        cameraTransform,
        intrinsics,
        pointCloud,
        lightEstimate,
      ];
}

class ARPlane extends Equatable {
  final String id;
  final PlaneType type;
  final Vector3 center;
  final Vector3 normal;
  final Vector2 extent;
  final Matrix4 transform;
  final List<Vector3> boundaryPolygon;
  final PlaneClassification classification;
  final double confidence;

  const ARPlane({
    required this.id,
    required this.type,
    required this.center,
    required this.normal,
    required this.extent,
    required this.transform,
    required this.boundaryPolygon,
    required this.classification,
    required this.confidence,
  });

  double get area => extent.x * extent.y;

  @override
  List<Object?> get props => [
        id,
        type,
        center,
        normal,
        extent,
        transform,
        boundaryPolygon,
        classification,
        confidence,
      ];
}

enum PlaneType {
  horizontalUpward,
  horizontalDownward,
  vertical,
}

enum PlaneClassification {
  none,
  wall,
  floor,
  ceiling,
  table,
  seat,
  face,
}

class CameraIntrinsics extends Equatable {
  final double focalLengthX;
  final double focalLengthY;
  final double principalPointX;
  final double principalPointY;
  final int imageWidth;
  final int imageHeight;

  const CameraIntrinsics({
    required this.focalLengthX,
    required this.focalLengthY,
    required this.principalPointX,
    required this.principalPointY,
    required this.imageWidth,
    required this.imageHeight,
  });

  @override
  List<Object?> get props => [
        focalLengthX,
        focalLengthY,
        principalPointX,
        principalPointY,
        imageWidth,
        imageHeight,
      ];
}

class LightEstimate extends Equatable {
  final double ambientIntensity;
  final double ambientColorTemperature;
  final Vector3? sphericalHarmonics;
  final Vector3? primaryLightDirection;
  final double? primaryLightIntensity;

  const LightEstimate({
    required this.ambientIntensity,
    required this.ambientColorTemperature,
    this.sphericalHarmonics,
    this.primaryLightDirection,
    this.primaryLightIntensity,
  });

  @override
  List<Object?> get props => [
        ambientIntensity,
        ambientColorTemperature,
        sphericalHarmonics,
        primaryLightDirection,
        primaryLightIntensity,
      ];
}

enum TrackingState {
  limited,
  normal,
  excessive,
}

// Math classes (simplified - in production use vector_math_64)
class Vector3 extends Equatable {
  final double x, y, z;
  
  const Vector3(this.x, this.y, this.z);
  
  Vector3 operator +(Vector3 other) => Vector3(x + other.x, y + other.y, z + other.z);
  Vector3 operator -(Vector3 other) => Vector3(x - other.x, y - other.y, z - other.z);
  Vector3 operator *(double scalar) => Vector3(x * scalar, y * scalar, z * scalar);
  
  double get length => sqrt(x * x + y * y + z * z);
  Vector3 get normalized => this * (1 / length);
  
  @override
  List<Object?> get props => [x, y, z];
}

class Vector2 extends Equatable {
  final double x, y;
  
  const Vector2(this.x, this.y);
  
  @override
  List<Object?> get props => [x, y];
}

class Matrix4 extends Equatable {
  final List<double> values;
  
  const Matrix4(this.values);
  
  factory Matrix4.identity() => Matrix4([
    1, 0, 0, 0,
    0, 1, 0, 0,
    0, 0, 1, 0,
    0, 0, 0, 1,
  ]);
  
  @override
  List<Object?> get props => [values];
}

double sqrt(double value) => math.sqrt(value);