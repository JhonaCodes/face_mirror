# Face Mirror 🎥

**Face Mirror** is a minimalist macOS application that displays your camera in a floating window, always visible on top of all other applications. Perfect for screen recordings, presentations, or simply keeping your camera visible while you work.

## ✨ Features

- **Floating window**: Always visible on top of all applications
- **Draggable**: Move the window to any position on your screen
- **Resizable**: Adjust the size to your needs (250x200 up to 1200x900)
- **Intuitive controls**: Minimize and close buttons appear on hover
- **System Tray**: Minimize to system tray without closing the application
- **Clean design**: No title bar, rounded corners, minimalist interface
- **Lightweight**: Only 40.7MB, no external dependencies

## 🚀 Installation

1. Download `Face Mirror-Installer.dmg`
2. Open the DMG file
3. Drag **Face Mirror.app** to the **Applications** folder
4. Open Face Mirror from your Applications
5. Grant camera and microphone permissions when requested

## 🎮 Usage

### Window Controls
- **Drag**: Click and drag from anywhere on the window (except buttons)
- **Resize**: Drag from the bottom-right corner
- **Minimize** (`-`): Hides the window and sends it to system tray
- **Close** (`X`): Completely closes the application

### System Tray
- **Left click** on icon: Show/Hide window
- **Right click** on icon: Context menu
  - `Show/Hide`: Toggle window visibility
  - `Exit`: Completely close the application

### Shortcuts
The window remains always visible (`Always on Top`) automatically.

## 🛠️ Development

### Requirements
- Flutter 3.35.4 or higher
- macOS 10.15 (Catalina) or higher
- Xcode 14.0 or higher

### Build

#### Option 1: Using the script (Recommended)
```bash
./compile.sh
```

This script automatically:
1. Cleans previous builds
2. Compiles the application in release mode
3. Removes the old DMG
4. Creates a new DMG installer

#### Option 2: Manual compilation
```bash
# Clean
flutter clean

# Build
flutter build macos --release

# The .app will be at: build/macos/Build/Products/Release/Face Mirror.app
```

### Project Structure
```
FaceMirror/
├── lib/
│   └── main.dart              # Main application code
├── macos/                     # macOS native configuration
│   ├── Runner/
│   │   ├── Info.plist        # Permissions and metadata
│   │   ├── AppDelegate.swift # App lifecycle
│   │   └── Assets.xcassets/  # Icons
├── assets/
│   └── icon.png              # System tray icon
├── compile.sh                # Compilation and packaging script
└── README.md                 # This file
```

## 🔐 Permissions

Face Mirror requires the following permissions:

- **Camera** (`NSCameraUsageDescription`): To display the video feed
- **Microphone** (`NSMicrophoneUsageDescription`): Required by the camera plugin for video capture

These permissions are requested automatically the first time you open the application.

## 🧰 Technologies

- **Framework**: Flutter 3.35.4
- **Language**: Dart 3.9
- **Platform**: macOS (native)

### Main Dependencies
- `camera_macos` (0.0.9): Camera access on macOS
- `window_manager` (0.5.1): Advanced window control
- `tray_manager` (0.5.1): System tray integration

## 📝 Technical Notes

### Window Behavior
- The window **DOES NOT show in the Dock** (`skipTaskbar: true`)
- **Prevents automatic closing** when minimizing (`applicationShouldTerminateAfterLastWindowClosed: false`)
- **Persists camera state** when hiding/showing (`AutomaticKeepAliveClientMixin`)
- The camera **stays active** even when the window is hidden

### Known Limitations
- Only works on macOS
- Does not support zoom (limitation of `camera_macos` plugin)
- Does not support direct recording (display only)

## 🐛 Troubleshooting

### The app closes when granting permissions
If the application closes when granting camera permissions for the first time:
1. Open the app again
2. Click "Reopen"
3. Permissions will already be granted and it will work normally

### System tray icon not visible
1. Verify that the `assets/icon.png` file exists
2. Recompile the application: `./compile.sh`

### Camera not showing
1. Go to **System Settings** → **Privacy & Security** → **Camera**
2. Make sure **Face Mirror** has permission enabled
3. Restart the application

## 📄 License

Copyright © 2025 JhonaCode. All rights reserved.

## 👨‍💻 Author

Developed by **JhonaCode**

---

## 🚀 Roadmap

- [ ] Multiple camera support
- [ ] Real-time effects and filters
- [ ] Integrated video recording
- [ ] Windows and Linux support
- [ ] Customizable settings (opacity, always on top toggle)
- [ ] Global hotkeys

---

**Face Mirror** - Your camera, always visible. 🎥✨
