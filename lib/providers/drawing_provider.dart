import 'dart:ui' as ui;
import 'dart:math';
import 'dart:typed_data';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image/image.dart' as img;
import 'package:path_provider/path_provider.dart';
import 'package:gal/gal.dart'; 
import '../models/drawing_mode.dart';

class DrawingProvider extends ChangeNotifier {
  // Config
  Color _selectedColor = Colors.black;
  DrawingMode _drawingMode = DrawingMode.brush;
  double _strokeWidth = 5.0;
  double _eraserSize = 20.0;
  
  // State
  ui.Image? _canvasImage;
  List<ui.Image> _undoStack = [];
  bool _isDirty = false;
  
  // Current Draw State
  List<Offset> _currentPath = [];
  Offset? _startPoint;
  Offset? _currentPoint;
  
  // Getters
  Color get selectedColor => _selectedColor;
  DrawingMode get drawingMode => _drawingMode;
  double get strokeWidth => _strokeWidth;
  double get eraserSize => _eraserSize;
  ui.Image? get canvasImage => _canvasImage;
  bool get canUndo => _undoStack.isNotEmpty;
  bool get isDirty => _isDirty;
  List<Offset> get currentPath => _currentPath;
  Offset? get startPoint => _startPoint;
  Offset? get currentPoint => _currentPoint;

  // Setters... (omitted in this view, keeping them matching original if possible or I'll just skip them in this replacement if they are above/below correctly)
  // Actually, I am replacing the block containing these getters so I must include them.

  set selectedColor(Color color) {
    _selectedColor = color;
    notifyListeners();
  }

  set drawingMode(DrawingMode mode) {
    _drawingMode = mode;
    notifyListeners();
  }

  set strokeWidth(double width) {
    _strokeWidth = width;
    notifyListeners();
  }

  set eraserSize(double size) {
    _eraserSize = size;
    notifyListeners();
  }

  void initialize(int width, int height) async {
    if (_canvasImage != null) return;
    
    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // Fill white background
    final paint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), paint);
    
    final picture = recorder.endRecording();
    _canvasImage = await picture.toImage(width, height);
    notifyListeners();
  }

  void drawStart(Offset offset) {
    if (_drawingMode == DrawingMode.fill) {
      _fill(offset);
      return;
    }

    _startPoint = offset;
    _currentPoint = offset;

    if (_drawingMode == DrawingMode.brush || _drawingMode == DrawingMode.eraser || _drawingMode == DrawingMode.highlighter) {
      _currentPath = [offset];
    } else if (_drawingMode == DrawingMode.spray) {
      _currentPath = [offset];
    }
    notifyListeners();
  }

  void drawUpdate(Offset offset) {
    if (_startPoint == null) return;
    _currentPoint = offset;

    if (_drawingMode == DrawingMode.brush || _drawingMode == DrawingMode.eraser || _drawingMode == DrawingMode.highlighter) {
      _currentPath.add(offset);
    } else if (_drawingMode == DrawingMode.spray) {
      // Add random points around the current offset
      final random = Random();
      // Density
      for (int i = 0; i < 10; i++) {
         // Random radius within strokeWidth
         double radius = _strokeWidth * sqrt(random.nextDouble());
         double angle = random.nextDouble() * 2 * pi;
         double dx = radius * cos(angle);
         double dy = radius * sin(angle);
         _currentPath.add(Offset(offset.dx + dx, offset.dy + dy));
      }
    }
    notifyListeners();
  }
  
  // Need to import dart:math
  
  Future<void> drawEnd() async {
    if (_drawingMode == DrawingMode.fill) return; // Handled in start
    if (_canvasImage == null) return;
    
    _saveToUndo();

    final recorder = ui.PictureRecorder();
    final canvas = Canvas(recorder);
    
    // Draw existing image
    canvas.drawImage(_canvasImage!, Offset.zero, Paint());
    
    final paint = Paint()
      ..color = _drawingMode == DrawingMode.eraser ? Colors.white : _selectedColor
      ..strokeWidth = _drawingMode == DrawingMode.eraser ? _eraserSize : _strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..style = PaintingStyle.stroke;

    // Draw the new action
    switch (_drawingMode) {
      case DrawingMode.brush:
      case DrawingMode.eraser:
      case DrawingMode.highlighter:
        if (_drawingMode == DrawingMode.highlighter) {
           paint
             ..color = _selectedColor.withOpacity(0.4)
             ..strokeWidth = _strokeWidth * 2
             ..strokeCap = StrokeCap.square; 
        }
      
        if (_currentPath.length > 1) {
          canvas.drawPoints(ui.PointMode.polygon, _currentPath, paint);
        } else if (_currentPath.isNotEmpty) {
           canvas.drawPoints(ui.PointMode.points, _currentPath, paint);
        }
        break;
      case DrawingMode.spray:
        // For spray, we need to draw all the accumulated dots
        // Refinement: The _currentPath for spray should just contain all the generic points?
        // If I want "scatter", I should have generated them in drawUpdate.
        // Let's assume _currentPath contains the SCATTERED points for now (I will fix drawUpdate).
        paint.style = PaintingStyle.fill;
        paint.strokeWidth = 1.0; // Dots are 1px
        canvas.drawPoints(ui.PointMode.points, _currentPath, paint);
        break;
      case DrawingMode.line:
        if (_startPoint != null && _currentPoint != null) {
          canvas.drawLine(_startPoint!, _currentPoint!, paint);
        }
        break;
      case DrawingMode.rect:
        if (_startPoint != null && _currentPoint != null) {
          canvas.drawRect(Rect.fromPoints(_startPoint!, _currentPoint!), paint..style = PaintingStyle.stroke);
        }
        break;
      case DrawingMode.circle:
        if (_startPoint != null && _currentPoint != null) {
           // Ellipse fitting the rect
           // canvas.drawOval(Rect.fromPoints(_startPoint!, _currentPoint!), paint..style = PaintingStyle.stroke);
           // User asked for "adjust shape... squares and circles". 
           // Standard oval logic fits rect.
           canvas.drawOval(Rect.fromPoints(_startPoint!, _currentPoint!), paint..style = PaintingStyle.stroke);
        }
        break;
      case DrawingMode.triangle:
        if (_startPoint != null && _currentPoint != null) {
           // Triangle logic: Top center, Bottom Left, Bottom Right of the bounding rect
           final rect = Rect.fromPoints(_startPoint!, _currentPoint!);
           
           final path = Path();
           // Top Center
           path.moveTo(rect.center.dx, rect.top);
           // Bottom Right
           path.lineTo(rect.right, rect.bottom);
           // Bottom Left
           path.lineTo(rect.left, rect.bottom);
           path.close();
           
           canvas.drawPath(path, paint..style = PaintingStyle.stroke);
        }
        break;
      default:
        break;
    }
    
    final picture = recorder.endRecording();
    _canvasImage = await picture.toImage(_canvasImage!.width, _canvasImage!.height);
    
    _currentPath = [];
    _startPoint = null;
    _currentPoint = null;
    _isDirty = true;
    notifyListeners();
  }

  void _saveToUndo() {
    if (_undoStack.length >= 5) {
      _undoStack.removeAt(0);
    }
    _undoStack.add(_canvasImage!);
  }
  
  Future<void> _fill(Offset startPos) async {
    if (_canvasImage == null) return;
    
    // Save state
    _saveToUndo();

    try {
      final byteData = await _canvasImage!.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (byteData == null) return;

      final width = _canvasImage!.width;
      final height = _canvasImage!.height;
      int x = startPos.dx.toInt();
      int y = startPos.dy.toInt();

      if (x < 0 || x >= width || y < 0 || y >= height) return;

      // Wrap bytes directly
      final image = img.Image.fromBytes(
        width: width, 
        height: height, 
        bytes: byteData.buffer,
        order: img.ChannelOrder.rgba,
        numChannels: 4,
      );
      
      final targetPixel = image.getPixel(x, y);
      final r = (_selectedColor.r * 255).round();
      final g = (_selectedColor.g * 255).round();
      final b = (_selectedColor.b * 255).round();
      final a = (_selectedColor.a * 255).round();

      // Check if same color (simple optimization)
      if (targetPixel.r == r && targetPixel.g == g && targetPixel.b == b && targetPixel.a == a) {
         return;
      }

      // Simple Queue-based Flood Fill
      final queue = [Point(x, y)];
      final targetR = targetPixel.r;
      final targetG = targetPixel.g;
      final targetB = targetPixel.b;
      final targetA = targetPixel.a;
      
      // Safety break counter
      int iterations = 0;
      final maxIterations = width * height; 

      while (queue.isNotEmpty) {
        if (iterations++ > maxIterations) break; // Emergency break

        final p = queue.removeLast();
        if (p.x < 0 || p.x >= width || p.y < 0 || p.y >= height) continue;

        final px = image.getPixel(p.x, p.y);
        
        if (px.r == targetR && px.g == targetG && px.b == targetB && px.a == targetA) {
          image.setPixelRgba(p.x, p.y, r, g, b, a);
          
          queue.add(Point(p.x + 1, p.y));
          queue.add(Point(p.x - 1, p.y));
          queue.add(Point(p.x, p.y + 1));
          queue.add(Point(p.x, p.y - 1));
        }
      }

      // Convert back
      final newBytes = image.getBytes(); 
      final ui.ImmutableBuffer buffer = await ui.ImmutableBuffer.fromUint8List(newBytes);
      final ui.ImageDescriptor descriptor = ui.ImageDescriptor.raw(
        buffer,
        width: width,
        height: height,
        pixelFormat: ui.PixelFormat.rgba8888,
      );
      
      final codec = await descriptor.instantiateCodec();
      final frame = await codec.getNextFrame();
      
      _canvasImage = frame.image;
      notifyListeners();
    } catch (e) {
      debugPrint("Error filling: $e");
    }
  }

  void undo() {
    if (_undoStack.isNotEmpty) {
      _canvasImage = _undoStack.removeLast();
      _isDirty = true;
      notifyListeners();
    }
  }

  Future<void> clearCanvas() async {
     if (_canvasImage == null) return;
     _saveToUndo();
     
     final width = _canvasImage!.width;
     final height = _canvasImage!.height;
     
     final recorder = ui.PictureRecorder();
     final canvas = Canvas(recorder);
     final paint = Paint()..color = Colors.white;
     canvas.drawRect(Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()), paint);
     
     final picture = recorder.endRecording();
     _canvasImage = await picture.toImage(width, height);
     notifyListeners();
  }

  Future<String?> saveImage() async {
    if (_canvasImage == null) return null;
    try {
      final byteData = await _canvasImage!.toByteData(format: ui.ImageByteFormat.png);
      if (byteData == null) return null;
      final bytes = byteData.buffer.asUint8List();

      // 1. Save to Internal Storage (for Gallery)
      final directory = await getApplicationDocumentsDirectory();
      final String fileName = 'drawing_${DateTime.now().millisecondsSinceEpoch}.png';
      final File file = File('${directory.path}/$fileName');
      await file.writeAsBytes(bytes);
      
      // 2. Save to Device Gallery (Export)
      try {
        await Gal.putImage(file.path, album: 'Pixel Painter');
        debugPrint("Saved to gallery (Pixel Painter album)!");
      } catch (e) {
        debugPrint("Error exporting to gallery: $e");
        // We don't fail the whole save if export fails.
      }

      _isDirty = false;
      return file.path;
    } catch (e) {
      debugPrint("Error saving: $e");
      return null;
    }
  }

  Future<void> loadImage(File file) async {
    try {
      final bytes = await file.readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();
      
      _canvasImage = frame.image;
      _undoStack.clear(); // Clear undo history on new load
      _isDirty = false;
      notifyListeners();
    } catch (e) {
      debugPrint("Error loading: $e");
    }
  }
  
  Future<void> autoSaveIfNeeded() async {
    if (_isDirty && _canvasImage != null) {
      print("Auto-saving drawing...");
      await saveImage();
    }
  }
  
  Future<void> newCanvas() async {
    await autoSaveIfNeeded();
    await clearCanvas();
    _isDirty = false; // clearCanvas sets it to dirty because it modifies via drawing, but for 'new' we want fresh start state or clean state?
    // clearCanvas implementation:
    // Future<void> clearCanvas() async {
    //  if (_canvasImage == null) return;
    //  _saveToUndo(); ...
    //  notifyListeners(); }
    //
    // Actually clearCanvas saves to undo. That makes it 'dirty' potentially if we consider "blank" as a change from "previous".
    // But for "New Canvas" UX, usually we reset everything.
    // If I use clearCanvas, it keeps undo stack. 
    // "New Canvas" usually means "Close file, Open new blank file".
    // So I should probably clear undo stack too.
    _undoStack.clear();
    _isDirty = false;
    notifyListeners();
  }
}
