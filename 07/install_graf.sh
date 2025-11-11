#!/bin/bash

# Установка Grafana на Ubuntu для VirtualBox с пробросом портов (исправленная версия)

# Обновление системы
sudo apt update && sudo apt upgrade -y

# Установка зависимостей
sudo apt install -y wget adduser libfontconfig1

# Загрузка и установка Grafana
GRAFANA_VERSION="12.1.0"  # Укажите актуальную версию
wget https://dl.grafana.com/oss/release/grafana_${GRAFANA_VERSION}_amd64.deb
sudo dpkg -i grafana_${GRAFANA_VERSION}_amd64.deb

# Установка зависимостей, которые могли быть пропущены
sudo apt-get install -f -y

# Запуск Grafana
sudo systemctl start grafana-server
sudo systemctl enable grafana-server

# Проверка статуса
sudo systemctl status grafana-server --no-pager

# Настройка проброса портов (для VirtualBox)
echo "Grafana установлена и работает на порту 3000"
echo "Для доступа с локальной машины настройте проброс портов в VirtualBox:"
echo "1. Остановите виртуальную машину"
echo "2. Перейдите в Настройки VM -> Сеть -> Дополнительно -> Проброс портов"
echo "3. Добавьте правило: Имя: grafana, Протокол: TCP, Хост: 127.0.0.1, Порт хоста: 3000, Гостевой IP: (оставьте пустым), Гостевой порт: 3000"
echo "После этого вы сможете получить доступ к Grafana по адресу http://localhost:3000"
echo "Логин по умолчанию: admin, пароль: admin (при первом входе нужно будет изменить пароль)"
