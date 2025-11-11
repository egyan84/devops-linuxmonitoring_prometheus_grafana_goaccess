#!/bin/bash

# Основной скрипт для последовательной установки Prometheus, Grafana и Node Exporter (требует root)

# Проверка прав root
if [ "$(id -u)" -ne 0 ]; then
  echo "Ошибка: Этот скрипт должен быть запущен с правами root!" >&2
  echo "Используйте: sudo ./main.sh" >&2
  exit 1
fi

# Установка утилиты stress для тестирования системы
echo "Установка утилиты stress..."
apt-get update
apt-get install -y stress
echo "Утилита stress установлена. Пример использования: stress --cpu 2 --timeout 30s"

# Список скриптов для выполнения
SCRIPTS=(
  "./install_prom.sh"
  "./install_graf.sh"
  "./install_node.sh"
)

# Функция запуска скрипта
run_script() {
  local script="$1"
  
  if [ ! -f "$script" ]; then
    echo "Ошибка: Скрипт $script не найден!" >&2
    exit 1
  fi

  echo "========================================"
  echo "Запуск $script..."
  chmod +x "$script"
  
  # Запуск скрипта
  if bash "$script"; then
    echo "$script успешно завершен."
  else
    echo "Ошибка при выполнении $script!" >&2
    exit 1
  fi
}

# Основной цикл
for script in "${SCRIPTS[@]}"; do
  run_script "$script"
done

# Итоговое сообщение
echo "========================================"
echo "Все компоненты установлены!"
echo "Prometheus:  http://localhost:9090"
echo "Grafana:     http://localhost:3000 (логин: admin/admin)"
echo "Node Exporter: http://localhost:9100/metrics"
echo "Утилита stress установлена для тестирования системы"
