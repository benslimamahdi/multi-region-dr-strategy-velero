# SOP-01: Infrastructure Setup & Deployment

## Objective
This Standard Operating Procedure (SOP) outlines the steps required to provision the multi-cloud infrastructure and configure the Disaster Recovery backup mechanisms.

## Prerequisites
*   Terraform v1.5+
*   AWS CLI & Azure CLI
*   `kubectl` installed and configured

## 1. Primary Site Provisioning (AWS)
Navigate to the AWS Terraform directory and apply the configuration to spin up the EKS cluster and S3 storage.

```bash
cd terraform/aws-primary
terraform init
terraform apply -auto-approve
```

## 2. Secondary Site Provisioning (Azure)
Provision the failover AKS cluster in Azure.

```bash
cd ../../terraform/azure-secondary
terraform init
terraform apply -auto-approve
```

## 3. DR Configuration
1.  **Credentials**: Run the helper script to generate the Velero cloud credentials file.
    ```bash
    ./scripts/setup-credentials.sh
    ```
    *Log output will be available in `logs/execution.log`*.

2.  **Velero Installation**:
    Deploy Velero to both clusters using the generated credentials and the Helm values found in `k8s/01-velero`.

## 4. Verification
Run the following checks to ensure readiness:
*   [ ] EKS Cluster status is `ACTIVE`.
*   [ ] AKS Cluster status is `Succeeded`.
*   [ ] Velero pods are `Running` in both namespaces.
