#!/bin/bash

# Проверка количества параметров
if [ "$#" -ne 6 ]; then
    echo "Error: Required 6 parameters"
    echo "Usage: $0 <abs_path> <folders_num> <folder_letters> <files_num> <file_letters> <file_size_kb>"
    echo "Example: $0 /opt/test 4 az 5 az.az 3kb"
    exit 1
fi

# Подключаем вспомогательные скрипты
SCRIPT_DIR=$(dirname "$0")
source "$SCRIPT_DIR/validations.sh"
source "$SCRIPT_DIR/functions.sh"
source "$SCRIPT_DIR/logger.sh"

# Параметры
abs_path="$1"
folders_num="$2"
folder_letters="$3"
files_num="$4"
file_letters="$5"
file_size_param="$6"  

# Валидация
validate_parameters "$abs_path" "$folders_num" "$folder_letters" "$files_num" "$file_letters" "$file_size_param"

# Если количество папок 0, то выходим
if [ "$folders_num" -eq 0 ]; then
    echo "No folders or files to create (folder count is 0)"
    exit 0
fi

# После успешной валидации извлекаем числовое значение
file_size_kb="${file_size_param%kb}"  # Удаляем 'kb' в конце

# Генерация имен папок
folder_names=()
generate_names "$folder_letters" "$folders_num" "folder" 4 folder_names

# Создаем папки и файлы
for folder_name in "${folder_names[@]}"; do
    folder_path="$abs_path/$folder_name"
    mkdir -p "$folder_path"
    log_created "$folder_path" "folder"

    # Генерация имен файлов
    file_names=()
    IFS='.' read -ra parts <<< "$file_letters"
    generate_names "${parts[0]}" "$files_num" "file" 4 file_names "${parts[1]}"

    # Создание файлов
    for file_name in "${file_names[@]}"; do
        file_path="$folder_path/$file_name"
        
        # Проверка свободного места (кроме случая с 0kb)
        if [ "$file_size_kb" -ne 0 ]; then
            check_free_space
        fi
        
        # Создаем файл указанного размера
        if [ "$file_size_kb" -eq 0 ]; then
            touch "$file_path"  # Создаем пустой файл
        else
            fallocate -l "${file_size_kb}K" "$file_path"
        fi
        log_created "$file_path" "file" "$file_size_kb"
    done
done

echo "Script executed successfully. Created:"
echo "- Folders: $folders_num"
echo "- Files per folder: $files_num"
[ "$files_num" -gt 0 ] && echo "- File size: ${file_size_kb}KB"
