#!/bin/bash

# Проверка на отсутствие аргументов
if [ "$#" -ne 0 ]; then
    echo "Ошибка: Скрипт не должен принимать параметры" >&2
    exit 1
fi

# Определяем путь к helpers.sh
SCRIPT_DIR=$(dirname "$(readlink -f "$0" 2>/dev/null || greadlink -f "$0" 2>/dev/null || echo "$0")")
HELPERS_FILE="$SCRIPT_DIR/helpers.sh"

# Проверка наличия helpers.sh
if [ ! -f "$HELPERS_FILE" ]; then
    echo "Ошибка: Не найден файл helpers.sh" >&2
    echo "Искали по пути: $HELPERS_FILE" >&2
    exit 1
fi

# Подключаем helpers.sh
source "$HELPERS_FILE" || { echo "Ошибка загрузки helpers.sh"; exit 1; }

# Основной цикл генерации
for day in {1..5}; do
    log_file="nginx_access_$(date -d "$day days ago" +"%Y-%m-%d").log"
    entries=$((RANDOM % 901 + 100))  # 100-1000 записей
    
    echo "Генерация $log_file ($entries записей)..."
    
    # Очистка файла перед записью
    > "$log_file"
    
    # Генерация записей
    for ((i=1; i<=entries; i++)); do
        timestamp=$(generate_timestamp "$day" "$i" "$entries")
        ip=$(generate_ip)
        method=$(generate_method)
        url=$(generate_url)
        status=$(generate_status)
        bytes=$((RANDOM % 5000 + 500))
        referer=$(generate_referer)
        ua=$(generate_user_agent)
        
        echo "$ip - - [$timestamp] \"$method $url HTTP/1.1\" $status $bytes \"$referer\" \"$ua\"" >> "$log_file"
    done
    
    # Проверка порядка
    if ! check_log_ordering "$log_file"; then
        echo "Критическая ошибка: нарушен порядок записей" >&2
        exit 1
    fi
done

echo "Все логи успешно сгенерированы!"
