# PowerShell Script to Invalidate/Delete Cloud Credentials
# Usage: ./invalidate-credentials.ps1

Write-Host "Starting Credential Cleanup..." -ForegroundColor Yellow

# 1. AWS Credentials Cleanup
# Attempts to delete the access key used in the demo.
# Note: Requires AWS CLI to be configured with permissions to delete its own key or root.
$AWSKey = $env:AWS_ACCESS_KEY_ID
if ($AWSKey) {
    Write-Host "Found AWS Key in environment. Attempting deletion..."
    # aws iam delete-access-key --access-key-id $AWSKey --user-name <User>
    # Since we don't have the user name readily available without a lookup:
    Write-Host "Please manually delete AWS Access Key: $AWSKey from the IAM Console to ensure security." -ForegroundColor Red
} else {
    Write-Host "No AWS Key found in environment variables."
}

# 2. Azure Service Principal Cleanup
# Attempts to delete the SP
$AzureAppId = $env:AZURE_CLIENT_ID
if ($AzureAppId) {
    Write-Host "Found Azure Client ID. Attempting deletion..."
    # az ad sp delete --id $AzureAppId
    Write-Host "Run 'az ad sp delete --id $AzureAppId' to invalidate this Service Principal." -ForegroundColor Cyan
} else {
    Write-Host "No Azure Client ID found in environment variables."
}

# 3. Local File Cleanup
$SensitiveFiles = @(
    "..\terraform\aws-primary\terraform.tfvars",
    "..\terraform\azure-secondary\terraform.tfvars",
    ".\velero-credentials"
)

foreach ($File in $SensitiveFiles) {
    if (Test-Path $File) {
        Remove-Item $File -Force
        Write-Host "Deleted sensitive file: $File" -ForegroundColor Green
    } else {
        Write-Host "File not found (already clean): $File" -ForegroundColor Gray
    }
}

Write-Host "Cleanup script completed. Please verify cloud consoles manually." -ForegroundColor Yellow
