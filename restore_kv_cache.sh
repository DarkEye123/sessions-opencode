#!/bin/bash
# Restore KV cache - use most recent if no argument
# opencode session IDs are stored in: /root/.local/share/opencode/storage/session_diff/
# Example: ses_30731d099ffeYvhe9DHn6a7Xup.json
if [[ -z "$1" ]]; then
  FILENAME=$(ls -t /root/kv_cache/kv_cache_*.bin 2>/dev/null | head -1)
  if [[ -z "$FILENAME" ]]; then
    echo "✗ No cached files found in /root/kv_cache/"
    exit 1
  fi
  FILENAME=$(basename "$FILENAME")
  echo "✓ Using most recent: $FILENAME"
else
  FILENAME="$1"
fi
RESPONSE=$(curl -sf -X POST "http://localhost:8080/slots/0?action=restore" \
  -H "Content-Type: application/json" \
  -d "{\"filename\": \"$FILENAME\"}" 2>&1)
if [[ $? -eq 0 ]]; then
  echo "✓ Restored $FILENAME"
else
  echo "✗ Failed to restore: $RESPONSE" >&2
  exit 1
fi
