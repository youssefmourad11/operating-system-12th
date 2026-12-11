#!/usr/bin/env bash

DATA_DIR="${DATA_DIR:-./data}"
HISTORY_FILE="$DATA_DIR/history.csv"
ALERTS_FILE="$DATA_DIR/alerts.log"
INTERVAL=5

CPU_LIMIT=70
DISK_MIN_GB=5
TEMP_LIMIT=75
ZOMBIE_LIMIT=2
IDLE_SAMPLES_FOR_SLEEP=36

idle_streak=0

mkdir -p "$DATA_DIR"

if [ ! -f "$HISTORY_FILE" ]; then
    echo "timestamp,cpu_pct,mem_pct,disk_free_gb,load_1m,temp_c,net_rx_kb,zombie_procs,mood" > "$HISTORY_FILE"
fi

get_cpu_usage() {
    read -r _ u1 n1 s1 i1 w1 irq1 sirq1 _ < /proc/stat
    sleep 1
    read -r _ u2 n2 s2 i2 w2 irq2 sirq2 _ < /proc/stat

    idle1=$((i1 + w1))
    idle2=$((i2 + w2))
    total1=$((u1 + n1 + s1 + idle1 + irq1 + sirq1))
    total2=$((u2 + n2 + s2 + idle2 + irq2 + sirq2))

    diff_total=$((total2 - total1))
    diff_idle=$((idle2 - idle1))

    if [ "$diff_total" -gt 0 ]; then
        echo $(( (100 * (diff_total - diff_idle)) / diff_total ))
    else
        echo 0
    fi
}

get_temp_c() {
    for zone in /sys/class/thermal/thermal_zone*/temp; do
        if [ -r "$zone" ]; then
            raw=$(cat "$zone")
            if [ "$raw" -gt 0 ] 2>/dev/null; then
                echo $((raw / 1000))
                return
            fi
        fi
    done
    echo 0
}

get_net_rx_kb() {
    awk 'NR>2 && $1 !~ /lo:/ {sum += $2} END {print int(sum/1024)}' /proc/net/dev
}

log_alert() {
    local mood="$1"
    local msg="$2"
    local line="[$(date '+%Y-%m-%d %H:%M:%S')] [$mood] $msg"
    echo "$line"
    echo "$line" >> "$ALERTS_FILE"
}

echo "SysPet Senses running (logging every ${INTERVAL}s to $HISTORY_FILE)..."

while true; do
    ts=$(date '+%Y-%m-%d %H:%M:%S')
    cpu=$(get_cpu_usage)
    mem=$(awk '/MemTotal:/ {t=$2} /MemAvailable:/ {a=$2} END {printf "%d", ((t-a)/t)*100}' /proc/meminfo)
    disk_free=$(df -BG / | awk 'NR==2 {gsub("G",""); print $4}')
    load_1m=$(awk '{print $1}' /proc/loadavg)
    temp=$(get_temp_c)
    net_rx=$(get_net_rx_kb)
    zombies=$(ps -eo stat= | grep -c '^Z')

    mood="HAPPY"

    if [ "$cpu" -lt 5 ]; then
        idle_streak=$((idle_streak + 1))
    else
        idle_streak=0
    fi

    if [ "$idle_streak" -ge "$IDLE_SAMPLES_FOR_SLEEP" ]; then
        mood="SLEEPING"
    fi

    if [ "$disk_free" -le "$DISK_MIN_GB" ]; then
        mood="HUNGRY"
        log_alert "HUNGRY" "Free disk space low: ${disk_free}GB (min ${DISK_MIN_GB}GB)"
    fi

    if [ "$cpu" -ge "$CPU_LIMIT" ]; then
        mood="TIRED"
        log_alert "TIRED" "High CPU usage: ${cpu}% (limit ${CPU_LIMIT}%)"
    fi

    if [ "$temp" -ge "$TEMP_LIMIT" ] || [ "$zombies" -gt "$ZOMBIE_LIMIT" ]; then
        mood="FEVERISH"
        log_alert "FEVERISH" "Temp ${temp}C / Zombies ${zombies}"
    fi

    echo "$ts,$cpu,$mem,$disk_free,$load_1m,$temp,$net_rx,$zombies,$mood" >> "$HISTORY_FILE"

    sleep $((INTERVAL - 1))
done
