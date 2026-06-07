#!/bin/bash

# Monitoring for Linux
# Author Name : Morfy_Wu
# Time : 2026-06-07

CPU_THRESHOLD=2.0
MEM_THRESHOLD=80
DISK_THRESHOLD=85

LOG_FILE="/var/log/system_monitor.log"
ALERT_EMAIL="morfymercedes@gmail.com" #Your email

log_info() {
    echo "$(date '+%Y-%m-%d %H:%M:%S') - $1" >> "$LOG_FILE"
}

send_alert() {
    local subject="ALERT: $1 ON $(hostname)"
    local body="$2"
    if [ -n "$ALERT_EMAIL" ]; then
        echo "$body" | mail -s "$subject" "$ALERT_EMAIL"
    fi
}

get_cpu_load() {

    uptime | awk -F 'load average:' '{print $2}' | cut -d, -f1 | sed 's/ //g'
}

get_mem_usage() {
    local total=$(free -m | awk '/^Mem:/{print $2}')
    local used=$(free -m | awk '/^Mem:/{print $3}')
    echo $((used * 100 / total))
}
get_disk_usage() {

    df -h / | awk 'NR==2 {print $5}' | sed 's/%//'
}


CPU_LOAD=$(get_cpu_load)
MEM_USAGE=$(get_mem_usage)
DISK_USAGE=$(get_disk_usage)

log_info "CPU Load=$CPU_LOAD, Mem=${MEM_USAGE}%, Disk=${DISK_USAGE}%"


WARNING_MSG=""


if (( $(echo "$CPU_LOAD > $CPU_THRESHOLD" | bc -l) )); then
    WARNING_MSG="${WARNING_MSG}High CPU load: $CPU_LOAD (threshold $CPU_THRESHOLD); "
    log_info "WARNING: CPU load too high"
fi

if [ "$MEM_USAGE" -gt "$MEM_THRESHOLD" ]; then
    WARNING_MSG="${WARNING_MSG}High memory usage: ${MEM_USAGE}%; "
    log_info "WARNING: Memory usage exceeds $MEM_THRESHOLD%"
fi

if [ "$DISK_USAGE" -gt "$DISK_THRESHOLD" ]; then
    WARNING_MSG="${WARNING_MSG}Low disk space on /: ${DISK_USAGE}%; "
    log_info "WARNING: Disk usage exceeds $DISK_THRESHOLD%"
fi


if [ -n "$WARNING_MSG" ]; then
    send_alert "System Monitor" "$WARNING_MSG"
fi
