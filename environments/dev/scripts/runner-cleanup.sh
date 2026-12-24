#!/bin/bash
set -e

# Define array of runner installation directories
RUNNER_DIRS=(
    "/home/ubuntu/runner6"
    "/home/ubuntu/runner7"
)

# Loop through each runner directory
for RUNNER_DIR in "${RUNNER_DIRS[@]}"; do
    if [ -d "$RUNNER_DIR" ]; then
        echo "Processing cleanup for: $RUNNER_DIR"

        # 1. Clean build workspaces older than 1 day
        if [ -d "$RUNNER_DIR/_work" ]; then
            find "$RUNNER_DIR/_work" -mindepth 2 -maxdepth 2 -mtime +1 -exec rm -rf {} +
        fi

        # 2. Delete diagnostic logs older than 7 days
        if [ -d "$RUNNER_DIR/_diag" ]; then
            find "$RUNNER_DIR/_diag" -type f -name "*.log" -mtime +7 -delete
        fi
    else
        echo "Warning: Directory $RUNNER_DIR does not exist. Skipping."
    fi
done

# 3. System-wide Docker cleanup (runs once for host system)
if command -v docker &> /dev/null; then
    echo "Pruning Docker containers, networks, and images older than 24 hours..."
    docker system prune -af --filter "until=24h"

    echo "Pruning unused Docker volumes..."
    docker volume prune -f
fi
