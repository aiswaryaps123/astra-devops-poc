#!/usr/bin/env bash
set -euo pipefail

TARGET="http://localhost:30088/api/status"
COUNT=200

echo "[$(date '+%H:%M:%S')] Sending $COUNT rapid requests to $TARGET to simulate log flood..."
for i in $(seq 1 "$COUNT"); do
  curl -s -o /dev/null "$TARGET?flood=$i" &
  if (( i % 20 == 0 )); then wait; fi
done
wait
echo "[$(date '+%H:%M:%S')] Log flood complete ($COUNT requests sent)."
