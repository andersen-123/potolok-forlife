#!/bin/bash

# Скрипт быстрой подготовки Windows дистрибутива PotolokForLife
# Автор: Cascade AI Assistant

set -e

echo "🪟 PotolokForLife - Быстрая подготовка Windows дистрибутива"
echo "========================================================"

# Цвета для вывода
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

log_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

log_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

log_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

# Пути
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
DIST_DIR="$SCRIPT_DIR/dist/windows"

log_info "Подготовка дистрибутива..."
cd "$SCRIPT_DIR"

# Создание директории
mkdir -p "$DIST_DIR"

# Копирование исходного кода
log_info "Копирование исходного кода..."
mkdir -p "$DIST_DIR/source"
cp -r lib "$DIST_DIR/source/"
cp pubspec.yaml "$DIST_DIR/source/"
cp pubspec.lock "$DIST_DIR/source/" 2>/dev/null || true
cp -r assets "$DIST_DIR/source/" 2>/dev/null || true
cp .metadata "$DIST_DIR/source/" 2>/dev/null || true

# Создание простого build.bat
cat > "$DIST_DIR/build.bat" <<'EOF'
@echo off
title PotolokForLife - Сборка
echo.
echo 🪟 Сборка PotolokForLife
echo ========================
echo.

REM Проверка Flutter
where flutter >nul 2>nul
if %errorlevel% neq 0 (
    echo ❌ Flutter не найден. Установите с https://flutter.dev/docs/get-started/install/windows
    pause
    exit
)

echo ✅ Flutter найден

REM Настройка Windows поддержки
flutter config --enable-windows-desktop

REM Установка зависимостей
echo 📦 Установка зависимостей...
flutter pub get

REM Сборка
echo 🔨 Сборка приложения...
flutter build windows --release

if exist "build\windows\x64\runner\Release\potolok_forlife.exe" (
    echo ✅ Сборка завершена!
    echo 📁 Файлы в: build\windows\x64\runner\Release\
) else (
    echo ❌ Сборка не удалась
)

pause
EOF

# Создание простого install.bat
cat > "$DIST_DIR/install.bat" <<'EOF'
@echo off
title PotolokForLife - Установка
echo.
echo 🪟 Установка PotolokForLife
echo ==========================
echo.

REM Проверка администратора
net session >nul 2>&1
if %errorlevel% neq 0 (
    echo 🔐 Нужны права администратора
    powershell -Command "Start-Process install.bat -Verb RunAs"
    exit
)

REM Проверка наличия приложения
if not exist "build\windows\x64\runner\Release\potolok_forlife.exe" (
    echo ❌ Сначала соберите приложение: build.bat
    pause
    exit
)

REM Копирование в Program Files
echo 📁 Копирование файлов...
xcopy /E /Y /I "build\windows\x64\runner\Release\*" "%PROGRAMFILES%\PotolokForLife\"

REM Ярлык на рабочем столе
echo 🖥️ Создание ярлыка...
powershell -Command "$WshShell = New-Object -ComObject WScript.Shell; $Shortcut = $WshShell.CreateShortcut('%USERPROFILE%\Desktop\PotolokForLife.lnk'); $Shortcut.TargetPath = '%PROGRAMFILES%\PotolokForLife\potolok_forlife.exe'; $Shortcut.Save()"

REM Добавление в uninstall
echo 🔄 Регистрация в системе...
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v DisplayName /t REG_SZ /d "PotolokForLife" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v UninstallString /t REG_SZ /d "\"%PROGRAMFILES%\PotolokForLife\uninstall.bat\"" /f

REM Создание uninstall.bat
echo @echo off > "%PROGRAMFILES%\PotolokForLife\uninstall.bat"
echo taskkill /F /IM potolok_forlife.exe 2^>nul >> "%PROGRAMFILES%\PotolokForLife\uninstall.bat"
echo rmdir /S /Q "%%PROGRAMFILES%%\PotolokForLife" >> "%PROGRAMFILES%\PotolokForLife\uninstall.bat"
echo del "%%USERPROFILE%%\Desktop\PotolokForLife.lnk" 2^>nul >> "%PROGRAMFILES%\PotolokForLife\uninstall.bat"
echo reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /f >> "%PROGRAMFILES%\PotolokForLife\uninstall.bat"
echo echo ✅ Удалено! >> "%PROGRAMFILES%\PotolokForLife\uninstall.bat"
echo pause >> "%PROGRAMFILES%\PotolokForLife\uninstall.bat"

echo.
echo ✅ Установка завершена!
echo 🚁 Запуск...
start "" "%PROGRAMFILES%\PotolokForLife\potolok_forlife.exe"
EOF

# Создание README
cat > "$DIST_DIR/README.md" <<'EOF'
# PotolokForLife - Windows версия

## 🚀 Быстрая установка

1. **Сборка**: Запустите `build.bat`
2. **Установка**: Запустите `install.bat` от имени администратора

## 📋 Требования

- Windows 10/11
- [Flutter SDK](https://flutter.dev/docs/get-started/install/windows)
- Visual Studio Build Tools (для сборки)

## 🔧 Использование

После установки программа будет доступна:
- Через ярлык на рабочем столе
- В меню Пуск
- Через `%PROGRAMFILES%\PotolokForLife\potolok_forlife.exe`

## 🗑️ Удаление

Удалите через "Программы и компоненты" или запустите `uninstall.bat` из папки установки.
EOF

# Создание архива
log_info "Создание архива..."
cd "$SCRIPT_DIR/dist"
tar -czf "potolok_forlife-windows-$(date +%Y%m%d-%H%M).tar.gz" windows/

log_success "Дистрибутив готов!"
echo ""
echo "📁 Файл: dist/potolok_forlife-windows-$(date +%Y%m%d-%H%M).tar.gz"
echo "📋 Инструкция: dist/windows/README.md"
echo ""
echo "🚀 Передача пользователю:"
echo "   1. Распаковать архив"
echo "   2. Запустить build.bat"
echo "   3. Запустить install.bat"
