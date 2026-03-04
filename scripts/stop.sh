#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(dirname "$SCRIPT_DIR")"

cd "$ROOT_DIR"

echo "Stopping SonarQube server..."
docker compose down

echo "SonarQube stopped. Data volumes preserved."
echo ""
echo "To remove all data (clean slate), run:"
echo "  cd $(basename "$ROOT_DIR") && docker compose down -v"
