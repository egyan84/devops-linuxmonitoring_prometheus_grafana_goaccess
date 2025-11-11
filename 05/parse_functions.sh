#!/bin/bash

# 1. Сортировка по коду ответа
sort_by_status() {
    awk '{
        if ($0 ~ /" [0-9]{3} /) {
            split($0, parts, /" /)
            split(parts[2], code_parts, / /)
            status = code_parts[1]
            printf "%04d %s\n", status, $0
            count++
        }
    } END {
        print "Всего записей: " count > "/dev/stderr"
    }' "$1" | sort -n | cut -d' ' -f2-
}

# 2. Уникальные IP 
show_ips() {
    awk '{
        if ($0 ~ /" (2|5)[0-9]{2} /) {
            split($0, ip_parts, / /)
            ips[ip_parts[1]]++
        }
    } END {
        for (ip in ips) {
            print ip
            count++
        }
        if (count) print "Всего уникальных IP: " count
    }' "$1" | sort
}

# 3. Запросы с ошибками
show_errors() {
    awk '{
        if ($0 ~ /" [4-5][0-9]{2} /) {
            print
            count++
        }
    } END {
        if (count) print "Всего запросов с ошибками: " count
    }' "$1"
}

# 4. Уникальные IP с ошибками
show_error_ips() {
    awk '{
        if ($0 ~ /" 4[0-9]{2} /) {
            split($0, ip_parts, / /)
            error_ips[ip_parts[1]]++
        }
    } END {
        for (ip in error_ips) {
            print ip
            count++
        }
        if (count) print "Всего уникальных IP с ошибками: " count
    }' "$1" | sort
}
