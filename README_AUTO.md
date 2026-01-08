# PotolokForLife - Автоматическая сборка и установка

## 🚀 Быстрый старт

### Полная автоматическая установка (первый раз)
```bash
cd /home/ander/CascadeProjects/potolok_forlife
./auto_build_install.sh
```

### Быстрое обновление
```bash
cd /home/ander/CascadeProjects/potolok_forlife
./update_app.sh
```

## 📋 Скрипты

### `auto_build_install.sh`
Полный автоматический скрипт, который выполняет:
1. Проверку архитектуры системы
2. Установку Flutter SDK (если отсутствует)
3. Обновление Flutter до последней версии
4. Настройку Linux-платформы
5. Установку зависимостей проекта
6. Сборку приложения в release режиме
7. Установку приложения в систему
8. Проверку корректности установки
9. Очистку временных файлов

### `update_app.sh`
Скрипт быстрого обновления:
1. Останавливает запущенное приложение
2. Пересобирает проект
3. Копирует новые файлы в директорию установки
4. Обновляет права доступа

## 🛠️ Ручное управление

### Переустановка приложения
```bash
# Удаление старой версии
cd /home/ander/Applications/potolok_forlife
./uninstall.sh

# Повторная установка
cd /home/ander/CascadeProjects/potolok_forlife
./auto_build_install.sh
```

### Только сборка без установки
```bash
cd /home/ander/CascadeProjects/potolok_forlife
export PATH="$PATH:$HOME/flutter/bin"
flutter build linux --release
```

## 📂 Структура файлов

- **Исходный код**: `/home/ander/CascadeProjects/potolok_forlife/`
- **Установленное приложение**: `/home/ander/Applications/potolok_forlife/`
- **Данные приложения**: `~/.local/share/potolok_forlife/`
- **Flutter SDK**: `/home/ander/flutter/`
- **Ярлык приложения**: `~/.local/share/applications/potolok_forlife.desktop`

## 🔧 Запуск приложения

- **Через меню**: Найти "PotolokForLife"
- **Через терминал**: `/home/ander/Applications/potolok_forlife/potolok_forlife`

## ⚠️ Важные замечания

1. **Первый запуск**: Скрипт `auto_build_install.sh` автоматически установит Flutter SDK если он отсутствует
2. **Права доступа**: Скрипты автоматически устанавливают нужные права
3. **Обновления**: Используйте `update_app.sh` для быстрых обновлений без переустановки
4. **Очистка**: Временные файлы автоматически удаляются после установки

## 🐞 Решение проблем

### Проблема: "Command not found: flutter"
```bash
export PATH="$PATH:$HOME/flutter/bin"
echo 'export PATH="$PATH:$HOME/flutter/bin"' >> ~/.bashrc
source ~/.bashrc
```

### Проблема: "Permission denied"
```bash
chmod +x /home/ander/CascadeProjects/potolok_forlife/*.sh
```

### Проблема: Приложение не запускается
```bash
# Переустановите приложение
cd /home/ander/CascadeProjects/potolok_forlife
./auto_build_install.sh
```

## 📞 Поддержка

- **GitHub**: https://github.com/your-repo/potolok_forlife
- **Issues**: https://github.com/your-repo/potolok_forlife/issues

---

🎉 **Приятного использования PotolokForLife!**
