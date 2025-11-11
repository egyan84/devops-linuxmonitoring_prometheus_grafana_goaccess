#!/bin/bash

# Проверка на отсутствие аргументов
if [ "$#" -ne 0 ]; then
    echo "Ошибка: Скрипт не должен принимать параметры" >&2
    exit 1
fi

# Проверка прав root
if [ "$(id -u)" -ne 0 ]; then
  echo "Ошибка: Этот скрипт должен быть запущен с правами root!" >&2
  echo "Используйте: sudo ./main.sh" >&2
  exit 1
fi

METRICS_HTML="/var/www/metrics/metrics.html"

chmod -R 755 /var/www/metrics/
chown -R www-data:www-data /var/www/metrics/
chown www-data:www-data /var/www/metrics/metrics.html
chmod 644 /var/www/metrics/metrics.html

while true; do
    # Получение метрик
    CPU_IDLE=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}')
    RAM_TOTAL=$(free | grep "Mem:" | awk '{print $2}')
    RAM_USED=$(free | grep "Mem:" | awk '{print $3}')
    DISK_TOTAL=$(df | grep "/$" | awk '{print $2}')
    DISK_USED=$(df | grep "/$" | awk '{print $4}')

    # Обработка CPU_IDLE
    if ! [[ "$CPU_IDLE" =~ ^[0-9.]+$ ]]; then
        CPU_IDLE="100.0"
    fi

    cat << EOF > "$METRICS_HTML"
# HELP cpu_idle Total CPU idle time (percentage)
# TYPE cpu_idle gauge
cpu_idle $CPU_IDLE
# HELP ram_used Used RAM (in KB)
# TYPE ram_used gauge
ram_used $RAM_USED
# HELP ram_total Total RAM (in KB)
# TYPE ram_total gauge
ram_total $RAM_TOTAL
# HELP disk_total Total disk space (in KB)
# TYPE disk_total gauge
disk_total $DISK_TOTAL
# HELP disk_used Used disk space (in KB)
# TYPE disk_used gauge
disk_used $DISK_USED
EOF

    sleep 3
done

