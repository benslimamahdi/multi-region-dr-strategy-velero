#!/bin/bash

# Configuration
LOG_FILE="../logs/execution.log"
NAMESPACE="velero-demo-app"

# Ensure regular execution location
cd "$(dirname "$0")" || exit

# Ensure log directory exists
mkdir -p "$(dirname "$LOG_FILE")"

# Logging function
log() {
    local msg="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [DISASTER] $msg" | tee -a "$LOG_FILE"
}

log "Starting Disaster Simulation (Chaos Monkey)..."

# 1. Verify kubectl availability
if ! command -v kubectl &> /dev/null; then
    log "ERROR: kubectl not found."
    exit 1
fi

# 2. Check Context
CTX=$(kubectl config current-context 2>/dev/null)
log "Current Cluster Context: $CTX"

# Safety check: Assuming the primary cluster context contains "aws" or user confirmed
# In a real script, prompt the user. For automation test, we proceed if we find the resource.

log "Checking for existence of namespace: $NAMESPACE"
if kubectl get namespace "$NAMESPACE" &> /dev/null; then
    log "Namespace $NAMESPACE found. Proceeding with destruction."
    
    # Simulate Disaster
    log "ACTION: Deleting namespace $NAMESPACE..."
    kubectl delete namespace "$NAMESPACE" --wait=false >> "$LOG_FILE" 2>&1
    
    log "Deletion initiated. Application is going down."
else
    log "Namespace $NAMESPACE not found. Is the application deployed?"
fi

log "Disaster simulation script finished."
