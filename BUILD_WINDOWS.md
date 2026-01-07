# PotolokForLife - Инструкции по созданию Windows версии

## 🪟 Создание Windows версии на Linux

### 📋 Требования:
- **Flutter** с поддержкой Windows desktop
- **Wine** для тестирования (опционально)
- **Windows SDK** (для финальной сборки)

### 🚀 Способ 1: Использование Wine (для тестирования)

```bash
# Установка Wine (Ubuntu/Debian)
sudo apt update
sudo apt install wine64-development

# Запуск сборки под Wine
wine flutter build windows --release
```

### 🚀 Способ 2: Подготовка дистрибутива

```bash
# Создание скрипта для Windows
chmod +x build_windows.sh

# Создание архива для Windows
mkdir -p dist/windows
cp build_windows.sh dist/windows/
cp INSTALL_LINUX.md dist/windows/
cp README_V2.md dist/windows/README_WINDOWS.md

# Создание архива
tar -czf potolok_forlife-windows-prep.tar.gz dist/windows/
```

### 🚀 Способ 3: Сборка через Cross-compilation (требует настройки)

```bash
# Установка необходимых пакетов
sudo apt update
sudo apt install clang cmake ninja-build pkg-config libgtk-3-dev liblzma-dev libstdc++-12-dev

# Настройка Flutter для Windows
flutter config --enable-windows-desktop
flutter doctor

# Создание Windows окружения
mkdir -p build/windows
flutter build windows --release
```

---

## 📦 Структура дистрибутива

```
dist/windows/
├── build_windows.sh          # Скрипт сборки для Windows
├── install.bat              # Установщик для Windows
├── uninstall.bat            # Деинсталлятор для Windows
├── README_WINDOWS.md         # Инструкция для Windows
├── INSTALL_LINUX.md          # Инструкция для Linux
└── README_V2.md            # Общее описание
```

---

## 🔄 Интеграция с CI/CD

### GitHub Actions:
```yaml
name: Build Windows
on: [push, pull_request]
jobs:
  build-windows:
    runs: windows-latest
    steps:
      - uses: actions/checkout@v3
      - uses: subosito/flutter-action@v2
        with:
          flutter-version: '3.19.0'
          target: windows
          release: true
```

---

## 🎯 Рекомендации

1. **Тестируйте на Wine** перед распространением
2. **Создайте отдельный репозиторий** для Windows сборок
3. **Используйте GitHub Actions** для автоматической сборки
4. **Проверяйте совместимость** с разными версиями Windows

---

## 📞 Поддержка

- **Windows документация Flutter**: https://flutter.dev/docs/deployment/windows
- **Cross-compilation**: https://flutter.dev/docs/deployment/windows#create-a-windows-desktop-app
- **Wine FAQ**: https://wiki.winehq.org/FAQ
