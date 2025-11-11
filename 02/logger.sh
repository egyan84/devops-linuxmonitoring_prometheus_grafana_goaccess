#!/bin/bash

LOG_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &>/dev/null && pwd)"
LOG_FILE="${LOG_DIR}/file_system_creator_$(date +%d%m%y_%H%M%S).log"

init_logger() {
    touch "$LOG_FILE" || return 1
    echo "Script started at: $(date +'%Y-%m-%d %H:%M:%S')" > "$LOG_FILE"
    echo "==============================================" >> "$LOG_FILE"
    return 0
}

log_start() {
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Script started" >> "$LOG_FILE"
}

log_created() {
    local path="$1"
    local type="$2"
    local size="${3:-}"
    echo "[$(date +'%Y-%m-%d %H:%M:%S')] Created $type: $path${size:+, Size: $size}" >> "$LOG_FILE"
}

log_error_and_exit() {
    local error_msg="$1"
    local start_time="$2"
    local end_time=$(date +%s)
    local duration=$((end_time - start_time))
    
    # Формируем статистику
    local stats=$(
        echo "Script execution statistics:"
        echo "Start time: $(date -d @"$start_time" +'%Y-%m-%d %H:%M:%S')"
        echo "End time: $(date -d @"$end_time" +'%Y-%m-%d %H:%M:%S')"
        echo "Total execution time: $duration seconds"
    )
    
    # Сначала выводим ошибку
    echo "Error: $error_msg" >&2
    # Затем статистику
    echo "$stats"
    echo "Script aborted after $duration seconds." >&2
    
    # Запись в лог
    {
        echo "[$(date +'%Y-%m-%d %H:%M:%S')] ERROR: $error_msg"
        echo "$stats"
        echo "Script aborted at: $(date +'%Y-%m-%d %H:%M:%S')"
        echo "=============================================="
    } >> "$LOG_FILE"
    
    exit 1
}

log_finish() {
    local start_time="$1"
    local end_time="$2"
    local duration=$((end_time - start_time))
    
    echo "==============================================" >> "$LOG_FILE"
    echo "Script finished at: $(date +'%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
    echo "Total execution time: $duration seconds" >> "$LOG_FILE"
}

print_stats() {
    local start_time="$1"
    local end_time="$2"
    local duration=$((end_time - start_time))
    
    echo "Script execution statistics:"
    echo "Start time: $(date -d @"$start_time" +'%Y-%m-%d %H:%M:%S')"
    echo "End time: $(date -d @"$end_time" +'%Y-%m-%d %H:%M:%S')"
    echo "Total execution time: $duration seconds"
}
