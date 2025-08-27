#!/bin/bash
SCRIPT_DIR=$(dirname "$0")
source "$SCRIPT_DIR/../config/config.env"
slack_notify() {
    local MESSAGE="$1"
    if [ -n "$SLACK_WEBHOOK_URL" ]; then
        curl -s -X POST -H 'Content-type: application/json' --data "{\"text\":\"$MESSAGE\"}" "$SLACK_WEBHOOK_URL" >/dev/null
    fi
}
CPU=$(top -bn1 | grep "Cpu(s)" | awk '{print $2 + $4}')
if (( $(echo "$CPU > $CPU_THRESHOLD" | bc -l) )); then MSG="$(date): CPU usage high: $CPU%"; echo "$MSG" >> "$LOG_DIR/monitor.log"; slack_notify "$MSG"; fi
MEM=$(free | grep Mem | awk '{print $3/$2 * 100.0}')
if (( $(echo "$MEM > $MEM_THRESHOLD" | bc -l) )); then MSG="$(date): Memory usage high: $MEM%"; echo "$MSG" >> "$LOG_DIR/monitor.log"; slack_notify "$MSG"; fi
df -H | grep -vE '^Filesystem|tmpfs|cdrom' | awk '{ print $5 " " $1 }' | while read output; do usep=$(echo $output | awk '{ print $1}' | sed 's/%//'); partition=$(echo $output | awk '{ print $2 }'); if [ $usep -ge $DISK_THRESHOLD ]; then MSG="$(date): Running out of space "$partition ($usep%)""; echo "$MSG" >> "$LOG_DIR/monitor.log"; slack_notify "$MSG"; fi; done
for process in "${PROCESSES[@]}"; do if ! pgrep -x "$process" > /dev/null; then MSG="$(date): Process $process is not running"; echo "$MSG" >> "$LOG_DIR/monitor.log"; slack_notify "$MSG"; fi; done
mkdir -p $LOG_DIR
find $LOG_DIR -type f -mtime +$LOG_RETENTION -exec gzip {} \;
echo "$(date): Old logs compressed" >> $LOG_DIR/monitor.log
mkdir -p $BACKUP_DIR
BACKUP_NAME="backup-$(date +%F-%H-%M).tar.gz"
tar -czf $BACKUP_DIR/$BACKUP_NAME $BACKUP_SOURCE
echo "$(date): Backup created at $BACKUP_DIR/$BACKUP_NAME" >> $LOG_DIR/monitor.log
