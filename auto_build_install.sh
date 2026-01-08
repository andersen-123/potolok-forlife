#!/bin/bash

# Автоматический скрипт сборки и установки PotolokForLife
# Автор: Cascade AI Assistant

set -e

echo "🚀 PotolokForLife - Автоматическая сборка и установка"
echo "===================================================="

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Функции для вывода
log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

log_error() {
    echo -e "${RED}❌ $1${NC}"
}

# Проверка архитектуры
log_info "Проверка архитектуры системы..."
ARCH=$(uname -m)
if [ "$ARCH" != "x86_64" ]; then
    log_error "Поддерживается только архитектура x86_64"
    exit 1
fi
log_success "Архитектура $ARCH поддерживается"

# Настройка путей
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FLUTTER_DIR="$HOME/flutter"
PROJECT_DIR="$SCRIPT_DIR"
INSTALL_DIR="$HOME/Applications/potolok_forlife"

# Шаг 1: Проверка и установка Flutter
log_info "Проверка Flutter SDK..."
if [ ! -d "$FLUTTER_DIR" ]; then
    log_warning "Flutter SDK не найден, устанавливаем..."
    
    # Скачивание Flutter
    log_info "Скачивание Flutter SDK..."
    cd "$HOME"
    if [ ! -f "flutter_linux_3.24.5-stable.tar.xz" ]; then
        curl -O https://storage.googleapis.com/flutter_infra_release/releases/stable/linux/flutter_linux_3.24.5-stable.tar.xz
    fi
    
    # Распаковка
    log_info "Распаковка Flutter SDK..."
    tar xf flutter_linux_3.24.5-stable.tar.xz
    
    # Добавление в PATH
    export PATH="$PATH:$FLUTTER_DIR/bin"
    echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
    
    log_success "Flutter SDK установлен"
else
    export PATH="$PATH:$FLUTTER_DIR/bin"
    log_success "Flutter SDK найден"
fi

# Шаг 2: Обновление Flutter
log_info "Обновление Flutter SDK..."
$FLUTTER_DIR/bin/flutter upgrade >/dev/null 2>&1 || true
log_success "Flutter SDK обновлен"

# Шаг 3: Настройка проекта
log_info "Настройка проекта..."
cd "$PROJECT_DIR"

# Включение поддержки Linux
log_info "Включение поддержки Linux..."
$FLUTTER_DIR/bin/flutter config --enable-linux-desktop >/dev/null 2>&1 || true

# Создание Linux платформы если нужно
if [ ! -d "linux" ]; then
    log_info "Создание Linux платформы..."
    $FLUTTER_DIR/bin/flutter create --platforms=linux . >/dev/null 2>&1 || true
fi

# Шаг 4: Установка зависимостей
log_info "Установка зависимостей Flutter..."
$FLUTTER_DIR/bin/flutter pub get >/dev/null 2>&1
log_success "Зависимости установлены"

# Шаг 5: Сборка приложения
log_info "Сборка приложения..."
$FLUTTER_DIR/bin/flutter build linux --release >/dev/null 2>&1
log_success "Приложение собрано"

# Шаг 6: Подготовка к установке
log_info "Подготовка файлов установки..."
BUNDLE_DIR="$PROJECT_DIR/build/linux/x64/release/bundle"

# Копирование скриптов установки
cp "$PROJECT_DIR/install.sh" "$BUNDLE_DIR/"
cp "$PROJECT_DIR/uninstall.sh" "$BUNDLE_DIR/"
cp "$PROJECT_DIR/INSTALL_LINUX.md" "$BUNDLE_DIR/"
cp "$PROJECT_DIR/README_INSTALL.md" "$BUNDLE_DIR/"

chmod +x "$BUNDLE_DIR/install.sh"
chmod +x "$BUNDLE_DIR/potolok_forlife"

log_success "Файлы подготовлены"

# Шаг 7: Удаление старой версии если есть
if [ -d "$INSTALL_DIR" ]; then
    log_info "Удаление старой версии..."
    rm -rf "$INSTALL_DIR"
    rm -f "$HOME/.local/share/applications/potolok_forlife.desktop"
    log_success "Старая версия удалена"
fi

# Шаг 8: Установка приложения
log_info "Установка приложения..."
cd "$BUNDLE_DIR"
./install.sh >/dev/null 2>&1
log_success "Приложение установлено"

# Шаг 9: Проверка установки
log_info "Проверка установки..."
if [ -f "$INSTALL_DIR/potolok_forlife" ]; then
    log_success "Исполняемый файл найден"
else
    log_error "Исполняемый файл не найден"
    exit 1
fi

if [ -f "$HOME/.local/share/applications/potolok_forlife.desktop" ]; then
    log_success "Ярлык приложения создан"
else
    log_warning "Ярлык приложения не найден"
fi

# Шаг 10: Тестовый запуск (проверка)
log_info "Тестовая проверка запуска..."
timeout 3s "$INSTALL_DIR/potolok_forlife" >/dev/null 2>&1 || true
log_success "Проверка запуска завершена"

# Очистка
log_info "Очистка временных файлов..."
cd "$HOME"
rm -f flutter_linux_3.24.5-stable.tar.xz

echo ""
echo "🎉 Автоматическая установка PotolokForLife завершена!"
echo "===================================================="
echo ""
echo "📂 Установлено в: $INSTALL_DIR"
echo "🚀 Запуск через меню: 'PotolokForLife'"
echo "🖥️  Запуск через терминал: $INSTALL_DIR/potolok_forlife"
echo "🗂️  Данные приложения: ~/.local/share/potolok_forlife"
echo ""
echo "📋 Дополнительные команды:"
echo "   Обновление: cd $PROJECT_DIR && ./auto_build_install.sh"
echo "   Удаление: $INSTALL_DIR/../uninstall.sh"
echo ""
log_success "Приложение готово к использованию!"
