import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import '../models/drawing_mode.dart';
import '../providers/drawing_provider.dart';
import 'gallery_screen.dart';

// ... (imports remain)

class Toolbar extends StatefulWidget {
  const Toolbar({super.key});

  @override
  State<Toolbar> createState() => _ToolbarState();
}

class _ToolbarState extends State<Toolbar> {
  DrawingMode _lastSelectedShape = DrawingMode.triangle;
  DrawingMode _lastSelectedDrawTool = DrawingMode.brush;

  @override
  Widget build(BuildContext context) {
    return Consumer<DrawingProvider>(
      builder: (context, provider, child) {
        return Container(
          padding: const EdgeInsets.all(8.0),
          color: Colors.grey[200],
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    // Grouped Drawing Tools (Brush, Spray, Highlighter)
                    _GroupedToolButton(
                      activeIcon: _getIconForMode(
                        _isDrawTool(provider.drawingMode) ? provider.drawingMode : _lastSelectedDrawTool
                      ),
                      isSelected: _isDrawTool(provider.drawingMode),
                      onTap: () {
                         provider.drawingMode = _lastSelectedDrawTool;
                      },
                      onLongPress: (context) {
                         _showDrawToolMenu(context, provider);
                      },
                    ),

                    _ToolButton(
                      icon: Icons.cleaning_services,
                      isSelected: provider.drawingMode == DrawingMode.eraser,
                      onTap: () => provider.drawingMode = DrawingMode.eraser,
                    ),
                    
                    // Grouped Shapes Tool
                    _GroupedToolButton(
                      activeIcon: _getIconForMode(
                        _isShape(provider.drawingMode) ? provider.drawingMode : _lastSelectedShape
                      ),
                      isSelected: _isShape(provider.drawingMode),
                      onTap: () {
                        provider.drawingMode = _lastSelectedShape;
                      },
                      onLongPress: (context) {
                         _showShapeMenu(context, provider);
                      },
                    ),

                    _ToolButton(
                      icon: Icons.format_color_fill,
                      isSelected: provider.drawingMode == DrawingMode.fill,
                      onTap: () => provider.drawingMode = DrawingMode.fill,
                    ),
                    const SizedBox(width: 10),
                    // ... (rest of the buttons: Color Picker, Undo, New, Save, Clear, Gallery - unchanged)
                     // Color Picker Button
                    GestureDetector(
                      onTap: () {
                         showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: const Text('Pick a color'),
                            content: SingleChildScrollView(
                              child: ColorPicker(
                                pickerColor: provider.selectedColor,
                                onColorChanged: (color) {
                                  provider.selectedColor = color;
                                },
                              ),
                            ),
                            actions: <Widget>[
                              ElevatedButton(
                                child: const Text('Done'),
                                onPressed: () {
                                  Navigator.of(context).pop();
                                },
                              ),
                            ],
                          ),
                        );
                      },
                      child: Container(
                        width: 30,
                        height: 30,
                        decoration: BoxDecoration(
                          color: provider.selectedColor,
                          shape: BoxShape.circle,
                          border: Border.all(color: Colors.grey),
                        ),
                      ),
                    ),
                    IconButton(
                      icon: const Icon(Icons.undo),
                      onPressed: provider.canUndo ? () {
                         provider.undo();
                      } : null,
                    ),
                    IconButton(
                      icon: const Icon(Icons.note_add), // New Canvas
                      onPressed: () {
                         showDialog(
                           context: context,
                           builder: (context) => AlertDialog(
                             title: const Text('New Canvas'),
                             content: const Text('Start a new drawing? Unsaved changes will be saved automatically.'),
                             actions: [
                               TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                               TextButton(onPressed: () {
                                 provider.newCanvas();
                                 Navigator.pop(context);
                               }, child: const Text('New')),
                             ],
                           ),
                         );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.save),
                      onPressed: () async {
                         final path = await provider.saveImage();
                         if (context.mounted) {
                           ScaffoldMessenger.of(context).showSnackBar(
                             SnackBar(content: Text(path != null ? 'Saved to Gallery!' : 'Failed to save')),
                           );
                         }
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete), // Clear (Destructive)
                      onPressed: () {
                         showDialog(
                           context: context,
                           builder: (context) => AlertDialog(
                             title: const Text('Clear Canvas?'),
                             content: const Text('This cannot be undone fully (only 1 step).'),
                             actions: [
                               TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel')),
                               TextButton(onPressed: () {
                                 provider.clearCanvas();
                                 Navigator.pop(context);
                               }, child: const Text('Clear')),
                             ],
                           ),
                         );
                      },
                    ),
                    IconButton(
                      icon: const Icon(Icons.photo_library),
                      onPressed: () async {
                         // Auto-save before leaving
                         await provider.autoSaveIfNeeded();
                         
                         if (!context.mounted) return;

                         final File? result = await Navigator.push(
                           context, 
                           MaterialPageRoute(builder: (context) => const GalleryScreen()),
                         );
                         
                         if (result != null && context.mounted) {
                           Provider.of<DrawingProvider>(context, listen: false).loadImage(result);
                         }
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Row(
                children: [
                  const Text('Size:'),
                  Expanded(
                    child: Slider(
                      value: provider.drawingMode == DrawingMode.eraser 
                          ? provider.eraserSize 
                          : provider.strokeWidth,
                      min: 1.0,
                      max: 50.0,
                      onChanged: (val) {
                        if (provider.drawingMode == DrawingMode.eraser) {
                          provider.eraserSize = val;
                        } else {
                          provider.strokeWidth = val;
                        }
                      },
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  bool _isShape(DrawingMode mode) {
    return mode == DrawingMode.line ||
           mode == DrawingMode.rect ||
           mode == DrawingMode.circle ||
           mode == DrawingMode.triangle;
  }

  bool _isDrawTool(DrawingMode mode) {
    return mode == DrawingMode.brush ||
           mode == DrawingMode.spray ||
           mode == DrawingMode.highlighter;
  }

  IconData _getIconForMode(DrawingMode mode) {
    switch (mode) {
      case DrawingMode.brush: return Icons.brush;
      case DrawingMode.spray: return Icons.scatter_plot;
      case DrawingMode.highlighter: return Icons.border_color;
      case DrawingMode.line: return Icons.show_chart;
      case DrawingMode.rect: return Icons.crop_square;
      case DrawingMode.circle: return Icons.circle_outlined;
      case DrawingMode.triangle: return Icons.change_history;
      default: return Icons.brush; 
    }
  }

  void _showShapeMenu(BuildContext context, DrawingProvider provider) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<DrawingMode>(
      context: context,
      position: position,
      items: [
        const PopupMenuItem(value: DrawingMode.line, child: Icon(Icons.show_chart)),
        const PopupMenuItem(value: DrawingMode.rect, child: Icon(Icons.crop_square)),
        const PopupMenuItem(value: DrawingMode.circle, child: Icon(Icons.circle_outlined)),
        const PopupMenuItem(value: DrawingMode.triangle, child: Icon(Icons.change_history)),
      ],
    ).then((DrawingMode? newValue) {
       if (newValue != null) {
         setState(() {
           _lastSelectedShape = newValue;
         });
         provider.drawingMode = newValue;
       }
    });
  }

  void _showDrawToolMenu(BuildContext context, DrawingProvider provider) {
    final RenderBox button = context.findRenderObject() as RenderBox;
    final RenderBox overlay = Overlay.of(context).context.findRenderObject() as RenderBox;
    final RelativeRect position = RelativeRect.fromRect(
      Rect.fromPoints(
        button.localToGlobal(Offset.zero, ancestor: overlay),
        button.localToGlobal(button.size.bottomRight(Offset.zero), ancestor: overlay),
      ),
      Offset.zero & overlay.size,
    );

    showMenu<DrawingMode>(
      context: context,
      position: position,
      items: [
        const PopupMenuItem(value: DrawingMode.brush, child: Icon(Icons.brush)),
        const PopupMenuItem(value: DrawingMode.spray, child: Icon(Icons.scatter_plot)),
        const PopupMenuItem(value: DrawingMode.highlighter, child: Icon(Icons.border_color)),
      ],
    ).then((DrawingMode? newValue) {
       if (newValue != null) {
         setState(() {
           _lastSelectedDrawTool = newValue;
         });
         provider.drawingMode = newValue;
       }
    });
  }
}

class _ToolButton extends StatelessWidget {
  final IconData icon;
  final bool isSelected;
  final VoidCallback onTap;

  const _ToolButton({
    required this.icon,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon),
      color: isSelected ? Colors.blue : Colors.black,
      onPressed: onTap,
    );
  }
}

class _GroupedToolButton extends StatelessWidget {
  final IconData activeIcon;
  final bool isSelected;
  final VoidCallback onTap;
  final Function(BuildContext) onLongPress;

  const _GroupedToolButton({
    required this.activeIcon,
    required this.isSelected,
    required this.onTap,
    required this.onLongPress,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onLongPress: () => onLongPress(context),
      child: IconButton(
        icon: Stack(
          children: [
             Icon(activeIcon),
             Positioned(
               right: 0,
               bottom: 0,
               child: Icon(Icons.arrow_drop_down, size: 10, color: isSelected ? Colors.blue : Colors.grey),
             )
          ]
        ),
        color: isSelected ? Colors.blue : Colors.black,
        onPressed: onTap,
      ),
    );
  }
}

