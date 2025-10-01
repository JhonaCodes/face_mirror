# Face Mirror 🎥

**Face Mirror** es una aplicación minimalista para macOS que muestra tu cámara en una ventana flotante, siempre visible sobre todas las demás aplicaciones. Perfecta para grabaciones de pantalla, presentaciones, o simplemente para tener tu cámara visible mientras trabajas.

## ✨ Características

- **Ventana flotante**: Siempre visible sobre todas las aplicaciones
- **Arrastrable**: Mueve la ventana a cualquier posición de tu pantalla
- **Redimensionable**: Ajusta el tamaño según tus necesidades (250x200 hasta 1200x900)
- **Controles intuitivos**: Botones de minimizar y cerrar que aparecen al pasar el mouse
- **System Tray**: Minimiza a la bandeja del sistema sin cerrar la aplicación
- **Diseño limpio**: Sin barra de título, bordes redondeados, interfaz minimalista
- **Ligera**: Solo 40.7MB, sin dependencias externas

## 🚀 Instalación

1. Descarga `Face Mirror-Installer.dmg`
2. Abre el archivo DMG
3. Arrastra **Face Mirror.app** a la carpeta **Applications**
4. Abre Face Mirror desde tus Aplicaciones
5. Otorga permisos de cámara y micrófono cuando se solicite

## 🎮 Uso

### Controles de Ventana
- **Arrastrar**: Haz clic y arrastra desde cualquier parte de la ventana (excepto los botones)
- **Redimensionar**: Arrastra desde la esquina inferior derecha
- **Minimizar** (`-`): Oculta la ventana y la envía al system tray
- **Cerrar** (`X`): Cierra completamente la aplicación

### System Tray
- **Clic izquierdo** en el icono: Mostrar/Ocultar ventana
- **Clic derecho** en el icono: Menú contextual
  - `Mostrar/Ocultar`: Alterna visibilidad de la ventana
  - `Salir`: Cierra completamente la aplicación

### Atajos
La ventana permanece siempre visible (`Always on Top`) automáticamente.

## 🛠️ Desarrollo

### Requisitos
- Flutter 3.35.4 o superior
- macOS 10.15 (Catalina) o superior
- Xcode 14.0 o superior

### Compilación

#### Opción 1: Usando el script (Recomendado)
```bash
./compile.sh
```

Este script automáticamente:
1. Limpia builds anteriores
2. Compila la aplicación en modo release
3. Elimina el DMG anterior
4. Crea un nuevo instalador DMG

#### Opción 2: Compilación manual
```bash
# Limpiar
flutter clean

# Compilar
flutter build macos --release

# El .app estará en: build/macos/Build/Products/Release/Face Mirror.app
```

### Estructura del Proyecto
```
FaceMirror/
├── lib/
│   └── main.dart              # Código principal de la aplicación
├── macos/                     # Configuración nativa de macOS
│   ├── Runner/
│   │   ├── Info.plist        # Permisos y metadata
│   │   ├── AppDelegate.swift # Ciclo de vida de la app
│   │   └── Assets.xcassets/  # Iconos
├── assets/
│   └── icon.png              # Icono del system tray
├── compile.sh                # Script de compilación y empaquetado
└── README.md                 # Este archivo
```

## 🔐 Permisos

Face Mirror requiere los siguientes permisos:

- **Cámara** (`NSCameraUsageDescription`): Para mostrar el feed de video
- **Micrófono** (`NSMicrophoneUsageDescription`): Requerido por el plugin de cámara para captura de video

Estos permisos se solicitan automáticamente la primera vez que abres la aplicación.

## 🧰 Tecnologías

- **Framework**: Flutter 3.35.4
- **Lenguaje**: Dart 3.9
- **Plataforma**: macOS (nativo)

### Dependencias principales
- `camera_macos` (0.0.9): Acceso a la cámara en macOS
- `window_manager` (0.5.1): Control avanzado de ventanas
- `tray_manager` (0.5.1): Integración con system tray

## 📝 Notas Técnicas

### Comportamiento de Ventana
- La ventana **NO se muestra en el Dock** (`skipTaskbar: true`)
- **Previene cierre automático** al minimizar (`applicationShouldTerminateAfterLastWindowClosed: false`)
- **Persiste estado** de la cámara al ocultar/mostrar (`AutomaticKeepAliveClientMixin`)
- La cámara se **mantiene activa** incluso cuando la ventana está oculta

### Limitaciones Conocidas
- Solo funciona en macOS
- No soporta zoom (limitación del plugin `camera_macos`)
- No soporta grabación directa (solo visualización)

## 🐛 Solución de Problemas

### La app se cierra al otorgar permisos
Si la aplicación se cierra al otorgar permisos de cámara por primera vez:
1. Abre la app nuevamente
2. Haz clic en "Reopen"
3. Los permisos ya estarán otorgados y funcionará normalmente

### No se ve el icono en el system tray
1. Verifica que el archivo `assets/icon.png` existe
2. Recompila la aplicación: `./compile.sh`

### La cámara no se muestra
1. Ve a **Configuración del Sistema** → **Privacidad y Seguridad** → **Cámara**
2. Asegúrate de que **Face Mirror** tiene permiso habilitado
3. Reinicia la aplicación

## 📄 Licencia

Copyright © 2025 JhonaCode. Todos los derechos reservados.

## 👨‍💻 Autor

Desarrollado por **JhonaCode**

---

## 🚀 Roadmap

- [ ] Soporte para múltiples cámaras
- [ ] Efectos y filtros en tiempo real
- [ ] Grabación de video integrada
- [ ] Soporte para Windows y Linux
- [ ] Configuración personalizable (opacidad, siempre visible on/off)
- [ ] Hotkeys globales

---

**Face Mirror** - Tu cámara, siempre visible. 🎥✨
