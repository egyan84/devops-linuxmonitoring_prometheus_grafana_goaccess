#!/bin/bash

print_usage() {
    echo "Usage: $0 <clean_method> [parameters]"
    echo "Clean methods:"
    echo "  1 - Clean by log file (requires path to log file)"
    echo "  2 - Clean by creation date/time (requires start_time end_time)"
    echo "  3 - Clean by name pattern"
    echo "Examples:"
    echo "  $0 1 ~/DO4_LinuxMonitoring_v2.0.ID_356280-1/src/02/file_system_creator.log"
    echo "  $0 2 \"2023-05-20 10:00\" \"2023-05-20 12:00\""
    echo "  $0 3"
}

clean_by_log() {
    local log_file="$1"
    
    log_info "Using log file: $log_file"
    
    # Извлекаем пути для удаления
    local paths_to_delete=$(grep -o "Created .*: .*" "$log_file" | awk '{print $3}' | sort -u)
    
    if [ -z "$paths_to_delete" ]; then
        log_info "No paths found in log file for deletion"
        exit 0
    fi
    
    log_info "The following paths will be deleted:"
    log_info "$paths_to_delete"
    
    read -p "Are you sure you want to delete these files/directories? (y/n) " confirm
    
    if [ "$confirm" == "y" ]; then
        echo "$paths_to_delete" | while read -r path; do
            if [ -e "$path" ]; then
                if [ -d "$path" ]; then
                    rm -rf "$path" && log_success "Deleted directory: $path" || log_error "Failed to delete directory: $path"
                else
                    rm -f "$path" && log_success "Deleted file: $path" || log_error "Failed to delete file: $path"
                fi
            else
                log_warning "Path does not exist: $path"
            fi
        done
        log_success "Cleanup completed"
    else
        log_info "Cleanup canceled"
    fi
}

clean_by_date() {
    local start_time="$1"
    local end_time="$2"
    
    # Проверка и преобразование времени в timestamp
    local start_ts=$(date -d "$start_time" +%s 2>/dev/null)
    local end_ts=$(date -d "$end_time" +%s 2>/dev/null)
    
    if [ -z "$start_ts" ] || [ -z "$end_ts" ]; then
        log_error "Invalid time format. Use 'YYYY-MM-DD HH:MM' or 'YYYY-MM-DD HH:MM:SS'"
        exit 1
    fi
    
    if [ "$start_ts" -gt "$end_ts" ]; then
        log_error "Start time must be before end time"
        exit 1
    fi
    
    # Добавляем 59 секунд к конечному времени
    local end_ts_plus59=$((end_ts + 59))
    local end_time_plus59=$(date -d "@$end_ts_plus59" +"%Y-%m-%d %H:%M:%S")
    
    log_info "Searching for files created between $(date -d "@$start_ts" +"%Y-%m-%d %H:%M:%S") and $end_time_plus59..."
    
    # Поиск файлов и директорий
    local files_to_delete=$(find / -type f -newermt "@$start_ts" ! -newermt "@$end_ts_plus59" -name "*_[0-9][0-9][0-9][0-9][0-9][0-9]*" 2>/dev/null)
    local dirs_to_delete=$(find / -type d -newermt "@$start_ts" ! -newermt "@$end_ts_plus59" -name "*_[0-9][0-9][0-9][0-9][0-9][0-9]" 2>/dev/null)
    
    if [ -z "$files_to_delete" ] && [ -z "$dirs_to_delete" ]; then
        log_info "No files or directories found for deletion in specified time range"
        exit 0
    fi
    
    log_info "The following will be deleted:"
    [ -n "$files_to_delete" ] && log_info "Files:" && log_info "$files_to_delete"
    [ -n "$dirs_to_delete" ] && log_info "Directories:" && log_info "$dirs_to_delete"
    
    read -p "Are you sure you want to delete these files/directories? (y/n) " confirm
    
    if [ "$confirm" == "y" ]; then
        [ -n "$files_to_delete" ] && echo "$files_to_delete" | xargs -I {} rm -f {} && log_success "Files deleted"
        [ -n "$dirs_to_delete" ] && echo "$dirs_to_delete" | xargs -I {} rm -rf {} && log_success "Directories deleted"
        log_success "Cleanup completed"
    else
        log_info "Cleanup canceled"
    fi
}

clean_by_mask() {
    echo "Enter search pattern (may contain letters, digits and underscores):"
    read -p "For folders: " folder_pattern
    read -p "For files (without extension): " file_pattern
    
    if ! [[ "$folder_pattern" =~ ^[a-zA-Z0-9_]+$ ]] || ! [[ "$file_pattern" =~ ^[a-zA-Z0-9_]+$ ]]; then
        log_error "Pattern should contain only letters, digits and underscores"
        exit 1
    fi

    log_info "Starting system-wide search..."

    # Шаблон для папок: любые папки, содержащие паттерн
    local folder_pattern_full="*${folder_pattern}*"

    # Шаблон для файлов: любые файлы, содержащие паттерн и имеющие _дата.расширение
    local file_pattern_full="*${file_pattern}*"

    # Поиск папок
    local dirs_to_delete=$(find / \
        -type d \
        -name "$folder_pattern_full" \
        2>/dev/null)

    # Поиск файлов
    local files_to_delete=$(find / \
        -type f \
        -name "$file_pattern_full" \
        2>/dev/null)

    if [ -z "$files_to_delete" ] && [ -z "$dirs_to_delete" ]; then
        log_info "No files or directories found for deletion with specified patterns"
        exit 0
    fi

    log_info "The following will be deleted:"
    [ -n "$dirs_to_delete" ] && log_info "Directories:" && log_info "$dirs_to_delete"
    [ -n "$files_to_delete" ] && log_info "Files:" && log_info "$files_to_delete"

    read -p "Are you sure you want to delete these files/directories? (y/n) " confirm

    if [ "$confirm" == "y" ]; then
        [ -n "$dirs_to_delete" ] && echo "$dirs_to_delete" | xargs -I {} rm -rf -- {} && log_success "Directories deleted"
        [ -n "$files_to_delete" ] && echo "$files_to_delete" | xargs -I {} rm -f -- {} && log_success "Files deleted"
        log_success "Cleanup completed"
    else
        log_info "Cleanup canceled"
    fi
}
