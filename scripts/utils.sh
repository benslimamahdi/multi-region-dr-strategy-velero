#!/bin/bash

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Logging functions
log_info() {
    echo -e "${BLUE}[INFO] $(date +'%Y-%m-%d %H:%M:%S') - $1${NC}"
}

log_success() {
    echo -e "${GREEN}[SUCCESS] $(date +'%Y-%m-%d %H:%M:%S') - $1${NC}"
}

log_warn() {
    echo -e "${YELLOW}[WARN] $(date +'%Y-%m-%d %H:%M:%S') - $1${NC}"
}

log_error() {
    echo -e "${RED}[ERROR] $(date +'%Y-%m-%d %H:%M:%S') - $1${NC}" >&2
}

# Check if a command exists
check_command() {
    if command -v "$1" &> /dev/null; then
        return 0
    elif command -v "$1.exe" &> /dev/null; then
        return 0
    else
        log_error "$1 is not installed. Please install it to proceed."
        exit 1
    fi
}

# Check if a file exists
check_file() {
    if [ ! -f "$1" ]; then
        log_error "File not found: $1"
        exit 1
    fi
}

# Terraform Apply Helper
run_terraform() {
    local dir=$1
    log_info "Deploying Infrastructure in $dir..."
    
    cd "$dir" || exit
    
    # Check for tfvars
    if [ ! -f "terraform.tfvars" ]; then
        log_error "terraform.tfvars missing in $dir. Copy terraform.tfvars.template and add credentials."
        exit 1
    fi

    check_command terraform
    
    terraform init -input=false
    terraform apply -auto-approve -input=false
    
    if [ $? -eq 0 ]; then
        log_success "Terraform Apply in $dir successful."
    else
        log_error "Terraform Apply in $dir failed."
        exit 1
    fi
    
    cd - > /dev/null
}
