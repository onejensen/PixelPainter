import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/drawing_provider.dart';
import 'ui/drawing_canvas.dart';

import 'package:flutter/services.dart';
import 'ui/toolbar.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
  ]).then((_) {
    runApp(const PixelPainterApp());
  });
}

class PixelPainterApp extends StatelessWidget {
  const PixelPainterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => DrawingProvider()),
      ],
      child: MaterialApp(
        title: 'Pixel Painter',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.blue,
          useMaterial3: true,
        ),
        home: const Scaffold(
          body: SafeArea(
            child: Column(
              children: [
                Expanded(child: DrawingCanvas()),
                Toolbar(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
