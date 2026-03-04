#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$ROOT_DIR"

echo "Starting SonarQube server..."
docker compose up -d

echo ""
echo "Waiting for SonarQube to be ready (this may take 2-3 minutes)..."
echo ""

# Wait for healthy status
MAX_ATTEMPTS=30
ATTEMPT=0

while [ $ATTEMPT -lt $MAX_ATTEMPTS ]; do
    HEALTH=$(docker inspect --format='{{.State.Health.Status}}' sonarqube 2>/dev/null || echo "unknown")

    if [ "$HEALTH" = "healthy" ]; then
        SONAR_PORT=${SONAR_PORT:-9000}
        echo "SonarQube is ready!"
        echo ""
        echo "Dashboard: http://localhost:$SONAR_PORT"
        echo "Default credentials: admin / admin"
        echo ""
        echo "First-time setup:"
        echo "  1. Login and change the default password"
        echo "  2. Generate a token: My Account > Security > Generate Token"
        echo "  3. Use the token when scanning from your project"
        exit 0
    fi

    ATTEMPT=$((ATTEMPT + 1))
    echo "  Attempt $ATTEMPT/$MAX_ATTEMPTS - Status: $HEALTH"
    sleep 10
done

echo ""
echo "SonarQube is still starting. Check logs with:"
echo "  docker logs -f sonarqube"
