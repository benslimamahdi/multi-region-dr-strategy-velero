# 🔄 Multi-Cloud Failover & Disaster Recovery Guide

> [!IMPORTANT]
> This runbook details the critical "Day 2" operations: backing up the primary site (AWS) and restoring to the secondary site (Azure) during a simulated disaster event.

## 📉 Disaster Simulation & Recovery Workflow

The following sequence describes the failover process:

```mermaid
sequenceDiagram
    participant User
    participant AWS as AWS Primary (US-East-1)
    participant S3 as S3 Backup Bucket
    participant Azure as Azure Secondary (UK-South)

    Note over AWS: Application Running
    User->>AWS: 1. Install Velero & Schedule Backup
    AWS->>S3: Upload Backup (k8s manifests + PV snapshots)
    
    Note over AWS: 💥 DISASTER SIMULATION 💥
    User->>AWS: 2. Delete Namespace / Simulate Outage
    
    Note over Azure: Standby Cluster Ready
    User->>Azure: 3. Configure Velero (Read-Only)
    User->>Azure: 4. Initiate Restore from S3
    S3->>Azure: Download Backup Data
    Azure->>Azure: Recreate Resources
    Note over Azure: Application Restored ✅
```

## 1. Install & Configure Velero (Primary)

Deploy Velero to the AWS cluster to manage backups.

```bash
# Verify context
kubectl config use-context aws-primary

# Install Velero (example command, adjust bucket/secret paths)
velero install \
    --provider aws \
    --bucket <YOUR_BUCKET_NAME> \
    --plugins velero/velero-plugin-for-aws:v1.9.0 \
    --backup-location-config region=us-east-1 \
    --snapshot-location-config region=us-east-1 \
    --secret-file ./credentials-velero
```

### ✅ Verification - Backup
Create a backup of the `online-boutique` namespace.

```bash
velero backup create boutique-backup --include-namespaces default
velero backup describe boutique-backup
```
*Take a screenshot of `Phase: Completed` output.*

## 2. Simulate Disaster

Destructively remove the application from the primary site.

```bash
kubectl delete -f k8s/online-boutique/all-in-one.yaml
# OR
kubectl delete namespace default
```
*Verify acceptance: Application URL should return 404/Connection Refused.*

## 3. Restore to Secondary (Azure)

Switch to the Azure context and restore the application.

```bash
# Switch config
export KUBECONFIG=$PWD/terraform/azure-secondary/kubeconfig

# Install Velero (Point to SAME S3 bucket)
velero install \
    --provider aws \
    --bucket <YOUR_BUCKET_NAME> \
    --plugins velero/velero-plugin-for-aws:v1.9.0 \
    --backup-location-config region=us-east-1 \
    --snapshot-location-config region=us-east-1 \
    --secret-file ./credentials-velero

# Restore
velero restore create --from-backup boutique-backup
```

### ✅ Verification - Restore
Check if pods are coming up in Azure.

```bash
kubectl get pods -n default
kubectl get svc frontend-external
```
*Take a screenshot of the Azure external IP loading the store.*

## 📊 State Schema Summary

| State | Primary (AWS) | Backup (S3) | Secondary (Azure) |
|-------|---------------|-------------|-------------------|
| **Normal** | 🟢 Active | 🔄 Syncing | ⚪ Standby |
| **Disaster** | 🔴 Down | ✅ Secured | ⚪ Standby |
| **Recovery** | 🔴 Down | 🔒 Locked | 🟢 Restored |

> [!TIP]
> Ensure you update your DNS or LoadBalancer endpoints to point to the new Azure IP after restoration to redirect user traffic.
