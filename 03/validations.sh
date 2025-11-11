#!/bin/bash

validate_log_clean() {
    if [ "$#" -ne 1 ]; then
        echo "Error: Clean by log method requires exactly 1 parameter (path to log file)"
        print_usage
        exit 1
    fi
    
    local log_file="$1"
    
    if [ ! -f "$log_file" ]; then
        echo "Error: Log file not found: $log_file"
        exit 1
    fi
}

validate_date_clean() {
    if [ "$#" -ne 2 ]; then
        echo "Error: Clean by date requires exactly 2 parameters (start_time end_time)"
        print_usage
        exit 1
    fi
    
    local start_time="$1"
    local end_time="$2"
    
    if ! date -d "$start_time" >/dev/null 2>&1 || ! date -d "$end_time" >/dev/null 2>&1; then
        echo "Error: Invalid date format. Use YYYY-MM-DD HH:MM"
        exit 1
    fi
    
    local start_ts=$(date -d "$start_time" +%s)
    local end_ts=$(date -d "$end_time" +%s)
    
    if [ "$start_ts" -gt "$end_ts" ]; then
        echo "Error: Start time must be before end time"
        exit 1
    fi
}

validate_mask_clean() {
    if [ "$#" -ne 0 ]; then
        echo "Error: Clean by mask takes no parameters"
        print_usage
        exit 1
    fi
}
