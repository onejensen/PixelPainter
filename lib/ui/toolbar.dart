import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:provider/provider.dart';
import '../models/drawing_mode.dart';
import '../providers/drawing_provider.dart';
import 'gallery_screen.dart';

class Toolbar extends StatelessWidget {
  const Toolbar({super.key});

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
                    _ToolButton(
                      icon: Icons.brush,
                      isSelected: provider.drawingMode == DrawingMode.brush,
                      onTap: () => provider.drawingMode = DrawingMode.brush,
                    ),
                    _ToolButton(
                      icon: Icons.edit,
                      isSelected: provider.drawingMode == DrawingMode.eraser,
                      onTap: () => provider.drawingMode = DrawingMode.eraser,
                    ),
                    _ToolButton(
                      icon: Icons.show_chart, // Line
                      isSelected: provider.drawingMode == DrawingMode.line,
                      onTap: () => provider.drawingMode = DrawingMode.line,
                    ),
                    _ToolButton(
                      icon: Icons.crop_square,
                      isSelected: provider.drawingMode == DrawingMode.rect,
                      onTap: () => provider.drawingMode = DrawingMode.rect,
                    ),
                    _ToolButton(
                      icon: Icons.circle_outlined,
                      isSelected: provider.drawingMode == DrawingMode.circle,
                      onTap: () => provider.drawingMode = DrawingMode.circle,
                    ),
                    _ToolButton(
                      icon: Icons.air, // Spray
                      isSelected: provider.drawingMode == DrawingMode.spray,
                      onTap: () => provider.drawingMode = DrawingMode.spray,
                    ),
                    _ToolButton(
                      icon: Icons.edit_attributes, // Highlighter
                      isSelected: provider.drawingMode == DrawingMode.highlighter,
                      onTap: () => provider.drawingMode = DrawingMode.highlighter,
                    ),
                    _ToolButton(
                      icon: Icons.change_history, // Triangle
                      isSelected: provider.drawingMode == DrawingMode.triangle,
                      onTap: () => provider.drawingMode = DrawingMode.triangle,
                    ),
                    _ToolButton(
                      icon: Icons.format_color_fill,
                      isSelected: provider.drawingMode == DrawingMode.fill,
                      onTap: () => provider.drawingMode = DrawingMode.fill,
                    ),
                    const SizedBox(width: 10),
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
