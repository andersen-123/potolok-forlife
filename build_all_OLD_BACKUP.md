#!/bin/bash

# Финальный скрипт сборки всех версий PotolokForLife

set -e

echo "🚀 PotolokForLife - Сборка всех версий v2.0"
echo "============================================"

# Создание директорий
mkdir -p dist/{linux,mobile,windows}

# Сборка Linux версии
echo "🐧 Сборка Linux версии..."
if command -v flutter &> /dev/null; then
    flutter build linux --release
    mkdir -p dist/linux
    cp -r build/linux/x64/release/bundle/* dist/linux/
    cp install.sh uninstall.sh INSTALL_LINUX.md README_INSTALL.md dist/linux/
    echo "✅ Linux версия собрана"
else
    echo "⚠️  Flutter не найден, пропускаем Linux сборку"
fi

# Сборка Android версии
echo "📱 Сборка Android версии..."
if command -v flutter &> /dev/null; then
    flutter build apk --release --no-tree-shake-icons
    cp build/app/outputs/flutter-apk/app-release.apk dist/mobile/
    cp INSTALL_ANDROID.md README_MOBILE.md build_mobile.sh dist/mobile/
    echo "✅ Android версия собрана"
else
    echo "⚠️  Flutter не найден, пропускаем Android сборку"
fi

# Сборка Windows версии (подготовка)
echo "🪟 Подготовка Windows версии..."
cp build_windows.sh BUILD_WINDOWS.md README_V2.md dist/windows/
echo "✅ Windows версия подготовлена"

# Создание финальных архивов
echo "📦 Создание дистрибутивов..."

# Linux архив
if [ -d "dist/linux" ]; then
    tar -czf potolok_forlife-linux.tar.gz -C dist/linux .
    echo "✅ Создан: potolok_forlife-linux.tar.gz"
fi

# Android архив
if [ -d "dist/mobile" ]; then
    tar -czf potolok_forlife-mobile.tar.gz -C dist/mobile .
    echo "✅ Создан: potolok_forlife-mobile.tar.gz"
fi

# Windows архив
if [ -d "dist/windows" ]; then
    tar -czf potolok_forlife-windows-prep.tar.gz -C dist/windows .
    echo "✅ Создан: potolok_forlife-windows-prep.tar.gz"
fi

# Создание мета-архива
echo "🗜️ Создание полного дистрибутива..."
tar -czf potolok_forlife-complete-v2.tar.gz --exclude='*.tar.gz' dist/

# Отчет
echo ""
echo "🎉 Сборка завершена!"
echo "============================================"
echo "📁 Созданные файлы:"
ls -lh dist/*/*.tar.gz 2>/dev/null || echo "  Нет архивов"
echo ""
echo "📋 Инструкции:"
echo "  Linux: dist/linux/INSTALL_LINUX.md"
echo "  Android: dist/mobile/INSTALL_ANDROID.md"
echo "  Windows: dist/windows/BUILD_WINDOWS.md"
echo ""
echo "🚀 Для финальной Windows сборки:"
echo "  1. Распакуйте potolok_forlife-windows-prep.tar.gz"
echo "  2. Запустите build_windows.sh на Windows компьютере"
echo ""
echo "📞 Поддержка: https://potolokforlife.com/support"
