#!/bin/sh

DATA_DIR="${DATA_DIR:-/data}"
STATE_FILE="$DATA_DIR/state.json"

mkdir -p "$DATA_DIR"

while true; do
    LATEST_FILE=$(ls -t "$DATA_DIR"/*.log "$DATA_DIR"/*.csv 2>/dev/null | head -n 1)

    if [ -n "$LATEST_FILE" ] && [ -s "$LATEST_FILE" ]; then
        LINE=$(tail -n 1 "$LATEST_FILE")
        NUMS=$(echo "$LINE" | grep -oE '[0-9]+(\.[0-9]+)?')

        CPU=$(echo "$NUMS" | sed -n '1p' | cut -d'.' -f1)
        DISK=$(echo "$NUMS" | sed -n '2p' | cut -d'.' -f1)
        TEMP=$(echo "$NUMS" | sed -n '3p' | cut -d'.' -f1)

        CPU=${CPU:-0}
        DISK=${DISK:-0}
        TEMP=${TEMP:-0}

        if [ "$TEMP" -ge 75 ]; then
            MOOD="OVERHEATING"
            MSG="System temperature is high (${TEMP}C)"
        elif [ "$CPU" -ge 80 ]; then
            MOOD="STRESSED"
            MSG="CPU load is heavy (${CPU}%)"
        elif [ "$DISK" -ge 85 ]; then
            MOOD="FULL"
            MSG="Disk space is running low (${DISK}%)"
        elif [ "$CPU" -le 10 ]; then
            MOOD="SLEEPING"
            MSG="System is idle and resting"
        else
            MOOD="HAPPY"
            MSG="All systems running smoothly"
        fi
    else
        MOOD="WAITING"
        MSG="Waiting for senses metrics in $DATA_DIR"
        CPU=0
        DISK=0
        TEMP=0
    fi

    TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

    cat <<EOT > "$STATE_FILE"
{
  "mood": "$MOOD",
  "message": "$MSG",
  "cpu": $CPU,
  "disk": $DISK,
  "temp": $TEMP,
  "updated_at": "$TIMESTAMP"
}
EOT

    sleep 3
done
