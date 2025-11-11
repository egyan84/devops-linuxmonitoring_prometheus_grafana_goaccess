#!/bin/bash

# Проверки и настройки
check_requirements() {
    # Проверка аргументов
    if [ "$#" -ne 0 ]; then
        echo "Ошибка: Скрипт не требует аргументов" >&2
        exit 1
    fi

    # Проверка логов
    local log_dir="../04"
    if [ ! -d "$log_dir" ]; then
        echo "Ошибка: Директория с логами не найдена: $log_dir" >&2
        exit 1
    fi

    local log_files=("$log_dir"/nginx_access_*.log)
    if [ ${#log_files[@]} -eq 0 ]; then
        echo "Ошибка: Лог-файлы не найдены в $log_dir" >&2
        exit 1
    fi

    # Установка GoAccess при необходимости
    if ! command -v goaccess &> /dev/null; then
        echo "Установка GoAccess..."
        sudo apt-get update && sudo apt-get install -y goaccess
    fi

    # Проверка установки
    if ! command -v goaccess &> /dev/null; then
        echo "Ошибка: Не удалось установить GoAccess" >&2
        exit 1
    fi
}

# Обработка логов
process_logs_with_goaccess() {
    local log_dir="../04"
    local output_file="report.html"
    local config_content=$(cat <<EOF
time-format %H:%M:%S
date-format %d/%b/%Y
log-format %h %^[%d:%t %^] "%r" %s %b "%R" "%u"
EOF
    )

    echo "Обработка логов..."
    
    # Создаем временный конфиг
    local temp_conf=$(mktemp)
    echo "$config_content" > "$temp_conf"
    
    # Объединяем логи и обрабатываем
    cat "$log_dir"/nginx_access_*.log | goaccess - \
        --config-file="$temp_conf" \
        --output="$output_file" \
        --log-format=COMBINED
    
    rm "$temp_conf"
    
    if [ ! -f "$output_file" ]; then
        echo "Ошибка: Не удалось создать отчет" >&2
        exit 1
    fi
}

# Запуск веб-интерфейса
start_web_interface() {
    local port=7890
    local report_file="report.html"
    local server_pid
    
    # Проверяем доступность порта
    if nc -z localhost "$port" 2>/dev/null; then
        echo "Порт $port уже занят. Пожалуйста, освободите порт и попробуйте снова." >&2
        exit 1
    fi

    echo -e "\nЗапуск веб-сервера на порту $port"
    echo "Отчет доступен по ссылке: http://localhost:$port"
    echo "Для остановки нажмите Ctrl+C"
    
    # Запускаем сервер в фоне
    python3 -m http.server "$port" &> /dev/null &
    server_pid=$!
    
    # Пытаемся открыть в браузере (только если есть DISPLAY)
    if [ -n "$DISPLAY" ]; then
        echo "Пытаюсь открыть браузер..."
        xdg-open "http://localhost:$port" 2>/dev/null || \
            echo "Не удалось открыть браузер автоматически" >&2
    else
        echo "Графическая среда не обнаружена. Откройте ссылку вручную."
    fi
    
    # Ожидаем завершения (по Ctrl+C)
    trap "kill $server_pid 2>/dev/null; exit" SIGINT SIGTERM
    wait $server_pid
}
