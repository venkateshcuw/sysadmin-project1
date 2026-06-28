#!/usr/bin/env bash
# restart-service.sh — Docker container restart script
# CSC 6400 Project 1 | Author: Venkatesh | Date: 2026-06-26

set -euo pipefail

CONTAINER="ministry-web"
HEALTH_URL="http://127.0.0.1:8080/"
LOG_TAG="restart-service"

log() { printf '[%s] %s\n' "$(date '+%Y-%m-%dT%H:%M:%S')" "$*"; }

# ── Phase 1: Confirm container exists ────────────────────────────────────────
log "Checking container: $CONTAINER"
if ! docker inspect "$CONTAINER" > /dev/null 2>&1; then
  log "ERROR: Container '$CONTAINER' not found. Aborting."
  exit 1
fi
log "Container found."

# ── Phase 2: Capture pre-restart state ───────────────────────────────────────
log "Pre-restart status:"
docker inspect --format 'State={{.State.Status}}  Restarts={{.RestartCount}}' "$CONTAINER"
log "Recent logs (last 20 lines):"
docker logs --tail 20 "$CONTAINER" 2>&1 || true

# ── Phase 3: Restart the container ───────────────────────────────────────────
log "Restarting container..."
docker restart "$CONTAINER"
log "Restart command issued."

# ── Phase 4: Verify health via HTTP ──────────────────────────────────────────
log "Waiting 3 seconds for container to come up..."
sleep 3

HTTP_CODE=$(curl -s -o /dev/null -w '%{http_code}' "$HEALTH_URL" || echo "000")
log "Health check HTTP status: $HTTP_CODE"

if [ "$HTTP_CODE" = "200" ]; then
  log "SUCCESS: $CONTAINER is healthy (HTTP 200)."
  exit 0
else
  log "FAILURE: $CONTAINER returned HTTP $HTTP_CODE — manual intervention required."
  docker logs --tail 20 "$CONTAINER" 2>&1 || true
  exit 2
fi
