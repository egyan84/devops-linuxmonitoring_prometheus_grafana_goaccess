#!/bin/bash

get_writable_paths() {
    local candidates=(
        "$HOME"
        "/tmp"
        "/var"
        "/mnt"
        "/media"
        "/opt"
        "/proc"
        "/run"
    )
    
    local writable_paths=()
    for path in "${candidates[@]}"; do
        if [ -w "$path" ]; then
            writable_paths+=("$path")
        fi
    done
    
    if [ -w "$HOME" ]; then
        while IFS= read -r -d $'\0' dir; do
            writable_paths+=("$dir")
        done < <(find "$HOME" -maxdepth 3 -type d -writable -print0 2>/dev/null)
    fi
    
    echo "${writable_paths[@]}"
}

generate_ordered_name() {
    local letters="$1"
    local min_length="$2"
    local type="$3"
    local ext_letters="${4:-}"
    
    local date_suffix=$(date +"%d%m%y")
    local name=""
    local letters_len=${#letters}

    # Добавляем все буквы по порядку (минимум по 1 разу)
    for ((i=0; i<letters_len; i++)); do
        name+="${letters:$i:1}"
    done

    # Добиваем длину, добавляя буквы с соблюдением порядка
    while [ ${#name} -lt $min_length ]; do
        random_index=$((RANDOM % letters_len))
        char="${letters:$random_index:1}"
        
        # Находим допустимые позиции для вставки
        positions=()
        for ((i=0; i<=${#name}; i++)); do
            valid=true
            
            # Проверяем соседние буквы
            if [ $i -gt 0 ]; then
                prev_char="${name:$((i-1)):1}"
                prev_pos=$(expr index "$letters" "$prev_char")
                char_pos=$(expr index "$letters" "$char")
                if [ $prev_pos -gt $char_pos ]; then
                    valid=false
                fi
            fi
            
            if [ $i -lt ${#name} ]; then
                next_char="${name:$i:1}"
                next_pos=$(expr index "$letters" "$next_char")
                char_pos=$(expr index "$letters" "$char")
                if [ $next_pos -lt $char_pos ]; then
                    valid=false
                fi
            fi
            
            [ "$valid" = true ] && positions+=($i)
        done
        
        # Вставляем в случайную допустимую позицию
        if [ ${#positions[@]} -gt 0 ]; then
            insert_pos=${positions[$((RANDOM % ${#positions[@]}))]}
            name="${name:0:$insert_pos}$char${name:$insert_pos}"
        else
            name="$name$char"
        fi
    done
    
    # Для файлов добавляем дату перед расширением
    if [ "$type" == "file" ]; then
        local ext=""
        local ext_len=${#ext_letters}
        
        # Формируем расширение
        for ((i=0; i<ext_len; i++)); do
            ext+="${ext_letters:$i:1}"
        done
        
        name="${name}_${date_suffix}.${ext}"
    else
        name="${name}_${date_suffix}"
    fi
    
    echo "$name"
}

check_free_space() {
    local free_space=$(df -h / | awk 'NR==2 {print $4}')
    if [[ "$free_space" =~ "G" ]]; then
        local free_gb=${free_space%G}
        if (( $(echo "$free_gb <= 1" | bc -l) )); then
            log_error_and_exit "Critical low disk space (only ${free_gb}GB available, need at least 1GB)" "$start_time"
        fi
    else
        local free_mb=${free_space%M}
        log_error_and_exit "Critical low disk space (only ${free_mb}MB available, need at least 1024MB)" "$start_time"
    fi
}

create_folders_and_files() {
    local folder_letters="$1"
    local file_letters="$2"
    local file_size_mb="$3"
    
    IFS='.' read -ra file_parts <<< "$file_letters"
    local file_name_letters="${file_parts[0]}"
    local file_ext_letters="${file_parts[1]}"
    
    local base_paths=($(get_writable_paths))
    
    if [ ${#base_paths[@]} -eq 0 ]; then
        echo "Error: No writable paths found"
        exit 1
    fi
    
    local folders_count=$((1 + RANDOM % 100))
    [ $folders_count -gt ${#base_paths[@]} ] && folders_count=${#base_paths[@]}
    
    for ((i=0; i<folders_count; i++)); do
        check_free_space
        
        local folder_name=$(generate_ordered_name "$folder_letters" 5 "folder")
        local folder_path="${base_paths[$i]}/${folder_name}"
        
        mkdir -p "$folder_path" 2>/dev/null || continue
        log_created "$folder_path" "folder"
        
        local files_count=$((1 + RANDOM % 30))
        
        for ((j=0; j<files_count; j++)); do
            check_free_space
            
            local file_name=$(generate_ordered_name "$file_name_letters" 5 "file" "$file_ext_letters")
            local file_path="${folder_path}/${file_name}"
            
            dd if=/dev/zero of="$file_path" bs=1M count=$file_size_mb 2>/dev/null && \
            log_created "$file_path" "file" "${file_size_mb}M"
        done
    done
}
