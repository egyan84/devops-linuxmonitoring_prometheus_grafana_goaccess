#!/bin/bash

# Проверка ввода
if [ "$#" -ne 1 ] || ! [[ "$1" =~ ^[1-4]$ ]]; then
    echo "Использование: $0 <режим>"
    echo "Режимы:"
    echo "1 - Сортировка по коду ответа"
    echo "2 - Уникальные IP"
    echo "3 - Ошибочные запросы"
    echo "4 - Уникальные IP с ошибками"
    exit 1
fi

# Проверка существования логов
LOG_DIR="../04"
if [ ! -d "$LOG_DIR" ]; then
    echo "Ошибка: Директория с логами не найдена: $LOG_DIR" >&2
    exit 1
fi

# Подключаем функции
source ./parse_functions.sh || { echo "Ошибка: Не найден файл parse_functions.sh" >&2; exit 1; }

# Создаем временный файл для объединенных логов
TMP_FILE=$(mktemp)
cat "$LOG_DIR"/nginx_access_*.log > "$TMP_FILE" 2>/dev/null

# Проверяем, есть ли данные
if [ ! -s "$TMP_FILE" ]; then
    echo "Лог-файлы не найдены или пусты" >&2
    echo "Проверьте наличие файлов nginx_access_*.log в $LOG_DIR/" >&2
    rm "$TMP_FILE"
    exit 1
fi

# Обрабатываем в зависимости от режима
case $1 in
    1) sort_by_status "$TMP_FILE";;
    2) show_ips "$TMP_FILE";; 
    3) show_errors "$TMP_FILE";;
    4) show_error_ips "$TMP_FILE";;
esac

# Удаляем временный файл
rm "$TMP_FILE"
