#!/bin/bash

# Проверка количества параметров
if [ "$#" -ne 3 ]; then
    echo "Error: Required 3 parameters"
    echo "Usage: $0 <folder_letters> <file_letters> <file_size_Mb>"
    echo "Example: $0 az az.az 3Mb"
    exit 1
fi

# Получаем абсолютный путь к директории скрипта
SCRIPT_DIR=$(cd "$(dirname "${BASH_SOURCE[0]}")" &>/dev/null && pwd)

# Подключаем вспомогательные скрипты
source "${SCRIPT_DIR}/validations.sh" || { echo "Error: Cannot load validations.sh"; exit 1; }
source "${SCRIPT_DIR}/functions.sh" || { echo "Error: Cannot load functions.sh"; exit 1; }
source "${SCRIPT_DIR}/logger.sh" || { echo "Error: Cannot load logger.sh"; exit 1; }

# Инициализация
init_logger || { echo "Error: Logger initialization failed"; exit 1; }
start_time=$(date +%s)
log_start

# Основная логика
folder_letters="$1"
file_letters="$2"
file_size_param="$3"

validate_parameters "$folder_letters" "$file_letters" "$file_size_param" || {
    log_error_and_exit "Parameter validation failed" "$start_time"
}

file_size_mb="${file_size_param%Mb}"
create_folders_and_files "$folder_letters" "$file_letters" "$file_size_mb"

# Завершение
end_time=$(date +%s)
log_finish "$start_time" "$end_time"
print_stats "$start_time" "$end_time"
