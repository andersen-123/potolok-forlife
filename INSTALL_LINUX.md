# Установка PotolokForLife на Linux

## 📋 Системные требования
- **ОС**: Linux (Ubuntu 18.04+, Debian 10+, Fedora 30+, Arch Linux)
- **Архитектура**: x64
- **Память**: минимум 512 MB RAM
- **Место на диске**: 100 MB свободного пространства

## 🚀 Способ 1: Быстрая установка (рекомендуется)

### Шаг 1: Скачайте архив
```bash
wget https://github.com/your-repo/potolok_forlife/releases/latest/download/potolok_forlife-linux.tar.gz
```

### Шаг 2: Распакуйте архив
```bash
tar -xzf potolok_forlife-linux.tar.gz
cd potolok_forlife
```

### Шаг 3: Запустите установщик
```bash
chmod +x install.sh
./install.sh
```

### Шаг 4: Запустите приложение
```bash
# Через меню приложений найдите "PotolokForLife"
# Или через терминал:
potolok_forlife
```

---

## 🔧 Способ 2: Ручная установка

### Шаг 1: Создайте директорию приложения
```bash
sudo mkdir -p /opt/potolok_forlife
```

### Шаг 2: Скопируйте файлы приложения
```bash
sudo cp -r potolok_forlife/* /opt/potolok_forlife/
sudo chmod +x /opt/potolok_forlife/potolok_forlife
```

### Шаг 3: Создайте .desktop файл для меню приложений
```bash
sudo tee /usr/share/applications/potolok_forlife.desktop > /dev/null <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=PotolokForLife
Comment=Программа для управления коммерческими предложениями
Exec=/opt/potolok_forlife/potolok_forlife
Icon=potolok_forlife
Terminal=false
Categories=Office;Finance;
StartupNotify=true
EOF
```

### Шаг 4: Установите иконку (если есть)
```bash
sudo cp potolok_forlife.png /usr/share/icons/hicolor/256x256/apps/ 2>/dev/null || true
sudo gtk-update-icon-cache /usr/share/icons/hicolor/ 2>/dev/null || true
```

### Шаг 5: Обновите базу данных приложений
```bash
update-desktop-database /usr/share/applications/
```

---

## 🏠 Способ 3: Установка для текущего пользователя (без sudo)

### Шаг 1: Создайте директорию в home
```bash
mkdir -p ~/Applications/potolok_forlife
```

### Шаг 2: Скопируйте файлы
```bash
cp -r potolok_forlife/* ~/Applications/potolok_forlife/
chmod +x ~/Applications/potolok_forlife/potolok_forlife
```

### Шаг 3: Создайте .desktop файл
```bash
mkdir -p ~/.local/share/applications
tee ~/.local/share/applications/potolok_forlife.desktop > /dev/null <<EOF
[Desktop Entry]
Version=1.0
Type=Application
Name=PotolokForLife
Comment=Программа для управления коммерческими предложениями
Exec=~/Applications/potolok_forlife/potolok_forlife
Icon=applications-office
Terminal=false
Categories=Office;Finance;
StartupNotify=true
EOF
```

### Шаг 4: Обновите базу данных
```bash
update-desktop-database ~/.local/share/applications/
```

---

## ✅ Проверка установки

### Проверка запуска через терминал:
```bash
# Для системной установки
/opt/potolok_forlife/potolok_forlife

# Для пользовательской установки
~/Applications/potolok_forlife/potolok_forlife
```

### Проверка в меню приложений:
1. Откройте меню приложений
2. Введите в поиске "PotolokForLife"
3. Кликните на иконку приложения

---

## 🔧 Решение проблем

### Проблема: "Permission denied"
```bash
chmod +x /opt/potolok_forlife/potolok_forlife
# или
chmod +x ~/Applications/potolok_forlife/potolok_forlife
```

### Проблема: "Command not found"
Добавьте в PATH:
```bash
echo 'export PATH=$PATH:/opt/potolok_forlife' >> ~/.bashrc
source ~/.bashrc
```

### Проблема: Нет иконки в меню
```bash
sudo gtk-update-icon-cache /usr/share/icons/hicolor/
# или для пользовательской установки
cp potolok_forlife.png ~/.local/share/icons/
```

### Проблема: База данных не открывается
```bash
# Проверьте права доступа к директории
ls -la ~/.local/share/potolok_forlife/
# Если нужно, создайте директорию
mkdir -p ~/.local/share/potolok_forlife
```

---

## 🗂️ Структура файлов после установки

### Системная установка:
```
/opt/potolok_forlife/
├── potolok_forlife          # Исполняемый файл
├── data/                   # Данные приложения
├── lib/                    # Библиотеки
└── potolok_forlife.desktop  # Ярлык

/usr/share/applications/
└── potolok_forlife.desktop # Меню приложений

/usr/share/icons/hicolor/256x256/apps/
└── potolok_forlife.png     # Иконка (если есть)
```

### Пользовательская установка:
```
~/Applications/potolok_forlife/
├── potolok_forlife          # Исполняемый файл
├── data/                   # Данные приложения
└── lib/                    # Библиотеки

~/.local/share/applications/
└── potolok_forlife.desktop # Меню приложений

~/.local/share/icons/
└── potolok_forlife.png     # Иконка (если есть)
```

---

## 🔄 Обновление приложения

### Для системной установки:
```bash
sudo systemctl stop potolok_forlife 2>/dev/null || true
sudo cp -r potolok_forlife-new/* /opt/potolok_forlife/
sudo systemctl start potolok_forlife 2>/dev/null || true
```

### Для пользовательской установки:
```bash
pkill potolok_forlife 2>/dev/null || true
cp -r potolok_forlife-new/* ~/Applications/potolok_forlife/
~/Applications/potolok_forlife/potolok_forlife &
```

---

## 🗑️ Удаление приложения

### Системная установка:
```bash
sudo rm -rf /opt/potolok_forlife
sudo rm -f /usr/share/applications/potolok_forlife.desktop
sudo rm -f /usr/share/icons/hicolor/256x256/apps/potolok_forlife.png
sudo gtk-update-icon-cache /usr/share/icons/hicolor/
```

### Пользовательская установка:
```bash
rm -rf ~/Applications/potolok_forlife
rm -f ~/.local/share/applications/potolok_forlife.desktop
rm -f ~/.local/share/icons/potolok_forlife.png
```

---

## 📞 Поддержка

- **GitHub**: https://github.com/your-repo/potolok_forlife
- **Issues**: https://github.com/your-repo/potolok_forlife/issues
- **Документация**: https://github.com/your-repo/potolok_forlife/wiki

---

## 📄 Лицензия

Это программное обеспечение распространяется под лицензией MIT. Подробности в файле LICENSE.
