import 'package:flutter/material.dart';
import 'package:roomverse_ai/domain/entities/room/room.dart';

enum ViewMode {
  perspective,
  topDown,
  crossSection,
  ar,
}

class Room3DView extends StatefulWidget {
  final Room room;
  final Function(ViewMode) onViewChanged;
  final ViewMode initialView;

  const Room3DView({
    super.key,
    required this.room,
    required this.onViewChanged,
    this.initialView = ViewMode.perspective,
  });

  @override
  State<Room3DView> createState() => _Room3DViewState();
}

class _Room3DViewState extends State<Room3DView> {
  ViewMode _currentView;
  double _rotationX = 0;
  double _rotationY = 0;
  double _zoom = 1.0;
  Offset _panOffset = Offset.zero;

  _Room3DViewState() : _currentView = ViewMode.perspective;

  @override
  void initState() {
    super.initState();
    _currentView = widget.initialView;
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onScaleStart: _onScaleStart,
      onScaleUpdate: _onScaleUpdate,
      onPanUpdate: _onPanUpdate,
      onDoubleTap: _onDoubleTap,
      child: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.1),
              Theme.of(context).colorScheme.surface,
            ],
          ),
        ),
        child: CustomPaint(
          painter: _Room3DPainter(
            room: widget.room,
            viewMode: _currentView,
            rotationX: _rotationX,
            rotationY: _rotationY,
            zoom: _zoom,
            panOffset: _panOffset,
          ),
        ),
      ),
    );
  }

  void _onScaleStart(ScaleStartDetails details) {}

  void _onScaleUpdate(ScaleUpdateDetails details) {
    setState(() {
      if (details.scale != 1.0) {
        _zoom = (_zoom * details.scale).clamp(0.5, 5.0);
      }
      if (details.rotation != 0) {
        _rotationZ += details.rotation;
      }
    });
  }

  double _rotationZ = 0;

  void _onPanUpdate(DragUpdateDetails details) {
    if (_currentView == ViewMode.topDown) {
      setState(() {
        _panOffset += details.delta / _zoom;
      });
    } else {
      setState(() {
        _rotationY += details.delta.dx * 0.01;
        _rotationX -= details.delta.dy * 0.01;
        _rotationX = _rotationX.clamp(-1.5, 1.5);
      });
    }
  }

  void _onDoubleTap() {
    setState(() {
      _zoom = 1.0;
      _rotationX = 0;
      _rotationY = 0;
      _panOffset = Offset.zero;
    });
  }
}

class _Room3DPainter extends CustomPainter {
  final Room room;
  final ViewMode viewMode;
  final double rotationX;
  final double rotationY;
  final double zoom;
  final Offset panOffset;

  _Room3DPainter({
    required this.room,
    required this.viewMode,
    required this.rotationX,
    required this.rotationY,
    required this.zoom,
    required this.panOffset,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2 + panOffset.dx, size.height / 2 + panOffset.dy);
    final scale = math.min(size.width, size.height) * 0.35 * zoom;

    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2 / zoom
      ..color = Theme.of(context).colorScheme.primary;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.2);

    switch (viewMode) {
      case ViewMode.perspective:
        _drawPerspectiveView(canvas, center, scale, paint, fillPaint);
        break;
      case ViewMode.topDown:
        _drawTopDownView(canvas, center, scale, paint, fillPaint);
        break;
      case ViewMode.crossSection:
        _drawCrossSection(canvas, center, scale, paint, fillPaint);
        break;
      case ViewMode.ar:
        _drawARView(canvas, center, scale, paint, fillPaint);
        break;
    }
  }

  void _drawPerspectiveView(
    Canvas canvas,
    Offset center,
    double scale,
    Paint paint,
    Paint fillPaint,
  ) {
    // Simple isometric room projection
    final cos30 = math.cos(math.pi / 6);
    final sin30 = math.sin(math.pi / 6);
    final cos45 = math.cos(math.pi / 4);
    final sin45 = math.sin(math.pi / 4);

    // Apply rotation
    final rotX = rotationX;
    final rotY = rotationY;

    // Room dimensions in world units
    final w = room.width;
    final l = room.length;
    final h = room.height;

    // Project 3D corners to 2D
    final corners = _projectRoomCorners(w, l, h, center, scale);

    // Draw floor
    final floorPath = Path()
      ..moveTo(corners[0].dx, corners[0].dy)
      ..lineTo(corners[1].dx, corners[1].dy)
      ..lineTo(corners[2].dx, corners[2].dy)
      ..lineTo(corners[3].dx, corners[3].dy)
      ..close();
    canvas.drawPath(floorPath, fillPaint);
    canvas.drawPath(floorPath, paint);

    // Draw walls
    for (int i = 0; i < 4; i++) {
      final wallPath = Path()
        ..moveTo(corners[i].dx, corners[i].dy)
        ..lineTo(corners[(i + 1) % 4].dx, corners[(i + 1) % 4].dy)
        ..lineTo(corners[(i + 1) % 4 + 4].dx, corners[(i + 1) % 4 + 4].dy)
        ..lineTo(corners[i + 4].dx, corners[i + 4].dy)
        ..close();
      canvas.drawPath(wallPath, fillPaint);
      canvas.drawPath(wallPath, paint);
    }

    // Draw ceiling
    final ceilingPath = Path()
      ..moveTo(corners[4].dx, corners[4].dy)
      ..lineTo(corners[5].dx, corners[5].dy)
      ..lineTo(corners[6].dx, corners[6].dy)
      ..lineTo(corners[7].dx, corners[7].dy)
      ..close();
    canvas.drawPath(ceilingPath, fillPaint);
    canvas.drawPath(ceilingPath, paint);

    // Draw detected objects
    _drawObjects(canvas, center, scale, paint);
  }

  void _drawTopDownView(
    Canvas canvas,
    Offset center,
    double scale,
    Paint paint,
    Paint fillPaint,
  ) {
    final w = room.width * scale;
    final l = room.length * scale;

    final rect = Rect.fromCenter(
      center: center,
      width: w,
      height: l,
    );

    canvas.drawRect(rect, fillPaint);
    canvas.drawRect(rect, paint);

    // Draw walls as lines
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.right, rect.top),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.top),
      Offset(rect.right, rect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(rect.right, rect.bottom),
      Offset(rect.left, rect.bottom),
      paint,
    );
    canvas.drawLine(
      Offset(rect.left, rect.bottom),
      Offset(rect.left, rect.top),
      paint,
    );

    // Draw windows and doors
    _drawArchitecturalElements(canvas, rect, paint);
  }

  void _drawCrossSection(
    Canvas canvas,
    Offset center,
    double scale,
    Paint paint,
    Paint fillPaint,
  ) {
    // Side view cross-section
    final h = room.height * scale;
    final l = room.length * scale;

    final rect = Rect.fromCenter(
      center: center,
      width: l,
      height: h,
    );

    canvas.drawRect(rect, fillPaint);
    canvas.drawRect(rect, paint);

    // Draw ceiling height line
    canvas.drawLine(
      Offset(rect.left, rect.top),
      Offset(rect.right, rect.top),
      paint..style = PaintingStyle.stroke..strokeWidth = 1,
    );
  }

  void _drawARView(
    Canvas canvas,
    Offset center,
    double scale,
    Paint paint,
    Paint fillPaint,
  ) {
    // AR view - similar to perspective but with camera overlay
    _drawPerspectiveView(canvas, center, scale, paint, fillPaint);
    
    // Draw AR tracking indicators
    final indicatorPaint = Paint()
      ..color = Theme.of(context).colorScheme.tertiary
      ..strokeWidth = 2
      ..style = PaintingStyle.stroke;
    
    canvas.drawCircle(
      center,
      20 * zoom,
      indicatorPaint,
    );
  }

  void _drawObjects(
    Canvas canvas,
    Offset center,
    double scale,
    Paint paint,
  ) {
    // Draw placeholder for detected furniture
    final objectPaint = Paint()
      ..color = Theme.of(context).colorScheme.secondary
      ..style = PaintingStyle.fill;

    // Simple placeholder objects
    for (int i = 0; i < 3; i++) {
      final x = center.dx + (i - 1) * scale * 20;
      final y = center.dy + scale * 30;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(x, y),
          width: scale * 15,
          height: scale * 15,
        ),
        objectPaint,
      );
    }
  }

  void _drawArchitecturalElements(
    Canvas canvas,
    Rect rect,
    Paint paint,
  ) {
    // Windows
    final windowPaint = Paint()
      ..color = Theme.of(context).colorScheme.tertiary
      ..style = PaintingStyle.fill;

    // Draw windows on walls
    for (int i = 0; i < 2; i++) {
      final wx = rect.left + rect.width * 0.3 + i * rect.width * 0.4;
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(wx, rect.top - 5),
          width: 30,
          height: 10,
        ),
        windowPaint,
      );
    }
  }

  List<Offset> _projectRoomCorners(
    double w, double l, double h,
    Offset center, double scale,
  ) {
    // Simple isometric projection
    final corners = <Offset>[];
    
    // Floor corners (0-3)
    corners.add(Offset(center.dx - w/2 * scale, center.dy + l/2 * scale));
    corners.add(Offset(center.dx + w/2 * scale, center.dy + l/2 * scale));
    corners.add(Offset(center.dx + w/2 * scale, center.dy - l/2 * scale));
    corners.add(Offset(center.dx - w/2 * scale, center.dy - l/2 * scale));
    
    // Ceiling corners (4-7) - offset upward
    final heightOffset = h * scale * 0.5;
    corners.add(Offset(center.dx - w/2 * scale, center.dy + l/2 * scale - heightOffset));
    corners.add(Offset(center.dx + w/2 * scale, center.dy + l/2 * scale - heightOffset));
    corners.add(Offset(center.dx + w/2 * scale, center.dy - l/2 * scale - heightOffset));
    corners.add(Offset(center.dx - w/2 * scale, center.dy - l/2 * scale - heightOffset));
    
    return corners;
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _Room3DPainter &&
        oldDelegate.room != room ||
        oldDelegate.viewMode != viewMode ||
        oldDelegate.rotationX != rotationX ||
        oldDelegate.rotationY != rotationY ||
        oldDelegate.zoom != zoom ||
        oldDelegate.panOffset != panOffset;
  }
}

class _RoomOutlinePainter extends CustomPainter {
  final Room room;
  final bool showWireframe;

  _RoomOutlinePainter({
    required this.room,
    required this.showWireframe,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final scale = math.min(size.width, size.height) * 0.4;
    
    final paint = Paint()
      ..style = showWireframe ? PaintingStyle.stroke : PaintingStyle.fill
      ..strokeWidth = 2
      ..color = Theme.of(context).colorScheme.primary;

    final fillPaint = Paint()
      ..style = PaintingStyle.fill
      ..color = Theme.of(context).colorScheme.primaryContainer.withValues(alpha: 0.3);

    // Simple top-down view of room
    final w = room.width;
    final l = room.length;
    final aspect = w / l;
    
    final drawW = scale * aspect;
    final drawL = scale;
    
    final rect = Rect.fromCenter(
      center: center,
      width: drawW,
      height: drawL,
    );

    if (!showWireframe) {
      canvas.drawRect(rect, fillPaint);
    }
    canvas.drawRect(rect, paint);

    // Draw door indicator
    final doorPaint = Paint()
      ..color = Theme.of(context).colorScheme.secondary
      ..style = PaintingStyle.fill;
    
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(center.dx, rect.top - 8),
        width: drawW * 0.3,
        height: 8,
      ),
      doorPaint,
    );

    // Draw window indicators
    final windowPaint = Paint()
      ..color = Theme.of(context).colorScheme.tertiary
      ..style = PaintingStyle.fill;

    for (int i = 0; i < 2; i++) {
      canvas.drawRect(
        Rect.fromCenter(
          center: Offset(
            rect.left + drawW * 0.25 + i * drawW * 0.5,
            rect.bottom + 8,
          ),
          width: 30,
          height: 10,
        ),
        windowPaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return oldDelegate is _RoomOutlinePainter &&
        oldDelegate.room != room &&
        oldDelegate.showWireframe != showWireframe;
  }
}

import 'dart:math' as math;