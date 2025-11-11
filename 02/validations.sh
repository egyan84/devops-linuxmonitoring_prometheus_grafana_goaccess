#!/bin/bash

validate_parameters() {
    local f_letters="$1"
    local fl_letters="$2"
    local size="$3"
    
    # 1. Проверка букв для папок
    if ! [[ "$f_letters" =~ ^[a-zA-Z]{1,7}$ ]]; then
        echo "Error: Folder letters must be 1-7 English letters"
        exit 1
    fi

    # 2. Проверка букв для файлов
    if ! [[ "$fl_letters" =~ ^[a-zA-Z]{1,7}\.[a-zA-Z]{1,3}$ ]]; then
        echo "Error: File letters must be in 'name.ext' format (1-7 letters.name, 1-3 letters.ext)"
        exit 1
    fi

    # 3. Проверка размера файла (формат с "Mb")
    if ! [[ "$size" =~ ^([1-9][0-9]?|100)Mb$ ]]; then
        echo "Error: File size must be in format 'NMb' where N is 1-100 (e.g. '5Mb', '15Mb')"
        exit 1
    fi
}
