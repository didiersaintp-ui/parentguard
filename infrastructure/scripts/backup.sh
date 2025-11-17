#!/bin/bash
# Backup script for ParentGuard infrastructure
# Creates automated backups of databases and critical data

set -euo pipefail

# Configuration
BACKUP_BUCKET="s3://parentguard-backups"
BACKUP_DATE=$(date +%Y%m%d-%H%M%S)
RETENTION_DAYS=30

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo -e "${GREEN}[$(date +'%Y-%m-%d %H:%M:%S')]${NC} $1"
}

error() {
    echo -e "${RED}[$(date +'%Y-%m-%d %H:%M:%S')] ERROR:${NC} $1" >&2
}

warn() {
    echo -e "${YELLOW}[$(date +'%Y-%m-%d %H:%M:%S')] WARNING:${NC} $1"
}

# Backup RDS PostgreSQL
backup_rds() {
    log "Creating RDS snapshot..."

    DB_INSTANCE_ID="parentguard-prod-db"
    SNAPSHOT_ID="${DB_INSTANCE_ID}-${BACKUP_DATE}"

    aws rds create-db-snapshot \
        --db-instance-identifier "$DB_INSTANCE_ID" \
        --db-snapshot-identifier "$SNAPSHOT_ID" \
        --tags Key=Backup,Value=Automated Key=Date,Value="$BACKUP_DATE"

    log "RDS snapshot created: $SNAPSHOT_ID"

    # Export snapshot to S3 for cross-region backup
    log "Exporting snapshot to S3..."
    aws rds start-export-task \
        --export-task-identifier "${SNAPSHOT_ID}-export" \
        --source-arn "arn:aws:rds:us-east-1:ACCOUNT_ID:snapshot:$SNAPSHOT_ID" \
        --s3-bucket-name "parentguard-backups" \
        --s3-prefix "rds-exports/${BACKUP_DATE}/" \
        --iam-role-arn "arn:aws:iam::ACCOUNT_ID:role/rds-s3-export-role" \
        --kms-key-id "arn:aws:kms:us-east-1:ACCOUNT_ID:key/KMS_KEY_ID"
}

# Backup ElastiCache Redis
backup_redis() {
    log "Creating Redis snapshot..."

    CLUSTER_ID="parentguard-prod-redis"
    SNAPSHOT_ID="${CLUSTER_ID}-${BACKUP_DATE}"

    aws elasticache create-snapshot \
        --replication-group-id "$CLUSTER_ID" \
        --snapshot-name "$SNAPSHOT_ID"

    log "Redis snapshot created: $SNAPSHOT_ID"
}

# Backup Kubernetes resources
backup_kubernetes() {
    log "Backing up Kubernetes resources..."

    BACKUP_DIR="/tmp/k8s-backup-${BACKUP_DATE}"
    mkdir -p "$BACKUP_DIR"

    # Backup all namespaces
    kubectl get all,configmaps,secrets,pvc --all-namespaces -o yaml > "$BACKUP_DIR/all-resources.yaml"

    # Backup CRDs
    kubectl get crd -o yaml > "$BACKUP_DIR/crds.yaml"

    # Compress and upload to S3
    tar -czf "${BACKUP_DIR}.tar.gz" -C /tmp "$(basename $BACKUP_DIR)"
    aws s3 cp "${BACKUP_DIR}.tar.gz" "${BACKUP_BUCKET}/kubernetes/${BACKUP_DATE}/"

    # Cleanup
    rm -rf "$BACKUP_DIR" "${BACKUP_DIR}.tar.gz"

    log "Kubernetes backup completed"
}

# Backup Terraform state
backup_terraform_state() {
    log "Backing up Terraform state..."

    aws s3 cp s3://parentguard-terraform-state/ \
        "${BACKUP_BUCKET}/terraform-state/${BACKUP_DATE}/" \
        --recursive

    log "Terraform state backup completed"
}

# Cleanup old backups
cleanup_old_backups() {
    log "Cleaning up backups older than $RETENTION_DAYS days..."

    # Delete old RDS snapshots
    OLD_SNAPSHOTS=$(aws rds describe-db-snapshots \
        --db-instance-identifier parentguard-prod-db \
        --query "DBSnapshots[?SnapshotCreateTime<='$(date -d "$RETENTION_DAYS days ago" -Iseconds)'].DBSnapshotIdentifier" \
        --output text)

    for snapshot in $OLD_SNAPSHOTS; do
        warn "Deleting old RDS snapshot: $snapshot"
        aws rds delete-db-snapshot --db-snapshot-identifier "$snapshot"
    done

    # Delete old S3 backups
    aws s3 ls "${BACKUP_BUCKET}/" --recursive | \
        while read -r line; do
            createDate=$(echo "$line" | awk '{print $1" "$2}')
            createDateSec=$(date --date="$createDate" +%s)
            olderThan=$(date --date="$RETENTION_DAYS days ago" +%s)
            if [[ $createDateSec -lt $olderThan ]]; then
                fileName=$(echo "$line" | awk '{print $4}')
                if [[ $fileName != "" ]]; then
                    warn "Deleting old backup: $fileName"
                    aws s3 rm "${BACKUP_BUCKET}/${fileName}"
                fi
            fi
        done

    log "Cleanup completed"
}

# Send notification
send_notification() {
    local status=$1
    local message=$2

    # Send to Slack
    curl -X POST "$SLACK_WEBHOOK_URL" \
        -H 'Content-Type: application/json' \
        -d "{\"text\":\"Backup ${status}: ${message}\"}"
}

# Main execution
main() {
    log "Starting backup process..."

    START_TIME=$(date +%s)

    # Run backups
    backup_rds || error "RDS backup failed"
    backup_redis || error "Redis backup failed"
    backup_kubernetes || error "Kubernetes backup failed"
    backup_terraform_state || error "Terraform state backup failed"
    cleanup_old_backups || warn "Cleanup encountered errors"

    END_TIME=$(date +%s)
    DURATION=$((END_TIME - START_TIME))

    log "Backup process completed in ${DURATION} seconds"
    send_notification "SUCCESS" "All backups completed in ${DURATION}s"
}

# Run main function
main "$@"
