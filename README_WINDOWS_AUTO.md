# PotolokForLife - Автоматическая подготовка Windows версии

## 🚀 Быстрый старт

### Полная автоматическая подготовка
```bash
# Из любой директории
~/potolok_build_windows.sh

# Или из директории проекта
cd /home/ander/CascadeProjects/potolok_forlife
./auto_build_windows.sh
```

### Быстрая подготовка дистрибутива
```bash
cd /home/ander/CascadeProjects/potolok_forlife
./prepare_windows.sh
```

## 📋 Скрипты для Windows

### `auto_build_windows.sh`
Полный автоматический скрипт, который выполняет:
1. Проверку и установку Flutter SDK
2. Настройку Windows-платформы
3. Установку зависимостей проекта
4. Попытку сборки Windows версии
5. Создание полного дистрибутива с инструкциями
6. Подготовку bat-файлов для Windows
7. Создание архива для распространения

### `prepare_windows.sh`
Быстрая подготовка дистрибутива:
1. Копирование исходного кода
2. Создание простых bat-файлов
3. Создание README для пользователя
4. Упаковка в архив

### `potolok_build_windows.sh`
Глобальный скрипт для запуска из любой директории

## 📦 Структура дистрибутива

После выполнения скриптов создается структура:

```
dist/windows/
├── source/                  # Исходный код проекта
│   ├── lib/
│   ├── assets/
│   ├── pubspec.yaml
│   └── .metadata
├── build.bat               # Скрипт сборки для Windows
├── install.bat             # Установщик для Windows
├── build_windows.bat       # Расширенный скрипт сборки
├── README.md               # Краткая инструкция
├── README_WINDOWS.md       # Подробная инструкция
└── BUILD_WINDOWS.md        # Техническая документация
```

## 🪟 Инструкция для конечного пользователя Windows

### Шаг 1: Подготовка окружения
1. Установить [Flutter SDK](https://flutter.dev/docs/get-started/install/windows)
2. Установить [Visual Studio Build Tools](https://visualstudio.microsoft.com/visual-cpp-build-tools/)
3. Перезапустить командную строку

### Шаг 2: Сборка приложения
```cmd
# Распаковать архив
# Перейти в папку windows
build.bat
```

### Шаг 3: Установка
```cmd
install.bat
```

## 🔧 Возможности автоматических скриптов

### Полная автоматизация (`auto_build_windows.sh`):
- ✅ Проверка архитектуры системы
- ✅ Автоматическая установка Flutter
- ✅ Настройка Windows-платформы
- ✅ Установка зависимостей
- ✅ Попытка кросс-компиляции
- ✅ Создание профессиональных bat-файлов
- ✅ Подготовка документации
- ✅ Создание инсталлятора
- ✅ Создание деинсталлятора
- ✅ Упаковка в архив

### Быстрая подготовка (`prepare_windows.sh`):
- ✅ Копирование исходного кода
- ✅ Создание простых bat-файлов
- ✅ Базовая документация
- ✅ Упаковка в архив

## 📂 Пути и файлы

- **Исходный код**: `/home/ander/CascadeProjects/potolok_forlife/`
- **Дистрибутив**: `/home/ander/CascadeProjects/potolok_forlife/dist/windows/`
- **Архив**: `dist/potolok_forlife-windows-YYYYMMDD.tar.gz`
- **Flutter SDK**: `/home/ander/flutter/`

## 🎯 Сценарии использования

### Для разработчика:
```bash
# Полная подготовка с проверкой
./auto_build_windows.sh

# Быстрая подготовка для тестов
./prepare_windows.sh
```

### Для распространения:
1. Запустить `./auto_build_windows.sh`
2. Передать архив `potolok_forlife-windows-YYYYMMDD.tar.gz`
3. Пользователь распаковывает и следует инструкции

### Для CI/CD:
```bash
# В GitHub Actions или GitLab CI
- name: Prepare Windows distributive
  run: ./prepare_windows.sh
  
- name: Upload artifacts
  uses: actions/upload-artifact@v3
  with:
    name: windows-distributive
    path: dist/potolok_forlife-windows-*.tar.gz
```

## 🔍 Проверка результата

После выполнения скриптов проверьте:
```bash
# Проверка наличия архива
ls -la dist/potolok_forlife-windows-*.tar.gz

# Проверка содержимого дистрибутива
ls -la dist/windows/

# Проверка bat-файлов
ls -la dist/windows/*.bat
```

## 🐞 Решение проблем

### Проблема: "Flutter не найден"
Скрипт автоматически установит Flutter SDK

### Проблема: "Ошибка сборки Windows"
- Требуется Windows окружение для финальной сборки
- Скрипт подготовит дистрибутив для сборки на Windows

### Проблема: "Нет прав доступа"
```bash
chmod +x /home/ander/CascadeProjects/potolok_forlife/*.sh
chmod +x /home/ander/potolok_build_windows.sh
```

## 📞 Поддержка

- **GitHub**: https://github.com/your-repo/potolok_forlife
- **Issues**: https://github.com/your-repo/potolok_forlife/issues
- **Документация**: https://docs.potolokforlife.com

---

🎉 **Windows дистрибутив готов к распространению!**
