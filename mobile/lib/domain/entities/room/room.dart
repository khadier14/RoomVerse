import 'package:equatable/equatable.dart';
import 'package:roomverse_ai/domain/entities/scan/scan_session.dart';

enum RoomType {
  unknown,
  livingRoom,
  bedroom,
  kitchen,
  bathroom,
  diningRoom,
  office,
  gamingRoom,
  kidsRoom,
  balcony,
  hallway,
  entryway,
  laundry,
  garage,
  basement,
  attic,
}

class Room extends Equatable {
  final String id;
  final String userId;
  final String name;
  final RoomType roomType;
  final double width;
  final double length;
  final double height;
  final double area;
  final double volume;
  
  // 3D Assets
  final String? meshUrl;
  final String? textureUrl;
  final String? pointCloudUrl;
  final String? floorPlanUrl;
  final String? glbUrl;
  final String? usdzUrl;
  final String? objUrl;
  
  // Scan data
  final ScanSession? scanSession;
  final Map<String, dynamic>? scanData;
  final List<DetectedObject> detectedObjects;
  final List<Wall> walls;
  final List<Window> windows;
  final List<Door> doors;
  final Floor? floor;
  final Ceiling? ceiling;
  final LightingConditions? lightingConditions;
  
  // Quality metrics
  final int scanDurationSeconds;
  final double? scanQualityScore;
  final String? deviceType;
  final bool hasLidar;
  final bool isProcessed;
  final String processingStatus;
  final String? processingError;
  
  // Metadata
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? deletedAt;
  final bool isPublic;
  final bool isFavorite;
  final Map<String, dynamic> metadata;

  const Room({
    required this.id,
    required this.userId,
    required this.name,
    required this.roomType,
    required this.width,
    required this.length,
    required this.height,
    required this.area,
    required this.volume,
    this.meshUrl,
    this.textureUrl,
    this.pointCloudUrl,
    this.floorPlanUrl,
    this.glbUrl,
    this.usdzUrl,
    this.objUrl,
    this.scanSession,
    this.scanData,
    this.detectedObjects = const [],
    this.walls = const [],
    this.windows = const [],
    this.doors = const [],
    this.floor,
    this.ceiling,
    this.lightingConditions,
    this.scanDurationSeconds = 0,
    this.scanQualityScore,
    this.deviceType,
    this.hasLidar = false,
    this.isProcessed = false,
    this.processingStatus = 'pending',
    this.processingError,
    required this.createdAt,
    required this.updatedAt,
    this.deletedAt,
    this.isPublic = false,
    this.isFavorite = false,
    this.metadata = const {},
  });

  Room copyWith({
    String? id,
    String? userId,
    String? name,
    RoomType? roomType,
    double? width,
    double? length,
    double? height,
    double? area,
    double? volume,
    String? meshUrl,
    String? textureUrl,
    String? pointCloudUrl,
    String? floorPlanUrl,
    String? glbUrl,
    String? usdzUrl,
    String? objUrl,
    ScanSession? scanSession,
    Map<String, dynamic>? scanData,
    List<DetectedObject>? detectedObjects,
    List<Wall>? walls,
    List<Window>? windows,
    List<Door>? doors,
    Floor? floor,
    Ceiling? ceiling,
    LightingConditions? lightingConditions,
    int? scanDurationSeconds,
    double? scanQualityScore,
    String? deviceType,
    bool? hasLidar,
    bool? isProcessed,
    String? processingStatus,
    String? processingError,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? deletedAt,
    bool? isPublic,
    bool? isFavorite,
    Map<String, dynamic>? metadata,
  }) {
    return Room(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      roomType: roomType ?? this.roomType,
      width: width ?? this.width,
      length: length ?? this.length,
      height: height ?? this.height,
      area: area ?? this.area,
      volume: volume ?? this.volume,
      meshUrl: meshUrl ?? this.meshUrl,
      textureUrl: textureUrl ?? this.textureUrl,
      pointCloudUrl: pointCloudUrl ?? this.pointCloudUrl,
      floorPlanUrl: floorPlanUrl ?? this.floorPlanUrl,
      glbUrl: glbUrl ?? this.glbUrl,
      usdzUrl: usdzUrl ?? this.usdzUrl,
      objUrl: objUrl ?? this.objUrl,
      scanSession: scanSession ?? this.scanSession,
      scanData: scanData ?? this.scanData,
      detectedObjects: detectedObjects ?? this.detectedObjects,
      walls: walls ?? this.walls,
      windows: windows ?? this.windows,
      doors: doors ?? this.doors,
      floor: floor ?? this.floor,
      ceiling: ceiling ?? this.ceiling,
      lightingConditions: lightingConditions ?? this.lightingConditions,
      scanDurationSeconds: scanDurationSeconds ?? this.scanDurationSeconds,
      scanQualityScore: scanQualityScore ?? this.scanQualityScore,
      deviceType: deviceType ?? this.deviceType,
      hasLidar: hasLidar ?? this.hasLidar,
      isProcessed: isProcessed ?? this.isProcessed,
      processingStatus: processingStatus ?? this.processingStatus,
      processingError: processingError ?? this.processingError,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      deletedAt: deletedAt ?? this.deletedAt,
      isPublic: isPublic ?? this.isPublic,
      isFavorite: isFavorite ?? this.isFavorite,
      metadata: metadata ?? this.metadata,
    );
  }

  @override
  List<Object?> get props => [
        id,
        userId,
        name,
        roomType,
        width,
        length,
        height,
        area,
        volume,
        meshUrl,
        textureUrl,
        pointCloudUrl,
        floorPlanUrl,
        glbUrl,
        usdzUrl,
        objUrl,
        scanSession,
        scanData,
        detectedObjects,
        walls,
        windows,
        doors,
        floor,
        ceiling,
        lightingConditions,
        scanDurationSeconds,
        scanQualityScore,
        deviceType,
        hasLidar,
        isProcessed,
        processingStatus,
        processingError,
        createdAt,
        updatedAt,
        deletedAt,
        isPublic,
        isFavorite,
        metadata,
      ];
}

class DetectedObject extends Equatable {
  final String id;
  final String label;
  final ObjectCategory category;
  final double confidence;
  final BoundingBox3D boundingBox;
  final Map<String, dynamic> attributes;

  const DetectedObject({
    required this.id,
    required this.label,
    required this.category,
    required this.confidence,
    required this.boundingBox,
    this.attributes = const {},
  });

  @override
  List<Object?> get props => [id, label, category, confidence, boundingBox, attributes];
}

enum ObjectCategory {
  furniture,
  decor,
  appliance,
  architecture,
  unknown,
}

class BoundingBox3D extends Equatable {
  final Vector3 center;
  final Vector3 dimensions;
  final Vector3 rotation;

  const BoundingBox3D({
    required this.center,
    required this.dimensions,
    required this.rotation,
  });

  @override
  List<Object?> get props => [center, dimensions, rotation];
}

class Wall extends Equatable {
  final String id;
  final Vector3 start;
  final Vector3 end;
  final double height;
  final double thickness;
  final WallType type;
  final List<Opening> openings;

  const Wall({
    required this.id,
    required this.start,
    required this.end,
    required this.height,
    required this.thickness,
    required this.type,
    this.openings = const [],
  });

  double get length => (end - start).length;

  @override
  List<Object?> get props => [id, start, end, height, thickness, type, openings];
}

enum WallType {
  exterior,
  interior,
  partition,
  curved,
}

class Opening extends Equatable {
  final String id;
  final OpeningType type;
  final Vector3 position;
  final Vector3 dimensions;
  final String? label;

  const Opening({
    required this.id,
    required this.type,
    required this.position,
    required this.dimensions,
    this.label,
  });

  @override
  List<Object?> get props => [id, type, position, dimensions, label];
}

enum OpeningType {
  door,
  window,
  archway,
}

class Window extends Equatable {
  final String id;
  final Vector3 position;
  final Vector3 dimensions;
  final WindowType type;
  final int wallId;

  const Window({
    required this.id,
    required this.position,
    required this.dimensions,
    required this.type,
    required this.wallId,
  });

  @override
  List<Object?> get props => [id, position, dimensions, type, wallId];
}

enum WindowType {
  single,
  double,
  sliding,
  casement,
  bay,
  skylight,
}

class Door extends Equatable {
  final String id;
  final Vector3 position;
  final Vector3 dimensions;
  final DoorType type;
  final int wallId;
  final double swingAngle;

  const Door({
    required this.id,
    required this.position,
    required this.dimensions,
    required this.type,
    required this.wallId,
    this.swingAngle = 90,
  });

  @override
  List<Object?> get props => [id, position, dimensions, type, wallId, swingAngle];
}

enum DoorType {
  hinged,
  sliding,
  pocket,
  folding,
  french,
}

class Floor extends Equatable {
  final String material;
  final String textureUrl;
  final Vector3 normal;
  final List<Vector3> boundary;

  const Floor({
    required this.material,
    required this.textureUrl,
    required this.normal,
    required this.boundary,
  });

  @override
  List<Object?> get props => [material, textureUrl, normal, boundary];
}

class Ceiling extends Equatable {
  final String material;
  final String textureUrl;
  final double height;
  final List<Vector3> boundary;

  const Ceiling({
    required this.material,
    required this.textureUrl,
    required this.height,
    required this.boundary,
  });

  @override
  List<Object?> get props => [material, textureUrl, height, boundary];
}

class LightingConditions extends Equatable {
  final double ambientIntensity;
  final double colorTemperature;
  final Vector3? primaryDirection;
  final double primaryIntensity;
  final List<Vector3>? sphericalHarmonics;

  const LightingConditions({
    required this.ambientIntensity,
    required this.colorTemperature,
    this.primaryDirection,
    this.primaryIntensity = 0,
    this.sphericalHarmonics,
  });

  @override
  List<Object?> get props => [
        ambientIntensity,
        colorTemperature,
        primaryDirection,
        primaryIntensity,
        sphericalHarmonics,
      ];
}

// Simple vector math
class Vector3 {
  final double x, y, z;

  const Vector3(this.x, this.y, this.z);

  Vector3 operator -(Vector3 other) => Vector3(x - other.x, y - other.y, z - other.z);
  Vector3 operator +(Vector3 other) => Vector3(x + other.x, y + other.y, z + other.z);
  Vector3 operator *(double scalar) => Vector3(x * scalar, y * scalar, z * scalar);

  double get length => math.sqrt(x * x + y * y + z * z);

  @override
  bool operator ==(Object other) =>
      other is Vector3 && other.x == x && other.y == y && other.z == z;

  @override
  int get hashCode => Object.hash(x, y, z);
}

import 'dart:math' as math;