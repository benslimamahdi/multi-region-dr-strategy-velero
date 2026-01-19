#!/bin/bash

# Source utilities
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"
source "$SCRIPT_DIR/utils.sh"

log_info "Starting Full Deployment Sequence..."

# 1. Prerequisite Checks
log_info "Verifying prerequisites..."
check_command terraform
check_command kubectl
# check_command velero # Optional: User might install it later

# 2. Deploy AWS Primary
log_info "Phase 1: Deploying AWS Primary Infrastructure..."
run_terraform "$PROJECT_ROOT/terraform/aws-primary"

# 3. Deploy Azure Secondary
log_info "Phase 2: Deploying Azure Secondary Infrastructure..."
run_terraform "$PROJECT_ROOT/terraform/azure-secondary"

# 4. Verifying Kubeconfigs
AWS_KUBECONFIG="$PROJECT_ROOT/terraform/aws-primary/kubeconfig"
AZURE_KUBECONFIG="$PROJECT_ROOT/terraform/azure-secondary/kubeconfig"

if [ -f "$AWS_KUBECONFIG" ]; then
    log_success "AWS Kubeconfig found at $AWS_KUBECONFIG"
else
    log_warn "AWS Kubeconfig not found. (Expected if AWS CLI is missing or deployment failed)"
fi

if [ -f "$AZURE_KUBECONFIG" ]; then
    log_success "Azure Kubeconfig found at $AZURE_KUBECONFIG"
else
    log_error "Azure Kubeconfig not found! Deployment might have failed."
fi

# 5. Deploy Application (Optional)
log_info "Phase 3: Deploying Online Boutique to Primary..."

if [ -f "$AWS_KUBECONFIG" ]; then
    export KUBECONFIG=$AWS_KUBECONFIG
    kubectl apply -f "$PROJECT_ROOT/k8s/online-boutique/all-in-one.yaml"
    if [ $? -eq 0 ]; then
        log_success "Application deployed successfully to AWS Primary."
    else
        log_error "Failed to deploy application."
    fi
else
    log_warn "Skipping App Deployment: No AWS Kubeconfig."
fi

log_success "Deployment Complete! 🚀"
log_info "Next Steps:"
log_info "1. Configure Velero using 'velero install' (See runbooks)"
log_info "2. Run './simulate-disaster.sh' to test DR."
