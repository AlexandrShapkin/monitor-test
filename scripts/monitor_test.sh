#!/usr/bin/bash
STATE_DIR=/run/monitor-test
STATE_FILE="$STATE_DIR/prev_pid"
LOG_FILE=/var/log/monitoring.log
PROCESS_NAME="test"
URL="https://test.com/monitoring/test/api"

mkdir -p "$STATE_DIR"
prev_pid=$(cat "$STATE_FILE" 2>/dev/null || true)
current_pid=$(pgrep -x -o "$PROCESS_NAME" 2>/dev/null || true)

if [ -n "$current_pid" ]; then
    if [ -n "$prev_pid" ] && [ "$prev_pid" != "$current_pid" ]; then
        printf '%s - process %s restarted (old pid=%s new pid=%s)\n' "$(date --iso-8601=seconds)" "$PROCESS_NAME" "$prev_pid" "$current_pid" >> "$LOG_FILE"
    fi
    echo "$current_pid" > "$STATE_FILE"
    if ! curl --silent --show-error --fail --connect-timeout 5 --max-time 10 "$URL" >/dev/null 2>&1; then
        printf '%s - monitoring server unreachable or returned error for %s\n' "$(date --iso-8601=seconds)" "$URL" >> "$LOG_FILE"
    fi
fi