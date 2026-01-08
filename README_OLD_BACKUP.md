# PotolokForLife - Мультиплатформенное приложение для управления коммерческими предложениями

[![Flutter](https://img.shields.io/badge/Flutter-3.19+-02569B?style=for-the-badge&logo=flutter&logoColor=white)](https://flutter.dev)
[![Dart](https://img.shields.io/badge/Dart-3.10+-0175C2?style=for-the-badge&logo=dart&logoColor=white)](https://dart.dev)
[![License](https://img.shields.io/badge/License-MIT-green?style=for-the-badge)](LICENSE)
[![Platform](https://img.shields.io/badge/Platform-Linux%20%7C%20Android%20%7C%20Windows-lightgrey?style=for-the-badge)](https://github.com/your-repo/potolok_forlife)

🎯 **PotolokForLife** - профессиональное мультиплатформенное приложение для управления коммерческими предложениями, созданное с использованием Flutter.

## ✨ Возможности

### 🖥️ Desktop (Linux/Windows)
- 🎨 Профессиональный интерфейс с боковой панелью
- 📊 Статистика в реальном времени
- 🖱️ Управление окном (развернуть/закрыть)
- 💾 Автоматические бэкапы данных

### 📱 Mobile (Android)
- 📏 Адаптивный дизайн для всех размеров экранов
- 📱 Выдвижная боковая панель (Drawer)
- 👆 Жесты и мобильная навигация
- 📤 Bottom navigation для быстрого доступа

### 🔄 Общий функционал
- 📄 Создание и управление коммерческими предложениями
- 📦 Каталог товаров и услуг с поиском и фильтрами
- 👥 Клиентская база данных (CRM)
- 📤 Экспорт в PDF и HTML с настройками шаблонов
- 📊 Статистика и отчеты
- 💾 Единая база данных SQLite

## 🚀 Быстрый старт

### Требования
- **Flutter**: 3.19+
- **Dart**: 3.10+
- **Android SDK**: API 24+ (для Android)
- **Linux**: Ubuntu 18.04+ / Debian 10+ / Fedora 30+

### Установка зависимостей
```bash
flutter pub get
```

### Запуск
```bash
# Desktop (Linux)
flutter run -d linux

# Desktop (Windows)
flutter run -d windows

# Mobile (Android)
flutter run -d android
```

## 📦 Сборка и распространение

### Все платформы
```bash
./build_all.sh
```

### Отдельные платформы
```bash
# Linux
./build_linux.sh

# Android
./build_mobile.sh

# Windows (требует Windows окружения)
./build_windows.sh
```

## 📁 Структура проекта

```
lib/
├── core/                    # Основная логика
│   ├── providers/           # State management (Riverpod)
│   ├── utils/              # Утилиты и хелперы
│   └── widgets/            # Переиспользуемые виджеты
├── data/                   # Данные и сервисы
│   ├── models/             # Модели данных
│   └── services/           # Сервисы (БД, экспорт)
├── screens/                # Экраны приложения
└── main.dart              # Точка входа

dist/                      # Дистрибутивы
├── linux/                 # Linux версия
├── mobile/                # Android версия
└── windows/               # Windows версия
```

## 🎨 Адаптивный дизайн

Приложение автоматически адаптируется под тип устройства:

- **Desktop** (>1024px): Фиксированная боковая панель (250px)
- **Tablet** (768-1024px): Компромиссная боковая панель (200px)
- **Mobile** (<768px): Выдвижная боковая панель + bottom navigation

## 📊 Технологический стек

- **Frontend**: Flutter 3.19+ (Dart 3.10+)
- **State Management**: Riverpod
- **Navigation**: GoRouter
- **Database**: SQLite (sqflite)
- **Desktop**: window_manager
- **Mobile**: share_plus, file_picker
- **Export**: pdf, html

## 🔧 Конфигурация

### Настройка профиля компании
1. Откройте приложение
2. Перейдите в **Настройки**
3. Выберите **Профиль компании**
4. Заполните информацию о вашей компании

### Настройка шаблонов PDF
1. В настройках выберите **Шаблоны PDF**
2. Настройте шапку и футер документов
3. Сохраните изменения

## 📱 Установка на устройства

### Linux
```bash
# Распаковать и установить
tar -xzf potolok_forlife-linux.tar.gz
./install.sh
```

### Android
```bash
# Установка APK
adb install app-release.apk

# Или через QR код
# Наведите камеру на install-qr.png
```

### Windows
```bash
# Распаковать и запустить установщик
tar -xzf potolok_forlife-windows-prep.tar.gz
./build_windows.sh  # на Windows компьютере
```

## 🤝 Вклад в разработку

1. Fork репозитория
2. Создайте ветку (`git checkout -b feature/AmazingFeature`)
3. Внесите изменения (`git commit -m 'Add some AmazingFeature'`)
4. Отправьте в репозиторий (`git push origin feature/AmazingFeature`)
5. Откройте Pull Request

## 📄 Лицензия

Этот проект распространяется под лицензией MIT. Подробности в файле [LICENSE](LICENSE).

## 📞 Поддержка

- 🌐 **Сайт**: https://potolokforlife.com
- 📧 **Email**: support@potolokforlife.com
- 🐛 **Issues**: [GitHub Issues](https://github.com/your-repo/potolok_forlife/issues)
- 📚 **Документация**: [Wiki](https://github.com/your-repo/potolok_forlife/wiki)

## 🎯 Демонстрация

### Desktop интерфейс
- Профессиональная боковая панель
- Управление окном
- Статистика в реальном времени

### Mobile интерфейс
- Адаптивный дизайн
- Выдвижная боковая панель
- Мобильная навигация

---

**PotolokForLife** - создавайте коммерческие предложения эффективно на всех платформах! 🚀

Made with ❤️ by [PotolokForLife Team](https://potolokforlife.com)
