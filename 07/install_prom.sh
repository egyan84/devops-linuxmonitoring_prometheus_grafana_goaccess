#!/bin/bash

# Установка Prometheus на Ubuntu для VirtualBox с пробросом портов

# Обновление системы
sudo apt update && sudo apt upgrade -y

# Установка необходимых пакетов
sudo apt install -y wget curl

# Создание пользователя для Prometheus
sudo useradd --no-create-home --shell /bin/false prometheus

# Создание директорий для Prometheus
sudo mkdir /etc/prometheus
sudo mkdir /var/lib/prometheus

# Загрузка и распаковка Prometheus
PROM_VERSION="3.5.0"  # Укажите актуальную версию
wget https://github.com/prometheus/prometheus/releases/download/v${PROM_VERSION}/prometheus-${PROM_VERSION}.linux-amd64.tar.gz
tar xvf prometheus-${PROM_VERSION}.linux-amd64.tar.gz
cd prometheus-${PROM_VERSION}.linux-amd64

# Копирование файлов Prometheus
sudo cp prometheus promtool /usr/local/bin/
sudo cp -r consoles/ console_libraries/ /etc/prometheus/
sudo cp prometheus.yml /etc/prometheus/

# Настройка прав
sudo chown -R prometheus:prometheus /etc/prometheus /var/lib/prometheus
sudo chown prometheus:prometheus /usr/local/bin/{prometheus,promtool}

# Создание systemd сервиса для Prometheus
cat <<EOF | sudo tee /etc/systemd/system/prometheus.service
[Unit]
Description=Prometheus
Wants=network-online.target
After=network-online.target

[Service]
User=prometheus
Group=prometheus
Type=simple
ExecStart=/usr/local/bin/prometheus \
    --config.file /etc/prometheus/prometheus.yml \
    --storage.tsdb.path /var/lib/prometheus/ \
    --web.console.templates=/etc/prometheus/consoles \
    --web.console.libraries=/etc/prometheus/console_libraries

[Install]
WantedBy=multi-user.target
EOF

# Запуск Prometheus
sudo systemctl daemon-reload
sudo systemctl start prometheus
sudo systemctl enable prometheus

# Проверка статуса
sudo systemctl status prometheus --no-pager

# Настройка проброса портов (для VirtualBox)
echo "Prometheus установлен и работает на порту 9090"
echo "Для доступа с локальной машины настройте проброс портов в VirtualBox:"
echo "1. Остановите виртуальную машину"
echo "2. Перейдите в Настройки VM -> Сеть -> Дополнительно -> Проброс портов"
echo "3. Добавьте правило: Имя: prometheus, Протокол: TCP, Хост: 127.0.0.1, Порт хоста: 9090, Гостевой IP: (оставьте пустым), Гостевой порт: 9090"
echo "После этого вы сможете получить доступ к Prometheus по адресу http://localhost:9090"
