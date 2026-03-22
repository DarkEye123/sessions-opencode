#!/bin/bash
# Save KV cache with timestamp-based filename
# opencode session IDs are stored in: /root/.local/share/opencode/storage/session_diff/
# Example: ses_30731d099ffeYvhe9DHn6a7Xup.json
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
FILENAME="kv_cache_${TIMESTAMP}.bin"
RESPONSE=$(curl -sf -X POST "http://localhost:8080/slots/0?action=save" \
  -H "Content-Type: application/json" \
  -d "{\"filename\": \"$FILENAME\"}" 2>&1)
if [[ $? -eq 0 ]]; then
  echo "✓ Saved to $FILENAME"
else
  echo "✗ Failed to save: $RESPONSE" >&2
  exit 1
fi
