# Multi-Region Disaster Recovery Strategy for Kubernetes (Velero)

![CI/CD](https://img.shields.io/badge/build-passing-brightgreen)
![Terraform](https://img.shields.io/badge/terraform-v1.5+-623CE4)
![Kubernetes](https://img.shields.io/badge/kubernetes-v1.29-326ce5)
![Cloud](https://img.shields.io/badge/cloud-AWS%20%7C%20Azure-orange)

## Project Overview
This repository implements a production-grade Disaster Recovery (DR) strategy for Kubernetes applications. It leverages **Velero** to orchestrate the backup and restoration of cluster resources and persistent volumes across a multi-cloud architecture (AWS Primary → Azure Secondary), ensuring resilient business continuity with an **RPO of < 1 hour**.

## Architecture High-Level
![Architecture Diagram](docs/architecture.png)

The system is designed for high availability:
*   **Primary Region**: AWS (EKS) hosting the active workload.
*   **DR Region**: Azure (AKS) serving as the failover target.
*   **Data Replication**: Automated scheduled backups to S3-compatible object storage.

## Key Features
*   **Dual-Cloud redundancy**: Eliminates single-cloud vendor lock-in risks.
*   **Infrastructure as Code (IaC)**: Modular Terraform for reproducible environments.
*   **Automated Runbooks**: Scripted failover scenarios (`scripts/simulate-disaster.sh`).
*   **Cost Optimized**: Uses spot/burstable instances for DR sites to minimize idle costs.

## Repository Structure
```plaintext
multi-cloud-dr-velero/
├── docs/               # Architecture diagrams and SOPs
├── terraform/          # IaC for AWS and Azure
├── k8s/                # Kubernetes manifests (Velero, Apps)
└── scripts/            # Automation for setup and chaos engineering
```

## Getting Started
For detailed deployment instructions, please refer to the [Standard Operating Procedure (SOP)](docs/runbooks/01-setup.md).

## Disaster Recovery Drill
To validate the RPO compliance, follow the [Failover Runbook](docs/runbooks/02-failover.md) to simulate a complete region outage and restoration.

---
*Maintained by DevOps Engineering Team*
