#!/bin/bash

# Установка и настройка Node Exporter для сбора системных метрик

# Проверяем, что скрипт запущен от root
if [ "$(id -u)" -ne 0 ]; then
  echo "Этот скрипт должен быть запущен с правами root" >&2
  exit 1
fi

# Устанавливаем зависимости
echo "Установка необходимых пакетов..."
apt-get update
apt-get install -y wget tar

# Создаем пользователя для Node Exporter
echo "Создание пользователя node_exporter..."
useradd -rs /bin/false node_exporter

# Загружаем и распаковываем Node Exporter
echo "Загрузка Node Exporter..."
NODE_EXPORTER_VERSION="1.9.1"
wget https://github.com/prometheus/node_exporter/releases/download/v${NODE_EXPORTER_VERSION}/node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz
tar xvfz node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64.tar.gz
cp node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64/node_exporter /usr/local/bin/
chown node_exporter:node_exporter /usr/local/bin/node_exporter
rm -rf node_exporter-${NODE_EXPORTER_VERSION}.linux-amd64*

# Создаем systemd сервис
echo "Создание systemd сервиса..."
cat <<EOF > /etc/systemd/system/node_exporter.service
[Unit]
Description=Node Exporter
After=network.target

[Service]
User=node_exporter
Group=node_exporter
Type=simple
ExecStart=/usr/local/bin/node_exporter \
  --collector.cpu \
  --collector.diskstats \
  --collector.filesystem \
  --collector.loadavg \
  --collector.meminfo \
  --collector.netdev \
  --collector.stat

[Install]
WantedBy=multi-user.target
EOF

# Включаем и запускаем сервис
echo "Запуск Node Exporter..."
systemctl daemon-reload
systemctl enable node_exporter
systemctl start node_exporter

# Проверяем статус
echo "Проверка статуса службы..."
systemctl status node_exporter --no-pager

# Настраиваем Prometheus для сбора метрик
echo "Настройка Prometheus для работы с Node Exporter..."
if [ -f /etc/prometheus/prometheus.yml ]; then
  if ! grep -q "node_exporter" /etc/prometheus/prometheus.yml; then
    sed -i '/scrape_configs:/a \
  - job_name: '"'node'"'\
    static_configs:\
      - targets: ['"'localhost:9100'"']' /etc/prometheus/prometheus.yml
    systemctl restart prometheus
  fi
else
  echo "Файл /etc/prometheus/prometheus.yml не найден. Prometheus не настроен для работы с Node Exporter."
fi

# Проверяем доступность метрик
echo "Проверка доступности метрик..."
curl -s http://localhost:9100/metrics | head -n 20

echo -e "\nУстановка завершена!\n"
echo "Node Exporter работает на порту 9100"
echo "Метрики доступны по адресу: http://localhost:9100/metrics"
echo "Для добавления в Grafana используйте следующие основные метрики:"
echo -e "\nCPU Usage:"
echo "100 - (avg by (instance) (irate(node_cpu_seconds_total{mode=\"idle\"}[5m])) * 100"
echo -e "\nMemory Usage:"
echo "node_memory_MemTotal_bytes - node_memory_MemAvailable_bytes"
echo -e "\nDisk Space:"
echo "node_filesystem_avail_bytes{mountpoint=\"/\"}"
echo -e "\nDisk I/O:"
echo "irate(node_disk_read_bytes_total[5m])"
echo "irate(node_disk_written_bytes_total[5m])"
