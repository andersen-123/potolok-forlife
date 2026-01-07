#!/bin/bash

# Установщик PotolokForLife для Linux
# Автор: Cascade AI Assistant

set -e

echo "🚀 Установка PotolokForLife..."

# Проверка архитектуры
ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ]; then
    echo "❌ Ошибка: Поддерживается только архитектура x86_64"
    exit 1
fi

# Проверка прав
if [ "$EUID" -eq 0 ]; then
    echo "🔧 Системная установка..."
    INSTALL_DIR="/opt/potolok_forlife"
    DESKTOP_DIR="/usr/share/applications"
    ICON_DIR="/usr/share/icons/hicolor/256x256/apps"
    SUDO="sudo"
else
    echo "🏠 Пользовательская установка..."
    INSTALL_DIR="$HOME/Applications/potolok_forlife"
    DESKTOP_DIR="$HOME/.local/share/applications"
    ICON_DIR="$HOME/.local/share/icons"
    SUDO=""
fi

# Создание директорий
echo "📁 Создание директорий..."
$SUDO mkdir -p "$INSTALL_DIR"
$SUDO mkdir -p "$DESKTOP_DIR"
$SUDO mkdir -p "$ICON_DIR"

# Поиск директории с файлами
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
APP_DIR="$SCRIPT_DIR"

if [ ! -f "$APP_DIR/potolok_forlife" ]; then
    echo "❌ Ошибка: Исполняемый файл не найден в $APP_DIR"
    exit 1
fi

# Копирование файлов
echo "📦 Копирование файлов..."
$SUDO cp -r "$APP_DIR"/* "$INSTALL_DIR/"
$SUDO chmod +x "$INSTALL_DIR/potolok_forlife"

# Создание .desktop файла
echo "🖥️ Создание ярлыка приложения..."
cat > /tmp/potolok_forlife.desktop <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=PotolokForLife
Comment=Программа для управления коммерческими предложениями
Exec=$INSTALL_DIR/potolok_forlife
Icon=potolok_forlife
Terminal=false
Categories=Office;Finance;
StartupNotify=true
EOF

$SUDO cp /tmp/potolok_forlife.desktop "$DESKTOP_DIR/"

# Копирование иконки (если есть)
if [ -f "$APP_DIR/potolok_forlife.png" ]; then
    echo "🎨 Установка иконки..."
    $SUDO cp "$APP_DIR/potolok_forlife.png" "$ICON_DIR/"
    $SUDO gtk-update-icon-cache /usr/share/icons/hicolor/ 2>/dev/null || true
else
    echo "⚠️  Иконка не найдена, будет использована стандартная"
    sed -i 's/Icon=potolok_forlife/Icon=applications-office/' "$DESKTOP_DIR/potolok_forlife.desktop"
fi

# Обновление базы данных приложений
echo "🗄️ Обновление базы данных приложений..."
if command -v update-desktop-database &> /dev/null; then
    $SUDO update-desktop-database "$DESKTOP_DIR"
fi

# Создание символьной ссылки (опционально)
if [ "$EUID" -eq 0 ]; then
    $SUDO ln -sf "$INSTALL_DIR/potolok_forlife" /usr/local/bin/potolok_forlife 2>/dev/null || true
fi

echo ""
echo "✅ Установка завершена успешно!"
echo ""
echo "🚀 Запуск приложения:"
echo "   Через меню: найдите 'PotolokForLife'"
echo "   Через терминал: $INSTALL_DIR/potolok_forlife"
if [ "$EUID" -eq 0 ]; then
    echo "   Через команду: potolok_forlife"
fi
echo ""
echo "📂 Директория установки: $INSTALL_DIR"
echo "🗂️  Данные приложения: ~/.local/share/potolok_forlife"
echo ""
echo "🎉 Приятного использования!"
