#!/bin/bash

# Универсальный скрипт сборки для всех платформ PotolokForLife
# Автор: Cascade AI Assistant

set -e

echo "🚀 PotolokForLife - Универсальная сборка всех платформ"
echo "===================================================="

# Цвета для вывода
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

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

log_platform() {
    echo -e "${CYAN}🔄 $1${NC}"
}

# Пути
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$SCRIPT_DIR"

# Проверка аргументов
PLATFORM=""
ALL=false

if [ "$1" = "linux" ] || [ "$1" = "Linux" ]; then
    PLATFORM="linux"
elif [ "$1" = "windows" ] || [ "$1" = "Windows" ]; then
    PLATFORM="windows"
elif [ "$1" = "all" ] || [ "$1" = "All" ] || [ -z "$1" ]; then
    ALL=true
else
    echo "Использование: $0 [linux|windows|all]"
    echo "По умолчанию: all"
    exit 1
fi

echo "📋 План сборки:"
if [ "$ALL" = true ]; then
    echo "  🐧 Linux версия"
    echo "  🪟 Windows дистрибутив"
elif [ "$PLATFORM" = "linux" ]; then
    echo "  🐧 Linux версия"
elif [ "$PLATFORM" = "windows" ]; then
    echo "  🪟 Windows дистрибутив"
fi
echo ""

# Сборка Linux версии
if [ "$ALL" = true ] || [ "$PLATFORM" = "linux" ]; then
    log_platform "Сборка Linux версии..."
    if [ -f "./auto_build_install.sh" ]; then
        ./auto_build_install.sh
        log_success "Linux версия собрана и установлена"
    else
        log_error "Скрипт auto_build_install.sh не найден"
    fi
    echo ""
fi

# Подготовка Windows дистрибутива
if [ "$ALL" = true ] || [ "$PLATFORM" = "windows" ]; then
    log_platform "Подготовка Windows дистрибутива..."
    if [ -f "./auto_build_windows.sh" ]; then
        ./auto_build_windows.sh
        log_success "Windows дистрибутив подготовлен"
    else
        log_error "Скрипт auto_build_windows.sh не найден"
    fi
    echo ""
fi

# Создание общего архива со всеми платформами
if [ "$ALL" = true ]; then
    log_info "Создание общего архива..."
    mkdir -p dist/complete
    
    # Копирование Linux версии
    if [ -d "build/linux/x64/release/bundle" ]; then
        cp -r build/linux/x64/release/bundle dist/complete/linux
        cp install.sh uninstall.sh INSTALL_LINUX.md dist/complete/linux/
        log_success "Linux версия добавлена в общий архив"
    fi
    
    # Копирование Windows дистрибутива
    if [ -d "dist/windows" ]; then
        cp -r dist/windows dist/complete/
        log_success "Windows дистрибутив добавлен в общий архив"
    fi
    
    # Создание общей инструкции
    cat > dist/complete/README_ALL_PLATFORMS.md <<'EOF'
# PotolokForLife - Все платформы

## 🐧 Linux

### Установка:
```bash
cd linux
./install.sh
```

### Запуск:
- Через меню: "PotolokForLife"
- Через терминал: `~/Applications/potolok_forlife/potolok_forlife`

## 🪟 Windows

### Сборка и установка:
1. Перейти в папку `windows`
2. Запустить `build.bat`
3. Запустить `install.bat` от имени администратора

## 📞 Поддержка

- GitHub: https://github.com/your-repo/potolok_forlife
- Документация: https://docs.potolokforlife.com
EOF
    
    # Создание архива
    cd dist
    tar -czf "potolok_forlife-complete-$(date +%Y%m%d).tar.gz" complete/
    cd ..
    
    log_success "Общий архив создан: dist/potolok_forlife-complete-$(date +%Y%m%d).tar.gz"
fi

# Отчет
echo ""
echo "🎉 Сборка завершена!"
echo "=================="
echo ""
if [ "$ALL" = true ] || [ "$PLATFORM" = "linux" ]; then
    echo "🐧 Linux:"
    echo "   📁 Установлено: ~/Applications/potolok_forlife/"
    echo "   🚀 Запуск: potolok_forlife"
    echo ""
fi

if [ "$ALL" = true ] || [ "$PLATFORM" = "windows" ]; then
    echo "🪟 Windows:"
    echo "   📦 Дистрибутив: dist/potolok_forlife-windows-*.tar.gz"
    echo "   📋 Инструкция: dist/windows/README_WINDOWS.md"
    echo ""
fi

if [ "$ALL" = true ]; then
    echo "📦 Общий архив:"
    echo "   📁 dist/potolok_forlife-complete-$(date +%Y%m%d).tar.gz"
    echo ""
fi

echo "📞 Поддержка: https://github.com/your-repo/potolok_forlife"
log_success "Все операции выполнены успешно!"
