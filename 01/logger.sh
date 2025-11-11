#!/bin/bash

LOG_FILE="file_system_creator_$(date +%d%m%y_%H%M%S).log"

log_created() {
    local path="$1"
    local type="$2"
    local size="${3:-}"
    
    local entry="[$(date +'%Y-%m-%d %H:%M:%S')] Created $type: $path"
    
    [ "$type" == "file" ] && entry+=", Size: ${size}KB"
    
    echo "$entry" >> "$LOG_FILE"
}
