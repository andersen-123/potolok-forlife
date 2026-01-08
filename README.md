# PotolokForLife - Мультиплатформенное приложение для управления коммерческими предложениями

[![Flutter](https://img.shields.io/badge/Flutter-3.19+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20Android%20%7C%20Windows-lightgrey?style=for-the-badge)](https://github.com/andersen-123/potolok-forlife)
[![Automation](https://img.shields.io/badge/Automation-Full%20Automated-brightgreen?style=for-the-badge)](README_ALL_SCRIPTS.md)

🎯 **PotolokForLife** - профессиональное мультиплатформенное приложение для управления коммерческими предложениями, созданное с использованием Flutter.

## 🚀 НОВИНКА: Полная автоматизация!

⚡ **Теперь с полной автоматизацией сборки и установки!** 
- 🐧 **Linux**: Автоматическая установка одним скриптом
- 🪟 **Windows**: Автоматическая подготовка дистрибутива
- 📱 **Android**: Автоматическая сборка APK
- 🔧 **Универсально**: Глобальные скрипты из любой директории

### ⚡ Быстрый старт с автоматизацией:

```bash
# Установка всех платформ (из любой директории)
~/potolok_build_all.sh

# Только Linux
~/potolok_build_install.sh

# Только Windows
~/potolok_build_windows.sh
```

[📖 **Полная документация по автоматизации**](README_ALL_SCRIPTS.md)

---

## ✨ Возможности

### 🖥️ Desktop (Linux/Windows)
- 🎨 Профессиональный интерфейс с боковой панелью
- 📊 Статистика в реальном времени
- 🖱️ Управление окном (развернуть/закрыть)
- 💾 Автоматические бэкапы данных
- 🔧 **Автоматическая установка и обновление**

### 📱 Mobile (Android)
- 📏 Адаптивный дизайн для всех размеров экранов
- 📱 Выдвижная боковая панель (Drawer)
- 👆 Жесты и мобильная навигация
- 📤 Bottom navigation для быстрого доступа
- 📦 **Автоматическая сборка APK**

### 🔄 Общий функционал
- 📄 Создание и управление коммерческими предложениями
- 📦 Каталог товаров и услуг с поиском и фильтрами
- 👥 Клиентская база данных (CRM)
- 📤 Экспорт в PDF и HTML с настройками шаблонов
- 📊 Статистика и отчеты
- 💾 Единая база данных SQLite
- 🤖 **Полная автоматизация процессов**

---

## 🚀 Быстрый старт (классический)

### 📋 Требования
- **Flutter SDK**: 3.10.4+ (автоматически устанавливается скриптами)
- **Linux**: Ubuntu 18.04+, Debian 10+, Fedora 30+, Arch
- **Windows**: Windows 10/11 с Visual Studio Build Tools
- **Android**: Android SDK (API 21+)

### 🐧 Linux (Автоматическая установка)
```bash
# Клонирование репозитория
git clone https://github.com/andersen-123/potolok-forlife.git
cd potolok-forlife

# Полная автоматическая установка
./auto_build_install.sh

# Или глобальный запуск
~/potolok_build_install.sh
```

### 🪟 Windows (Автоматическая подготовка)
```bash
# Подготовка дистрибутива
./auto_build_windows.sh

# Или глобальный запуск
~/potolok_build_windows.sh

# Затем на Windows:
# 1. Распаковать архив
# 2. Запустить build.bat
# 3. Запустить install.bat
```

### 📱 Android (Автоматическая сборка)
```bash
# Сборка APK
./build_mobile.sh

# или через универсальный скрипт
./build_all_platforms.sh mobile
```

---

## 📦 Сборка и распространение

### 🔄 Все платформы (рекомендуется)
```bash
# Полная автоматическая сборка всех платформ
./build_all_platforms.sh all

# Глобальный запуск
~/potolok_build_all.sh
```

### 🐧 Отдельные платформы
```bash
# Linux версия
./build_all_platforms.sh linux

# Windows дистрибутив  
./build_all_platforms.sh windows

# Android APK
./build_all_platforms.sh mobile
```

### 📁 Результаты сборки
```
dist/
├── potolok_forlife-linux.tar.gz         # Linux дистрибутив
├── potolok_forlife-windows-YYYYMMDD.tar.gz  # Windows дистрибутив
├── potolok_forlife-mobile.tar.gz        # Android APK
└── potolok_forlife-complete-YYYYMMDD.tar.gz  # Все платформы
```

---

## 📁 Структура проекта

```
potolok-forlife/
├── 🐧 Linux автоматизация
│   ├── auto_build_install.sh      # Полная автоматическая установка
│   ├── update_app.sh               # Быстрое обновление
│   └── potolok_build_install.sh   # Глобальный запуск
├── 🪟 Windows автоматизация
│   ├── auto_build_windows.sh       # Полная подготовка
│   ├── prepare_windows.sh         # Быстрая подготовка
│   └── potolok_build_windows.sh   # Глобальный запуск
├── 🔧 Универсальные скрипты
│   ├── build_all_platforms.sh     # Все платформы
│   └── potolok_build_all.sh       # Глобальная сборка
├── 📄 Документация
│   ├── README_ALL_SCRIPTS.md       # Полная документация
│   ├── README_AUTO.md             # Linux автоматизация
│   └── README_WINDOWS_AUTO.md     # Windows автоматизация
├── 📱 Исходный код
│   ├── lib/                       # Основной код приложения
│   ├── assets/                    # Ресурсы
│   └── pubspec.yaml              # Зависимости
└── 🖥️ Платформы
    ├── linux/                     # Linux конфигурация
    ├── windows/                   # Windows конфигурация
    └── android/                   # Android конфигурация
```

---

## 🎨 Адаптивный дизайн

### 🖥️ Desktop интерфейс
- **Боковая панель**: Навигация и управление
- **Основная область**: Рабочее пространство
- **Статистика**: Информационные виджеты
- **Управление окном**: Кнопки развернуть/закрыть

### 📱 Mobile интерфейс
- **Drawer**: Выдвижная боковая панель
- **Bottom Navigation**: Быстрый доступ
- **Адаптивная верстка**: Подстройка под размер экрана
- **Жесты**: Интуитивное управление

---

## 📊 Технологический стек

### 🎯 Frontend
- **Flutter 3.19+**: UI фреймворк
- **Dart 3.10+**: Язык программирования
- **Riverpod**: State management
- **Go Router**: Навигация

### 💾 Backend & Data
- **SQLite**: Локальная база данных
- **Path**: Работа с файловой системой
- **Shared Preferences**: Настройки

### 📄 Экспорт
- **PDF**: Генерация документов
- **Excel**: Импорт/экспорт данных
- **HTML**: Веб-отчеты

### 🔧 DevOps & Automation
- **Bash Scripts**: Автоматизация Linux
- **Batch Scripts**: Автоматизация Windows
- **GitHub Actions**: CI/CD (в планах)

---

## 🔧 Конфигурация

### 🏢 Настройка профиля компании
```dart
// lib/config/company_config.dart
class CompanyConfig {
  static const String name = "Название компании";
  static const String address = "Адрес";
  static const String phone = "Телефон";
  static const String email = "Email";
}
```

### 📄 Настройка шаблонов PDF
```dart
// lib/config/pdf_config.dart
class PDFConfig {
  static const String logoPath = "assets/images/logo.png";
  static const String primaryColor = "#1976D2";
  static const String secondaryColor = "#424242";
}
```

---

## 📱 Установка на устройства

### 🐧 Linux
```bash
# Автоматическая установка
./auto_build_install.sh

# Запуск приложения
potolok_forlife
# или через меню приложений
```

### 🪟 Windows
1. Скачать дистрибутив `potolok_forlife-windows-YYYYMMDD.tar.gz`
2. Распаковать архив
3. Запустить `build.bat` для сборки
4. Запустить `install.bat` для установки

### 📱 Android
1. Скачать APK файл
2. Разрешить установку из неизвестных источников
3. Установить APK
4. Запустить приложение

---

## 🤝 Вклад в разработку

### 🍴 Fork и Clone
```bash
git clone https://github.com/andersen-123/potolok-forlife.git
cd potolok-forlife
```

### 🚀 Быстрый старт для разработки
```bash
# Автоматическая установка всех зависимостей
./auto_build_install.sh

# Запуск в development режиме
flutter run

# Сборка для тестирования
flutter build linux --debug
```

### 📝 Правила контрибьюции
- Следовать [Flutter Style Guide](https://flutter.dev/docs/contributing/style-guide)
- Использовать meaningful commit messages
- Добавлять тесты для нового функционала
- Обновлять документацию

---

## 🎯 Демонстрация

### 🖥️ Desktop интерфейс
- **Профессиональный дизайн** с темной/светлой темой
- **Интуитивная навигация** через боковую панель
- **Быстрый доступ** к основным функциям
- **Адаптивная верстка** под разные разрешения

### 📱 Mobile интерфейс  
- **Современный Material Design** 3
- **Плавные анимации** и переходы
- **Оптимизация** для сенсорного управления
- **Поддержка** различных размеров экранов

---

## 📄 Лицензия

Этот проект распространяется под лицензией MIT. Подробности в файле [LICENSE](LICENSE).

---

## 📞 Поддержка

- 🌐 **GitHub**: [andersen-123/potolok-forlife](https://github.com/andersen-123/potolok-forlife)
- 🐛 **Issues**: [Сообщить о проблеме](https://github.com/andersen-123/potolok-forlife/issues)
- 📖 **Документация**: [Полная документация](README_ALL_SCRIPTS.md)
- 📧 **Email**: support@potolokforlife.com

---

## 🌟 Звезды и форки

Если этот проект был вам полезен, поставьте ⭐ звезду и сделайте 🍴 fork!

---

**🎉 PotolokForLife - профессиональное решение для управления коммерческими предложениями с полной автоматизацией!**
