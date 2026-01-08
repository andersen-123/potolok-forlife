#!/bin/bash

# Скрипт быстрого обновления PotolokForLife
# Автор: Cascade AI Assistant

set -e

echo "🔄 PotolokForLife - Быстрое обновление"
echo "===================================="

# Цвета для вывода
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

# Пути
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FLUTTER_DIR="$HOME/flutter"
INSTALL_DIR="$HOME/Applications/potolok_forlife"

log_info "Остановка приложения..."
pkill -f potolok_forlife >/dev/null 2>&1 || true

log_info "Сборка новой версии..."
cd "$SCRIPT_DIR"
export PATH="$PATH:$FLUTTER_DIR/bin"
flutter build linux --release >/dev/null 2>&1

log_info "Копирование файлов..."
cp -r build/linux/x64/release/bundle/* "$INSTALL_DIR/"
chmod +x "$INSTALL_DIR/potolok_forlife"

log_success "Приложение обновлено!"
echo ""
echo "🚀 Перезапустите приложение через меню или терминал"
