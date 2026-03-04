#!/bin/bash

SONAR_PORT=${SONAR_PORT:-9000}

# Check if container is running
if ! docker ps --format '{{.Names}}' | grep -q '^sonarqube$'; then
    echo "SonarQube is not running."
    exit 1
fi

HEALTH=$(docker inspect --format='{{.State.Health.Status}}' sonarqube 2>/dev/null || echo "unknown")
echo "SonarQube status: $HEALTH"
echo "Dashboard: http://localhost:$SONAR_PORT"
