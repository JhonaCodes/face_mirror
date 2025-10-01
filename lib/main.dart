import 'dart:io';
import 'package:flutter/material.dart';
import 'package:camera_macos/camera_macos.dart';
import 'package:window_manager/window_manager.dart';
import 'package:tray_manager/tray_manager.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await windowManager.ensureInitialized();

  WindowOptions windowOptions = const WindowOptions(
    size: Size(400, 300),
    center: true,
    backgroundColor: Colors.transparent,
    skipTaskbar: true,  // No mostrar en el Dock, solo en system tray
    titleBarStyle: TitleBarStyle.hidden,
    alwaysOnTop: true,
    windowButtonVisibility: false,
    minimumSize: Size(250, 200),
    maximumSize: Size(1200, 900),
  );

  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
    await windowManager.setAlwaysOnTop(true);
  });

  // Configurar ícono del system tray usando ícono de macOS
  try {
    // Para macOS podemos usar un ícono template que se adapta al tema
    if (Platform.isMacOS) {
      await trayManager.setIcon(
        'assets/icon.png',
        isTemplate: true,  // Esto hace que el ícono se adapte al tema de macOS
      );
    }
    // print('Tray icon configurado correctamente');
  } catch (e) {
    // print('Error configurando tray icon: $e');
  }

  // Prevenir que la app se cierre al cerrar la ventana
  await windowManager.setPreventClose(true);

  runApp(const FaceMirrorApp());
}

class FaceMirrorApp extends StatelessWidget {
  const FaceMirrorApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Face Mirror',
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

class _CameraScreenState extends State<CameraScreen>
    with TrayListener, WindowListener, AutomaticKeepAliveClientMixin {
  CameraMacOSController? controller;
  bool isHidden = false;
  bool isHovering = false;
  bool hasError = false;
  bool isInitializing = true;
  String errorMessage = '';
  final GlobalKey cameraKey = GlobalKey(debugLabel: "cameraKey");

  @override
  bool get wantKeepAlive => true; // Mantener el estado vivo

  @override
  void initState() {
    super.initState();
    trayManager.addListener(this);
    windowManager.addListener(this);
    setupTray();
    _initializeCamera();
  }

  Future<void> _initializeCamera() async {
    // Dar tiempo para que los permisos se procesen
    await Future.delayed(const Duration(seconds: 1));
    if (mounted) {
      setState(() {
        isInitializing = false;
      });
    }
  }

  @override
  void dispose() {
    // print('DISPOSE llamado - NO destruyendo la cámara');
    trayManager.removeListener(this);
    windowManager.removeListener(this);
    // NO destruir el controller aquí para mantener la cámara activa
    // controller?.destroy();
    super.dispose();
  }

  @override
  void deactivate() {
    // print('DEACTIVATE llamado - manteniendo estado');
    super.deactivate();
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
      // print('Error configurando tray: $e');
    }
  }

  @override
  void onTrayIconMouseDown() {
    // print('Tray icon clicked');
    _toggleWindowVisibility();
  }

  @override
  void onTrayIconRightMouseDown() {
    // print('Tray icon right clicked');
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    // print('Menu item clicked: ${menuItem.key}');
    if (menuItem.key == 'show_hide') {
      _toggleWindowVisibility();
    } else if (menuItem.key == 'exit') {
      // print('Cerrando aplicación completamente...');
      _closeApp();
    }
  }

  void _closeApp() async {
    // Destruir la cámara antes de cerrar
    controller?.destroy();
    // Forzar el cierre de la aplicación
    exit(0);
  }

  @override
  void onWindowFocus() {
    // print('Window focused');
    setState(() {
      isHidden = false;
    });
  }

  @override
  Future<void> onWindowClose() async {
    // print('Window close event - BLOQUEANDO CIERRE');
    // IMPORTANTE: No cerrar, solo ocultar la ventana
    await windowManager.hide();
    if (mounted) {
      setState(() {
        isHidden = true;
      });
    }
    // print('Ventana ocultada, app sigue corriendo');
  }

  @override
  Future<void> onWindowEvent(String eventName) async {
    // print('Window event: $eventName');
    if (eventName == 'close') {
      // print('Interceptando evento close');
    }
  }

  void _toggleWindowVisibility() {
    // print('Toggle visibility - isHidden: $isHidden');
    if (isHidden) {
      // print('Mostrando ventana...');
      windowManager.show();
      windowManager.focus();
      setState(() {
        isHidden = false;
      });
    } else {
      // print('Ocultando ventana...');
      windowManager.hide();
      setState(() {
        isHidden = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // IMPORTANTE: Para AutomaticKeepAliveClientMixin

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
                  child: isInitializing
                      ? Container(
                          color: Colors.black87,
                          child: const Center(
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                CircularProgressIndicator(color: Colors.white),
                                SizedBox(height: 16),
                                Text(
                                  'Inicializando cámara...',
                                  style: TextStyle(color: Colors.white70),
                                ),
                              ],
                            ),
                          ),
                        )
                      : hasError
                          ? Container(
                              color: Colors.black87,
                              child: Center(
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    const Icon(Icons.error_outline, color: Colors.red, size: 48),
                                    const SizedBox(height: 16),
                                    Text(
                                      'Error: $errorMessage',
                                      style: const TextStyle(color: Colors.white70),
                                      textAlign: TextAlign.center,
                                    ),
                                    const SizedBox(height: 16),
                                    ElevatedButton(
                                      onPressed: () {
                                        setState(() {
                                          hasError = false;
                                          errorMessage = '';
                                        });
                                      },
                                      child: const Text('Reintentar'),
                                    ),
                                  ],
                                ),
                              ),
                            )
                          : CameraMacOSView(
                              key: cameraKey,
                              fit: BoxFit.cover,
                              cameraMode: CameraMacOSMode.video,
                              onCameraInizialized: (CameraMacOSController cameraMacOSController) {
                                if (mounted) {
                                  setState(() {
                                    controller = cameraMacOSController;
                                    hasError = false;
                                  });
                                }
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
                    // Botón minimizar (ocultar ventana)
                    IconButton(
                      icon: const Icon(Icons.remove, color: Colors.white, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.black.withOpacity(0.7),
                        padding: const EdgeInsets.all(8),
                        minimumSize: const Size(36, 36),
                      ),
                      onPressed: () async {
                        // print('Minimizando ventana (ocultando)...');
                        await windowManager.hide();
                        setState(() {
                          isHidden = true;
                        });
                        // print('Ventana minimizada, isHidden: $isHidden');
                      },
                    ),
                    const SizedBox(width: 8),
                    // Botón cerrar (terminar app completamente)
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white, size: 20),
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.red.withOpacity(0.8),
                        padding: const EdgeInsets.all(8),
                        minimumSize: const Size(36, 36),
                      ),
                      onPressed: () {
                        // print('Cerrando app completamente desde botón X...');
                        _closeApp();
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
