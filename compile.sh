#!/bin/bash

# Script para compilar y empaquetar FaceMirror en DMG
# Uso: ./compile.sh

set -e  # Detener si hay errores

echo "🧹 Limpiando build anterior..."
flutter clean

echo "📦 Compilando FaceMirror en modo release..."
flutter build macos --release

echo "🗑️  Eliminando DMG anterior si existe..."
rm -f FaceMirror-Installer.dmg

echo "📁 Preparando carpeta temporal para DMG..."
rm -rf /tmp/facemirror-dmg
mkdir -p /tmp/facemirror-dmg

echo "📋 Copiando app compilada..."
cp -R build/macos/Build/Products/Release/FaceMirror.app /tmp/facemirror-dmg/

echo "🔗 Creando link a Applications..."
ln -s /Applications /tmp/facemirror-dmg/Applications

echo "💿 Creando DMG instalador..."
hdiutil create -volname "FaceMirror" -srcfolder /tmp/facemirror-dmg -ov -format UDZO FaceMirror-Installer.dmg

echo "🧹 Limpiando archivos temporales..."
rm -rf /tmp/facemirror-dmg

echo "✅ ¡Listo! DMG creado: FaceMirror-Installer.dmg"
ls -lh FaceMirror-Installer.dmg
