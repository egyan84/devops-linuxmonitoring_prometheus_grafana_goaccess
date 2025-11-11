#!/bin/bash

generate_names() {
    local letters="$1"
    local count="$2"
    local type="$3"
    local min_len="$4"
    local -n result_array="$5"
    local ext_letters="${6:-}"

    local date_suffix=$(date +"%d%m%y")
    local letters_len=${#letters}

    for ((i=0; i<count; i++)); do
        # Генерация имени с сохранением порядка букв
        local name=""
        for ((j=0; j<letters_len; j++)); do
            local char="${letters:$j:1}"
            local repeat=$((1 + RANDOM % 5))  # Каждая буква повторяется 1-3 раза
            for ((k=0; k<repeat; k++)); do
                name+="$char"
            done
        done

        # Для файлов добавляем расширение
        if [ "$type" == "file" ]; then
            local ext=""
            for ((j=0; j<${#ext_letters}; j++)); do
                local echar="${ext_letters:$j:1}"
                local erepeat=$((1 + RANDOM % 5))
                for ((k=0; k<erepeat; k++)); do
                    ext+="$echar"
                done
            done
            name="${name}_${date_suffix}.${ext}"
        else
            # Для папок просто добавляем дату
            name="${name}_${date_suffix}"
        fi

        result_array+=("$name")
    done
}

check_free_space() {
    local free_kb=$(df -k / | awk 'NR==2 {print $4}')
    if [ "$free_kb" -lt 1048576 ]; then  # 1GB = 1048576 KB
        echo "Error: Less than 1GB free space left"
        exit 1
    fi
}
