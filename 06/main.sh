#!/bin/bash

# Проверка на отсутствие аргументов
if [ "$#" -ne 0 ]; then
    echo "Ошибка: Скрипт не принимает аргументы." >&2
    exit 1
fi

# Подключаем функции
SCRIPT_DIR=$(dirname "$(readlink -f "$0")")
source "$SCRIPT_DIR/goaccess_functions.sh" || {
    echo "Ошибка: Не удалось загрузить файл функций" >&2
    exit 1
}

# Проверка и запуск
check_requirements
process_logs_with_goaccess
start_web_interface
