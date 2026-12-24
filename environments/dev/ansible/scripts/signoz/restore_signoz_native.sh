#!/bin/bash
set -e

# --- Configuration ---
S3_BUCKET="chymdy-signoz-store"
AWS_REGION="us-east-1"
CLICKHOUSE_CONTAINER="signoz-telemetrystore-clickhouse-0-0"

if [ -z "$1" ]; then
    echo "Error: Missing backup timestamp/folder argument."
    echo "Usage: sudo $0 <backup_folder_name>"
    echo "Example: sudo $0 20260729_151501"
    exit 1
fi

BACKUP_FOLDER="$1"
S3_PATH="https://${S3_BUCKET}.s3.${AWS_REGION}.amazonaws.com/signoz-backups/${BACKUP_FOLDER}"

echo "=================================================="
echo "Starting ClickHouse Restore from:"
echo "  ${S3_PATH}"
echo "=================================================="

# 1. Trigger Async Restore into Existing Databases
RESTORE_QUERY="RESTORE \
    DATABASE default, \
    DATABASE signoz_logs, \
    DATABASE signoz_traces, \
    DATABASE signoz_metrics, \
    DATABASE signoz_metadata, \
    DATABASE signoz_meter \
  FROM S3('${S3_PATH}') \
  SETTINGS allow_non_empty_tables = true \
  ASYNC"

echo "Submitting restore query to ClickHouse..."
docker exec ${CLICKHOUSE_CONTAINER} clickhouse-client --query "${RESTORE_QUERY}"

sleep 3

# 2. Monitor Progress via Polling Loop
echo "Monitoring restore status..."
while true; do
    STATUS_LINE=$(docker exec ${CLICKHOUSE_CONTAINER} clickhouse-client --query \
        "SELECT status, num_files, total_size, error FROM system.backups ORDER BY start_time DESC LIMIT 1 FORMAT TabSeparated")

    STATUS=$(echo "$STATUS_LINE" | awk -F'\t' '{print $1}')
    NUM_FILES=$(echo "$STATUS_LINE" | awk -F'\t' '{print $2}')
    TOTAL_SIZE=$(echo "$STATUS_LINE" | awk -F'\t' '{print $3}')
    ERROR_MSG=$(echo "$STATUS_LINE" | awk -F'\t' '{print $4}')

    echo "Status: ${STATUS} | Processed Files: ${NUM_FILES} | Size: ${TOTAL_SIZE} bytes"

    if [ "$STATUS" = "RESTORED" ]; then
        echo "=================================================="
        echo "Restore complete! Running deduplication (OPTIMIZE)..."
        echo "=================================================="

        # 3. Optimize tables to force background deduplication
        docker exec ${CLICKHOUSE_CONTAINER} clickhouse-client --query \
          "OPTIMIZE TABLE signoz_logs.logs FINAL; OPTIMIZE TABLE signoz_traces.signoz_index_v2 FINAL;" || true

        echo "=================================================="
        echo "SUCCESS: ClickHouse restore and optimization finished!"
        echo "=================================================="
        exit 0
    elif [ "$STATUS" = "RESTORE_FAILED" ] || [ "$STATUS" = "FAILED" ]; then
        echo "=================================================="
        echo "ERROR: Restore failed with error:"
        echo "  ${ERROR_MSG}"
        echo "=================================================="
        exit 1
    fi

    sleep 10
done
