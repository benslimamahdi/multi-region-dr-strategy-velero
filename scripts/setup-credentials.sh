#!/bin/bash

# Configuration
# LOG_FILE is relative to script location now
LOG_FILE="../logs/execution.log"
CREDS_FILE="./velero-credentials"

# Ensure regular execution location
cd "$(dirname "$0")" || exit


# Ensure log directory exists
mkdir -p "$(dirname "$LOG_FILE")"

# Logging function
log() {
    local msg="$1"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [SETUP] $msg" | tee -a "$LOG_FILE"
}

log "Starting setup-credentials script..."

# 1. Check for Terraform variables to extract credentials
AWS_TFVARS="../terraform/aws-primary/terraform.tfvars"
AZURE_TFVARS="../terraform/azure-secondary/terraform.tfvars"

if [ ! -f "$AWS_TFVARS" ]; then
    log "ERROR: AWS tfvars file not found at $AWS_TFVARS"
    exit 1
fi

if [ ! -f "$AZURE_TFVARS" ]; then
    log "ERROR: Azure tfvars file not found at $AZURE_TFVARS"
    exit 1
fi

log "Reading credentials from Terraform variables..."

# Extract IDs (fail-safe extraction using grep/cut)
AWS_KEY=$(grep 'aws_access_key' "$AWS_TFVARS" | head -n 1 | cut -d'"' -f2)
AWS_SECRET=$(grep 'aws_secret_key' "$AWS_TFVARS" | head -n 1 | cut -d'"' -f2)

AZURE_SUB=$(grep 'subscription_id' "$AZURE_TFVARS" | head -n 1 | cut -d'"' -f2)
AZURE_TENANT=$(grep 'tenant_id' "$AZURE_TFVARS" | head -n 1 | cut -d'"' -f2)
AZURE_CLIENT=$(grep 'client_id' "$AZURE_TFVARS" | head -n 1 | cut -d'"' -f2)
AZURE_SECRET=$(grep 'client_secret' "$AZURE_TFVARS" | head -n 1 | cut -d'"' -f2)

if [ -z "$AWS_KEY" ] || [ -z "$AZURE_CLIENT" ]; then
    log "ERROR: Failed to extract secrets. Please check tfvars format."
    exit 1
fi

# 2. Configure Local Environment (Optional: exports for current session)
export AWS_ACCESS_KEY_ID="$AWS_KEY"
export AWS_SECRET_ACCESS_KEY="$AWS_SECRET"
export AWS_DEFAULT_REGION="us-east-1"
log "Exported AWS environment variables."

export AZURE_SUBSCRIPTION_ID="$AZURE_SUB"
export AZURE_TENANT_ID="$AZURE_TENANT"
export AZURE_CLIENT_ID="$AZURE_CLIENT"
export AZURE_CLIENT_SECRET="$AZURE_SECRET"
log "Exported Azure environment variables."

# 3. Create Velero Credentials File
# This file is commonly used by Velero to authenticate with object storage
cat > "$CREDS_FILE" <<EOF
[default]
aws_access_key_id=$AWS_KEY
aws_secret_access_key=$AWS_SECRET
EOF

log "Created Velero credentials file at $CREDS_FILE"

# 4. Attempt to verify generic CLI access (Log warning if failed)
if command -v aws &> /dev/null; then
    AWS_ID=$(aws sts get-caller-identity --query "Account" --output text 2>>"$LOG_FILE")
    if [ $? -eq 0 ]; then
        log "Verified AWS Access. Account ID: $AWS_ID"
    else
        log "WARNING: AWS CLI found but authentication failed."
    fi
else
    log "WARNING: 'aws' CLI not found in PATH."
fi

if command -v az &> /dev/null; then
  # Simple login check or attempt login
  log "Attempting Azure login..."
  az login --service-principal -u "$AZURE_CLIENT" -p "$AZURE_SECRET" --tenant "$AZURE_TENANT" >> "$LOG_FILE" 2>&1
  if [ $? -eq 0 ]; then
      log "Verified Azure Access."
  else
      log "WARNING: Azure authentication failed."
  fi
else
    log "WARNING: 'az' CLI not found in PATH."
fi

log "Setup steps completed."
