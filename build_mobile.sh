#!/bin/bash

# Мобильный установщик PotolokForLife
# Создает APK и инструкции для Android

set -e

echo "📱 Создание мобильной версии PotolokForLife..."

# Проверка Flutter
if ! command -v flutter &> /dev/null; then
    echo "❌ Ошибка: Flutter не установлен"
    echo "Установите Flutter: https://flutter.dev/docs/get-started/install"
    exit 1
fi

# Создание директории
DIST_DIR="dist/mobile"
mkdir -p "$DIST_DIR"

echo "🔨 Сборка Android APK..."
flutter build apk --release --no-tree-shake-icons

# Проверка сборки
if [ ! -f "build/app/outputs/flutter-apk/app-release.apk" ]; then
    echo "❌ Ошибка: Сборка не удалась"
    exit 1
fi

echo "📦 Копирование файлов..."
cp build/app/outputs/flutter-apk/app-release.apk "$DIST_DIR/"
cp INSTALL_ANDROID.md "$DIST_DIR/"
cp README_MOBILE.md "$DIST_DIR/"

# Создание QR кода для быстрой установки
if command -v qrencode &> /dev/null; then
    echo "📱 Создание QR кода..."
    qrencode -o "$DIST_DIR/install-qr.png" "https://your-server.com/potolok_forlife.apk" 2>/dev/null || echo "⚠️  qrencode не найден, QR код не создан"
fi

# Создание архива
echo "🗜️ Создание дистрибутива..."
cd dist
tar -czf potolok_forlife-mobile.tar.gz mobile/

echo ""
echo "✅ Мобильная версия создана!"
echo ""
echo "📁 Дистрибутив: dist/potolok_forlife-mobile.tar.gz"
echo "📱 APK файл: dist/mobile/app-release.apk ($(du -h build/app/outputs/flutter-apk/app-release.apk | cut -f1))"
echo "📋 Инструкция: dist/mobile/INSTALL_ANDROID.md"
echo "📄 README: dist/mobile/README_MOBILE.md"

if [ -f "$DIST_DIR/install-qr.png" ]; then
    echo "📱 QR код: dist/mobile/install-qr.png"
fi

echo ""
echo "🚀 Способы распространения:"
echo "   1. Отправьте APK файл напрямую"
echo "   2. Загрузите на Google Play Store"
echo "   3. Используйте QR код для быстрой установки"
echo ""
echo "📞 Поддержка: https://potolokforlife.com/support"
