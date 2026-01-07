#!/bin/bash

# Деинсталлятор PotolokForLife для Linux

set -e

echo "🗑️ Удаление PotolokForLife..."

# Определение типа установки
if [ -d "/opt/potolok_forlife" ]; then
    echo "🔧 Обнаружена системная установка..."
    INSTALL_DIR="/opt/potolok_forlife"
    DESKTOP_FILE="/usr/share/applications/potolok_forlife.desktop"
    ICON_FILE="/usr/share/icons/hicolor/256x256/apps/potolok_forlife.png"
    SUDO="sudo"
elif [ -d "$HOME/Applications/potolok_forlife" ]; then
    echo "🏠 Обнаружена пользовательская установка..."
    INSTALL_DIR="$HOME/Applications/potolok_forlife"
    DESKTOP_FILE="$HOME/.local/share/applications/potolok_forlife.desktop"
    ICON_FILE="$HOME/.local/share/icons/potolok_forlife.png"
    SUDO=""
else
    echo "❌ Ошибка: Установка PotolokForLife не найдена"
    echo "📁 Проверьте директории:"
    echo "   /opt/potolok_forlife"
    echo "   ~/Applications/potolok_forlife"
    exit 1
fi

# Остановка процесса
echo "⏹️ Остановка приложения..."
pkill potolok_forlife 2>/dev/null || true

# Удаление файлов
echo "📦 Удаление файлов приложения..."
if [ -d "$INSTALL_DIR" ]; then
    $SUDO rm -rf "$INSTALL_DIR"
    echo "✅ Удалена директория: $INSTALL_DIR"
fi

# Удаление ярлыка
if [ -f "$DESKTOP_FILE" ]; then
    $SUDO rm -f "$DESKTOP_FILE"
    echo "✅ Удален ярлык: $DESKTOP_FILE"
fi

# Удаление иконки
if [ -f "$ICON_FILE" ]; then
    $SUDO rm -f "$ICON_FILE"
    echo "✅ Удалена иконка: $ICON_FILE"
    $SUDO gtk-update-icon-cache /usr/share/icons/hicolor/ 2>/dev/null || true
fi

# Удаление символьной ссылки
if [ -L "/usr/local/bin/potolok_forlife" ]; then
    $SUDO rm -f "/usr/local/bin/potolok_forlife"
    echo "✅ Удалена команда: /usr/local/bin/potolok_forlife"
fi

# Обновление базы данных приложений
if command -v update-desktop-database &> /dev/null; then
    $SUDO update-desktop-database "$(dirname "$DESKTOP_FILE")" 2>/dev/null || true
fi

# Удаление данных приложения (опционально)
echo ""
read -p "🗂️  Удалить данные приложения? (y/N): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    rm -rf "$HOME/.local/share/potolok_forlife"
    echo "✅ Удалены данные приложения: ~/.local/share/potolok_forlife"
fi

echo ""
echo "✅ PotolokForLife полностью удалена из системы!"
echo "🙏 Спасибо за использование приложения!"
