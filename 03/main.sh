#!/bin/bash

SCRIPT_DIR=$(dirname "$0")
source "$SCRIPT_DIR/functions.sh"
source "$SCRIPT_DIR/validations.sh"
source "$SCRIPT_DIR/logger.sh"

if [ "$#" -lt 1 ]; then
    echo "Error: Script requires at least 1 parameter"
    print_usage
    exit 1
fi

clean_method="$1"
shift

init_logger "cleaner.log"

case "$clean_method" in
    1)
        validate_log_clean "$@"
        clean_by_log "$1"  # Передаём путь к лог-файлу
        ;;
    2)
        validate_date_clean "$@"
        clean_by_date "$1" "$2"  # Передаём start_time и end_time
        ;;
    3)
        validate_mask_clean "$@"
        clean_by_mask
        ;;
    *)
        echo "Error: Invalid clean method. Use 1, 2 or 3"
        print_usage
        exit 1
        ;;
esac

log_finish
