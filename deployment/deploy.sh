
#!/bin/bash

set -Eeuo pipefail

PROJECT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$PROJECT_DIR"

ACTIVE_FILE="nginx/active.conf"
TEMP_FILE="nginx/active.conf.tmp"

echo "=================================="
echo "   BLUE-GREEN DEPLOYMENT SYSTEM"
echo "=================================="

# Identify active and target environments
if grep -q "server blue:5000" "$ACTIVE_FILE"; then
    CURRENT="blue"
    TARGET="green"
    EXPECTED_VERSION="2.0"
else
    CURRENT="green"
    TARGET="blue"
    EXPECTED_VERSION="1.0"
fi

echo "Current environment: $CURRENT"
echo "Target environment:  $TARGET"
echo "Expected version:    $EXPECTED_VERSION"

# Check target container is running
if ! docker compose ps --status running --services | grep -qx "$TARGET"; then
    echo "ERROR: Target container is not running."
    exit 1
fi

# Check target health and expected version
echo "Checking target environment..."

if ! docker compose exec -T "$TARGET" python -c \
"import urllib.request, json; d=json.load(urllib.request.urlopen('http://localhost:5000/health', timeout=5)); assert d['status']=='healthy' and d['version']=='$EXPECTED_VERSION'"; then
    echo "ERROR: Target environment is unhealthy or version mismatch."
    exit 1
fi

echo "Target environment is healthy."

# Prepare temporary Nginx configuration
echo "Preparing traffic switch..."

cat > "$TEMP_FILE" <<EOF
upstream active_backend {
    server $TARGET:5000;
}
EOF

# Preserve the original configuration before switching
cp "$ACTIVE_FILE" "$ACTIVE_FILE.rollback"

# Replace the configuration file contents without replacing its inode
cat "$TEMP_FILE" > "$ACTIVE_FILE"
rm -f "$TEMP_FILE"

# Validate Nginx configuration
if ! docker compose exec -T nginx nginx -t; then
    echo "ERROR: Invalid Nginx configuration. Restoring previous configuration."
    cat "$ACTIVE_FILE.rollback" > "$ACTIVE_FILE"
    rm -f "$ACTIVE_FILE.rollback"
    exit 1
fi

# Reload Nginx
if ! docker compose exec -T nginx nginx -s reload; then
    echo "ERROR: Nginx reload failed. Rolling back."
    cat "$ACTIVE_FILE.rollback" > "$ACTIVE_FILE"
    docker compose exec -T nginx nginx -s reload
    rm -f "$ACTIVE_FILE.rollback"
    exit 1
fi
# Verify the deployment through Nginx
echo "Verifying deployment..."

if ! RESPONSE=$(curl --fail --silent --show-error --max-time 5 http://localhost/health); then
    echo "ERROR: Deployment verification failed."
    echo "Rolling back to $CURRENT..."

    cat "$ACTIVE_FILE.rollback" > "$ACTIVE_FILE"
    docker compose exec -T nginx nginx -s reload
    rm -f "$ACTIVE_FILE.rollback"
    exit 1
fi
# Simulate verification failure for rollback testing
if [[ "${SIMULATE_VERIFY_FAILURE:-false}" == "true" ]]; then
    echo "SIMULATION: Forcing verification failure..."
    RESPONSE='{"status":"healthy","version":"0.0"}'
fi
# Verify the expected version is actually serving traffic
if ! echo "$RESPONSE" | python3 -c \
"import sys, json; d=json.load(sys.stdin); assert d['status']=='healthy' and d['version']=='$EXPECTED_VERSION'"; then
    echo "ERROR: Unexpected application version. Rolling back."

    cat "$ACTIVE_FILE.rollback" > "$ACTIVE_FILE"
    docker compose exec -T nginx nginx -s reload
    rm -f "$ACTIVE_FILE.rollback"
    exit 1
fi

rm -f "$ACTIVE_FILE.rollback"

echo ""
echo "=================================="
echo "   DEPLOYMENT SUCCESSFUL"
echo "=================================="
echo "Previous environment: $CURRENT"
echo "Active environment:   $TARGET"
echo "Version deployed:     $EXPECTED_VERSION"
echo "Traffic switched successfully."

