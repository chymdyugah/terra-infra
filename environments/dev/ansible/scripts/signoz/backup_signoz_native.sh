#!/bin/bash
set -euo pipefail

BUCKET="chymdy-signoz-store"
CLICKHOUSE_CONTAINER="${CLICKHOUSE_CONTAINER:-signoz-telemetrystore-clickhouse-0-0}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
BACKUP_PATH="https://${BUCKET}.s3.us-east-1.amazonaws.com/signoz-backups/${TIMESTAMP}"

echo "Starting SigNoz ClickHouse Backup: $TIMESTAMP"

docker exec "$CLICKHOUSE_CONTAINER" \
  clickhouse-client --query \
  "BACKUP DATABASE default, DATABASE signoz_logs, DATABASE signoz_traces, DATABASE signoz_metrics, DATABASE signoz_metadata, DATABASE signoz_meter TO S3('$BACKUP_PATH') ASYNC"

echo "Backup completed successfully to $BACKUP_PATH"
