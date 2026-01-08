#!/bin/bash

# Windows установщик PotolokForLife
# Создает инсталлятор для Windows с тем же функционалом

set -e

echo "🪟 Создание Windows версии PotolokForLife..."

# Проверка окружения
if [[ "$OSTYPE" != "msys" ]] && [[ "$OSTYPE" != "win32" ]]; then
    echo "❌ Ошибка: Этот скрипт должен запускаться в Windows (Git Bash, WSL, или MSYS2)"
    echo "Используйте: ./build_windows.sh на Windows компьютере"
    exit 1
fi

# Создание директории
DIST_DIR="dist/windows"
mkdir -p "$DIST_DIR"

echo "📦 Сборка Windows версии..."

# Проверка наличия Flutter
if ! command -v flutter &> /dev/null; then
    echo "❌ Ошибка: Flutter не найден"
    echo "Установите Flutter: https://flutter.dev/docs/get-started/install/windows"
    exit 1
fi

# Сборка Windows приложения
echo "🔨 Сборка исполняемого файла..."
flutter build windows --release

if [ $? -ne 0 ]; then
    echo "❌ Ошибка сборки Windows приложения"
    exit 1
fi

# Проверка наличия собранного файла
if [ ! -f "build/windows/x64/runner/Release/potolok_forlife.exe" ]; then
    echo "❌ Ошибка: Исполняемый файл не найден"
    exit 1
fi

echo "📁 Копирование файлов..."
mkdir -p "$DIST_DIR/app"

# Копирование исполняемого файла
cp -r "build/windows/x64/runner/Release/"* "$DIST_DIR/app/"

# Копирование данных Flutter
if [ -d "build/windows/x64/runner/Release/data" ]; then
    cp -r "build/windows/x64/runner/Release/data/"* "$DIST_DIR/app/"
fi

# Создание .desktop файла для Windows
cat > "$DIST_DIR/potolok_forlife.desktop" <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=PotolokForLife
Comment=Программа для управления коммерческими предложениями
Exec=$PWD/app/potolok_forlife.exe
Icon=$PWD/app/potolok_forlife.ico
Terminal=false
Categories=Office;Finance;
StartupNotify=true
EOF

# Создание инсталлятора
cat > "$DIST_DIR/install.bat" <<'EOF'
@echo off
title PotolokForLife - Установка
echo.
echo 🪟 Установка PotolokForLife для Windows...
echo.

REM Проверка прав администратора
net session >nul 2>&1
findstr /i "ADMIN_RIGHTS" >nul
if %errorlevel% neq 0 (
    echo 🔐 Запуск от имени администратора...
    powershell -Command "Start-Process install.bat -Verb RunAs"
    exit /b
)

REM Создание директории программы
if not exist "%PROGRAMFILES%\PotolokForLife" (
    mkdir "%PROGRAMFILES%\PotolokForLife"
)

REM Копирование файлов
echo 📁 Копирование файлов программы...
xcopy /E /Y app\* "%PROGRAMFILES%\PotolokForLife\"

REM Создание ярлыка на рабочем столе
echo 🖥️ Создание ярлыка на рабочем столе...
powershell -Command "$WshShell = New-Object -ComObject WScript.Shell; $WshShell.CreateShortcut('%PROGRAMFILES%\PotolokForLife\potolok_forlife.exe', '%USERPROFILE%\Desktop\PotolokForLife.lnk', '%PROGRAMFILES%\PotolokForLife', '', '', 0)"

REM Создание записи в реестре для автозапуска (опционально)
echo 🔄 Добавление в меню "Программы и компоненты"...
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v DisplayName /t REG_SZ /d "PotolokForLife" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v DisplayVersion /t REG_SZ /d "1.0" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v Publisher /t REG_SZ /d "PotolokForLife" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v InstallLocation /t REG_SZ /d "%PROGRAMFILES%\PotolokForLife" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v NoModify /t REG_SZ /d "1" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v NoRepair /t REG_SZ /d "1" /f
reg add "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /v NoRemove /t REG_SZ /d "1" /f

echo.
echo ✅ PotolokForLife успешно установлена!
echo.
echo 📁 Расположение: %PROGRAMFILES%\PotolokForLife\
echo 🖥️ Ярлык создан на рабочем столе
echo.
echo 🚀 Запуск программы...
start "" "%PROGRAMFILES%\PotolokForLife\potolok_forlife.exe"
EOF

# Создание деинсталлятора
cat > "$DIST_DIR/uninstall.bat" <<'EOF'
@echo off
title PotolokForLife - Удаление
echo.
echo 🗑️ Удаление PotolokForLife...
echo.

REM Проверка прав администратора
net session >nul 2>&1
findstr /i "ADMIN_RIGHTS" >nul
if %errorlevel% neq 0 (
    echo 🔐 Запуск от имени администратора...
    powershell -Command "Start-Process uninstall.bat -Verb RunAs"
    exit /b
)

REM Закрытие программы
taskkill /F /IM potolok_forlife.exe 2>nul

REM Удаление файлов
echo 🗑️ Удаление файлов программы...
rmdir /S /Q "%PROGRAMFILES%\PotolokForLife"

REM Удаление ярлыка
del "%USERPROFILE%\Desktop\PotolokForLife.lnk" 2>nul

REM Удаление записи из реестра
reg delete "HKLM\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\PotolokForLife" /f

echo.
echo ✅ PotolokForLife полностью удалена!
echo.
pause
EOF

# Создание README для Windows
cat > "$DIST_DIR/README_WINDOWS.md" <<'EOF'
# PotolokForLife для Windows
==========================

🪟 УСТАНОВКА
------------

### 🚀 Быстрая установка:
1. Распакуйте архив
2. Запустите \`install.bat\` от имени администратора
3. Следуйте инструкциям на экране

### 📋 Ручная установка:
1. Распакуйте архив в \`C:\\PotolokForLife\`
2. Запустите \`potolok_forlife.exe\`
3. Программа автоматически создаст необходимые файлы

## ✅ ФУНКЦИИ

### 🖥️ Desktop интерфейс:
- Профессиональная боковая панель
- Управление окном (развернуть/закрыть)
- Статистика в реальном времени

### 📱 Мобильная адаптация:
- Автоматическое определение размера экрана
- Адаптивная боковая панель
- Оптимизация для планшетов

### 📊 Основные возможности:
- Управление коммерческими предложениями
- Каталог товаров и услуг
- Клиентская база данных
- Экспорт PDF и HTML
- Импорт из Excel

## 🗑️ УДАЛЕНИЕ

Запустите \`uninstall.bat\` от имени администратора для полного удаления.

## 📞 ПОДДЕРЖКА

- Сайт: https://potolokforlife.com
- GitHub: https://github.com/your-repo/potolok_forlife
- Поддержка: support@potolokforlife.com

## 📄 ЛИЦЕНЗИЯ

Лицензия MIT. Полная информация в файле LICENSE.
EOF

# Создание архива
echo "🗜️ Создание дистрибутива..."
cd dist
tar -czf potolok_forlife-windows.tar.gz windows/

echo ""
echo "✅ Windows версия создана!"
echo ""
echo "📁 Дистрибутив: dist/potolok_forlife-windows.tar.gz"
echo "📋 Инструкция: dist/windows/README_WINDOWS.md"
echo "📦 Установщик: dist/windows/install.bat"
echo "🗑️ Деинсталлятор: dist/windows/uninstall.bat"
echo ""
echo "🚀 Для установки на Windows:"
echo "   1. Распакуйте архив"
echo "   2. Запустите install.bat от имени администратора"
echo "   3. Следуйте инструкциям"
