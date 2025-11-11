#!/bin/bash

generate_status() {
    # HTTP status codes с пояснениями:
    local codes=(
        # 2xx - Успешные запросы
        200  # OK - Стандартный код успешного HTTP-запроса
        201  # Created - Ресурс успешно создан (после POST/PUT)
        
        # 4xx - Ошибки клиента
        400  # Bad Request - Сервер не может обработать некорректный запрос
        401  # Unauthorized - Требуется аутентификация
        403  # Forbidden - Доступ запрещен (нет прав)
        404  # Not Found - Ресурс не найден
        
        # 5xx - Ошибки сервера
        500  # Internal Server Error - Общая ошибка сервера
        501  # Not Implemented - Метод не поддерживается
        502  # Bad Gateway - Ошибка прокси-сервера
        503  # Service Unavailable - Сервер перегружен/на обслуживании
    )
    shuf -n 1 -e "${codes[@]}"
}

# Остальные функции остаются без изменений
generate_ip() {
    echo "$((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256)).$((RANDOM % 256))"
}

generate_method() {
    local methods=("GET" "POST" "PUT" "PATCH" "DELETE")
    shuf -n 1 -e "${methods[@]}"
}

generate_url() {
    local urls=("/" "/home" "/about" "/contact" "/api/v1/users")
    shuf -n 1 -e "${urls[@]}"
}

generate_user_agent() {
    local agents=(
        # Mozilla
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36 Edg/91.0.864.59"
        "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Safari/605.1.15"
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/91.0.4472.124 Safari/537.36"
        
        # Google Chrome
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36"
        
        # Opera
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36 OPR/106.0.0.0"
        "Opera/9.80 (Windows NT 6.1; U; en) Presto/2.7.62 Version/11.01"
        
        # Safari
        "Mozilla/5.0 (iPhone; CPU iPhone OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1"
        "Mozilla/5.0 (iPad; CPU OS 15_0 like Mac OS X) AppleWebKit/605.1.15 (KHTML, like Gecko) Version/15.0 Mobile/15E148 Safari/604.1"
        
        # Internet Explorer
        "Mozilla/5.0 (Windows NT 6.1; WOW64; Trident/7.0; AS; rv:11.0) like Gecko"
        "Mozilla/5.0 (compatible; MSIE 10.0; Windows NT 6.1; Trident/6.0)"
        
        # Microsoft Edge
        "Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/120.0.0.0 Safari/537.36 Edg/120.0.0.0"
        
        # Crawler and bot
        "Googlebot/2.1 (+http://www.google.com/bot.html)"
        "Mozilla/5.0 (compatible; Bingbot/2.0; +http://www.bing.com/bingbot.htm)"
        "Mozilla/5.0 (compatible; YandexBot/3.0; +http://yandex.com/bots)"
        
        # Library and net tool
        "curl/7.68.0"
        "Wget/1.21.2"
        "Python-urllib/3.10"
    )
    shuf -n 1 -e "${agents[@]}"
}

generate_referer() {
    local referers=("-" "https://google.com" "https://yandex.ru")
    shuf -n 1 -e "${referers[@]}"
}

generate_timestamp() {
    local day=$1
    local record_num=$2
    local total_records=$3

    local base_date=$(date -d "$day days ago" +"%Y-%m-%d")
    local interval=$(( 86400 / (total_records > 1 ? total_records - 1 : 1) ))
    local offset=$(( (record_num - 1) * interval ))
    
    local hours=$(( offset / 3600 ))
    local remaining=$(( offset % 3600 ))
    local minutes=$(( remaining / 60 ))
    local seconds=$(( remaining % 60 ))
    
    printf "%02d/%s/%04d:%02d:%02d:%02d +0300" \
        $(date -d "$base_date" +"%d") \
        $(date -d "$base_date" +"%b") \
        $(date -d "$base_date" +"%Y") \
        $hours $minutes $seconds
}

check_log_ordering() {
    local log_file=$1
    local last_timestamp=""
    local line_num=0
    
    while IFS= read -r line || [ -n "$line" ]; do
        ((line_num++))
        if [[ "$line" =~ \[([^]]+)\] ]]; then
            current_timestamp="${BASH_REMATCH[1]}"
            
            if [ -n "$last_timestamp" ] && [[ "$current_timestamp" < "$last_timestamp" ]]; then
                echo "Нарушение порядка в строке $line_num:" >&2
                echo "Предыдущее: $last_timestamp" >&2
                echo "Текущее:   $current_timestamp" >&2
                return 1
            fi
            last_timestamp="$current_timestamp"
        fi
    done < "$log_file"
    return 0
}
