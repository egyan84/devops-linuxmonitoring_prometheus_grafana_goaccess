#!/bin/bash

LOG_FILE=""

init_logger() {
    LOG_FILE="$1"
    echo "Clean script started at: $(date +'%Y-%m-%d %H:%M:%S')" > "$LOG_FILE"
    echo "==============================================" >> "$LOG_FILE"
}

log_info() {
    local message="$1"
    echo "[INFO] $(date +'%Y-%m-%d %H:%M:%S') - $message" | tee -a "$LOG_FILE"
}

log_success() {
    local message="$1"
    echo "[SUCCESS] $(date +'%Y-%m-%d %H:%M:%S') - $message" | tee -a "$LOG_FILE"
}

log_warning() {
    local message="$1"
    echo "[WARNING] $(date +'%Y-%m-%d %H:%M:%S') - $message" | tee -a "$LOG_FILE"
}

log_error() {
    local message="$1"
    echo "[ERROR] $(date +'%Y-%m-%d %H:%M:%S') - $message" | tee -a "$LOG_FILE"
    exit 1
}

log_finish() {
    echo "==============================================" >> "$LOG_FILE"
    echo "Clean script finished at: $(date +'%Y-%m-%d %H:%M:%S')" >> "$LOG_FILE"
}
