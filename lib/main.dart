import 'package:flutter/material.dart';
import 'package:camera_macos/camera_macos.dart';
import 'package:camera_macos/camera_macos_controller.dart';
import 'package:window_manager/window_manager.dart';
import 'package:tray_manager/tray_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(400, 300),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: false,
    titleBarStyle: TitleBarStyle.hidden,
    alwaysOnTop: true,
    windowButtonVisibility: false,
    minimumSize: Size(250, 200),
    maximumSize: Size(1200, 900),
  );

  windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setAlwaysOnTop(true);
  });

  runApp(const FaceMirrorApp());
}

class FaceMirrorApp extends StatelessWidget {
  const FaceMirrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FaceMirror',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark(),
      home: const CameraScreen(),
    );
  }
}

class CameraScreen extends StatefulWidget {
  const CameraScreen({super.key});

  @override
  State<CameraScreen> createState() => _CameraScreenState();
}

class _CameraScreenState extends State<CameraScreen> with TrayListener, WindowListener {
  CameraMacOSController? controller;
  bool isHidden = false;
  bool isHovering = false;
  final GlobalKey cameraKey = GlobalKey(debugLabel: "cameraKey");

  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);
    windowManager.addListener(this);
    setupTray();
  }

  @override
  void dispose() {
    trayManager.removeListener(this);
    windowManager.removeListener(this);
    controller?.destroy();
    super.dispose();
  }

  Future<void> setupTray() async {
    try {
      Menu menu = Menu(
        items: [
          MenuItem(
            key: 'show_hide',
            label: 'Mostrar/Ocultar',
          ),
          MenuItem.separator(),
          MenuItem(
            key: 'exit',
            label: 'Salir',
          ),
        ],
      );
      await trayManager.setContextMenu(menu);
    } catch (e) {
      print('Error configurando tray: $e');
    }
  }

  @override
  void onTrayIconMouseDown() {
    _toggleWindowVisibility();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    if (menuItem.key == 'show_hide') {
      _toggleWindowVisibility();
    } else if (menuItem.key == 'exit') {
      windowManager.close();
    }
  }

  @override
  void onWindowFocus() {
    setState(() {
      isHidden = false;
    });
  }

  void _toggleWindowVisibility() {
    if (isHidden) {
      windowManager.show();
      windowManager.focus();
      setState(() {
        isHidden = false;
      });
    } else {
      windowManager.hide();
      setState(() {
        isHidden = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      body: MouseRegion(
        onEnter: (_) {
          setState(() {
            isHovering = true;
          });
        },
        onExit: (_) {
          setState(() {
            isHovering = false;
          });
        },
        child: Stack(
          children: [
            // Área de arrastre (toda la ventana menos los botones)
            Positioned.fill(
              child: GestureDetector(
                behavior: HitTestBehavior.translucent,
                onPanStart: (details) async {
                  await windowManager.startDragging();
                },
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: CameraMacOSView(
                    key: cameraKey,
                    fit: BoxFit.cover,
                    cameraMode: CameraMacOSMode.video,
                    onCameraInizialized: (CameraMacOSController cameraMacOSController) {
                      setState(() {
                        controller = cameraMacOSController;
                      });
                    },
                  ),
                ),
              ),
            ),
            // Botones de control con hover
            if (isHovering)
              Positioned(
                top: 8,
                right: 8,
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.remove, color: Colors.white, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withOpacity(0.7),
                        padding: const EdgeInsets.all(8),
                        minimumSize: const Size(36, 36),
                      ),
                      onPressed: () async {
                        await windowManager.hide();
                        setState(() {
                          isHidden = true;
                        });
                      },
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.8),
                        padding: const EdgeInsets.all(8),
                        minimumSize: const Size(36, 36),
                      ),
                      onPressed: () async {
                        await windowManager.close();
                      },
                    ),
                  ],
                ),
              ),
            // Handle de resize en la esquina inferior derecha
            if (isHovering)
              Positioned(
                bottom: 0,
                right: 0,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onPanUpdate: (details) async {
                    final size = await windowManager.getSize();
                    await windowManager.setSize(
                      Size(
                        (size.width + details.delta.dx).clamp(250.0, 1200.0),
                        (size.height + details.delta.dy).clamp(200.0, 900.0),
                      ),
                    );
                  },
                  child: Container(
                    width: 40,
                    height: 40,
                    padding: const EdgeInsets.all(8),
                    child: CustomPaint(
                      painter: ResizeHandlePainter(),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// Painter para el handle de resize
class ResizeHandlePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.white.withOpacity(0.6)
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;

    // Dibujar líneas diagonales
    canvas.drawLine(
      Offset(size.width * 0.3, size.height * 0.7),
      Offset(size.width * 0.7, size.height * 0.3),
      paint,
    );
    canvas.drawLine(
      Offset(size.width * 0.5, size.height * 0.9),
      Offset(size.width * 0.9, size.height * 0.5),
      paint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
