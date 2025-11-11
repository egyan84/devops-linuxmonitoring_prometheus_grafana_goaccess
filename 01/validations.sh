#!/bin/bash

validate_parameters() {
    local path="$1"
    local f_num="$2"
    local f_letters="$3"
    local files_num="$4"
    local fl_letters="$5"
    local size="$6"
    
    # Проверка что путь не заканчивается на /
    if [[ "$path" == */ ]]; then
        echo "Error: Path must not end with '/'"
        exit 1
    fi
    
    # Проверка существования папки
    if [ ! -d "$path" ]; then
        echo "Error: Directory '$path' does not exist"
        exit 1
    fi

    # 1. Проверка абсолютного пути
    if [[ ! "$path" =~ ^/ ]]; then
        echo "Error: Path must be absolute"
        exit 1
    fi

    # 2. Проверка количества папок/файлов
    if ! [[ "$f_num" =~ ^[0-9]+$ ]] || [ "$f_num" -lt 0 ]; then
        echo "Error: Folder count must be a non-negative number"
        exit 1
    fi

    if [ "$f_num" -eq 0 ] && [ "$files_num" -ne 0 ]; then
        echo "Script executed successfully. Created:"
        echo "- Folders: 0"
        echo "- Files: 0"
        exit 1
    fi

    if ! [[ "$files_num" =~ ^[0-9]+$ ]] || [ "$files_num" -lt 0 ]; then
        echo "Error: Files count must be a non-negative number"
        exit 1
    fi

    # 3. Проверка букв для имен (только если количество > 0)
    if [ "$f_num" -gt 0 ] && ! [[ "$f_letters" =~ ^[a-zA-Z]{1,7}$ ]]; then
        echo "Folder letters must be 1-7 English letters"
        exit 1
    fi

    if [ "$files_num" -gt 0 ] && ! [[ "$fl_letters" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
        echo "Error: File letters must be in 'name.ext' format (1-7 letters.name, 1-3 letters.ext)"
        exit 1
    fi

     # 4. Проверка размера файла (формат с "kb")
    if [ "$files_num" -gt 0 ] && ! [[ "$size" =~ ^(0|([1-9][0-9]?|100))kb$ ]]; then
        echo "Error: File size must be in format 'Nkb' where N is 0-100 (e.g. '0kb', '5kb', '15kb')"
        exit 1
    fi
}
