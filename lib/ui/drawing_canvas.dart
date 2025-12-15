import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/drawing_mode.dart';
import '../providers/drawing_provider.dart';
import 'dart:ui' as ui;

class DrawingCanvas extends StatelessWidget {
  const DrawingCanvas({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<DrawingProvider>(
      builder: (context, provider, child) {
        return LayoutBuilder(
          builder: (context, constraints) {
            // Initialize canvas if needed on first build
            if (provider.canvasImage == null) {
               // Defer this to avoid build cycle
               Future.microtask(() {
                 if (constraints.maxWidth > 0 && constraints.maxHeight > 0) {
                   provider.initialize(constraints.maxWidth.toInt(), constraints.maxHeight.toInt());
                 }
               });
               return const Center(child: CircularProgressIndicator());
            }

            return GestureDetector(
              onPanStart: (details) {
                provider.drawStart(details.localPosition);
              },
              onPanUpdate: (details) {
                provider.drawUpdate(details.localPosition);
              },
              onPanEnd: (details) {
                provider.drawEnd();
              },
              child: CustomPaint(
                painter: CanvasPainter(
                  image: provider.canvasImage!,
                  currentPath: provider.currentPath,
                  startPoint: provider.startPoint,
                  currentPoint: provider.currentPoint,
                  color: provider.selectedColor,
                  strokeWidth: provider.strokeWidth,
                  drawingMode: provider.drawingMode,
                  eraserSize: provider.eraserSize,
                ),
                size: Size(constraints.maxWidth, constraints.maxHeight),
              ),
            );
          },
        );
      },
    );
  }
}

class CanvasPainter extends CustomPainter {
  final ui.Image image;
  final List<Offset> currentPath;
  final Offset? startPoint;
  final Offset? currentPoint;
  final Color color;
  final double strokeWidth;
  final double eraserSize;
  final DrawingMode drawingMode;

  CanvasPainter({
    required this.image,
    this.currentPath = const [],
    this.startPoint,
    this.currentPoint,
    this.color = Colors.black,
    this.strokeWidth = 5.0,
    this.eraserSize = 20.0,
    this.drawingMode = DrawingMode.brush,
  });

  @override
  void paint(Canvas canvas, Size size) {
    // Draw the baked image layer
    canvas.drawImage(image, Offset.zero, Paint());

    // Draw the "live" preview layer
    final paint = Paint()
      ..color = drawingMode == DrawingMode.eraser ? Colors.white : color
      ..strokeWidth = drawingMode == DrawingMode.eraser ? eraserSize : strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    switch (drawingMode) {
      case DrawingMode.brush:
      case DrawingMode.eraser:
      case DrawingMode.highlighter:
        if (drawingMode == DrawingMode.highlighter) {
           paint
             ..color = color.withOpacity(0.4)
             ..strokeWidth = strokeWidth * 2
             ..strokeCap = StrokeCap.square; 
        }

        if (currentPath.isNotEmpty) {
           if (currentPath.length > 1) {
             canvas.drawPoints(ui.PointMode.polygon, currentPath, paint);
           } else {
             canvas.drawPoints(ui.PointMode.points, currentPath, paint);
           }
        }
        break;
      case DrawingMode.spray:
        if (currentPath.isNotEmpty) {
          paint.style = PaintingStyle.fill;
          paint.strokeWidth = 1.0;
          canvas.drawPoints(ui.PointMode.points, currentPath, paint);
        }
        break;
      case DrawingMode.line:
        if (startPoint != null && currentPoint != null) {
          canvas.drawLine(startPoint!, currentPoint!, paint);
        }
        break;
      case DrawingMode.rect:
        if (startPoint != null && currentPoint != null) {
          canvas.drawRect(Rect.fromPoints(startPoint!, currentPoint!), paint);
        }
        break;
      case DrawingMode.circle:
        if (startPoint != null && currentPoint != null) {
          canvas.drawOval(Rect.fromPoints(startPoint!, currentPoint!), paint);
        }
        break;
      case DrawingMode.triangle:
        if (startPoint != null && currentPoint != null) {
           final rect = Rect.fromPoints(startPoint!, currentPoint!);
           final path = Path();
           path.moveTo(rect.center.dx, rect.top);
           path.lineTo(rect.right, rect.bottom);
           path.lineTo(rect.left, rect.bottom);
           path.close();
           canvas.drawPath(path, paint);
        }
        break;
      default:
        break;
    }
  }

  @override
  bool shouldRepaint(covariant CanvasPainter oldDelegate) {
    return image != oldDelegate.image || 
           currentPath != oldDelegate.currentPath ||
           startPoint != oldDelegate.startPoint ||
           currentPoint != oldDelegate.currentPoint;
  }
}
