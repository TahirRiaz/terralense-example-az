# Architecture Overview

This document provides a detailed architecture overview of the Terralense Azure Demo infrastructure.

## High-Level Architecture

```
┌───────────────────────────────────────────────────────────────────────────┐
│                          Azure Subscription                                │
│                                                                            │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                     FOUNDATION LAYER                              │   │
│  │  ┌────────────────────────────────────────────────────────┐      │   │
│  │  │ Virtual Network (10.0.0.0/16)                          │      │   │
│  │  │  ┌─────────────┬─────────────┬─────────────┬─────────┐│      │   │
│  │  │  │ AKS Subnet  │ App Subnet  │ DB Subnet   │ Mgmt    ││      │   │
│  │  │  │ 10.0.0.0/20 │ 10.0.16.0/24│ 10.0.17.0/24│ Subnet  ││      │   │
│  │  │  │             │             │             │         ││      │   │
│  │  │  └─────────────┴─────────────┴─────────────┴─────────┘│      │   │
│  │  └────────────────────────────────────────────────────────┘      │   │
│  │  ┌──────────────┐  ┌──────────────┐  ┌─────────────────┐       │   │
│  │  │ Main RG      │  │ Network RG   │  │ TF State Storage│       │   │
│  │  └──────────────┘  └──────────────┘  └─────────────────┘       │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                   │                                      │
│                                   │ (Remote State)                       │
│                                   ▼                                      │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                     MONITORING LAYER                              │   │
│  │  ┌────────────────┐  ┌────────────────────┐  ┌─────────────┐   │   │
│  │  │ Log Analytics  │  │ Application        │  │ Action      │   │   │
│  │  │ Workspace      │◄─┤ Insights           │  │ Groups      │   │   │
│  │  └────────────────┘  └────────────────────┘  └─────────────┘   │   │
│  │  ┌────────────────┐  ┌────────────────────┐                     │   │
│  │  │ Metric Alerts  │  │ Azure Dashboard    │                     │   │
│  │  └────────────────┘  └────────────────────┘                     │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                   │                                      │
│                                   │ (Remote State)                       │
│                                   ▼                                      │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                     PLATFORM LAYER                                │   │
│  │  ┌─────────────────────────────────────────────────────────┐     │   │
│  │  │ AKS Cluster                                             │     │   │
│  │  │  ┌──────────┐  ┌──────────┐  ┌──────────┐             │     │   │
│  │  │  │  Node 1  │  │  Node 2  │  │  Node 3  │ (Auto-scale)│     │   │
│  │  │  │ Zone 1   │  │ Zone 2   │  │ Zone 3   │             │     │   │
│  │  │  └──────────┘  └──────────┘  └──────────┘             │     │   │
│  │  │  • Azure CNI  • RBAC  • Secrets Provider              │     │   │
│  │  └─────────────────────────────────────────────────────────┘     │   │
│  │                              ▲                                   │   │
│  │                              │ (Pull Images)                     │   │
│  │  ┌────────────────┐         │         ┌────────────────┐       │   │
│  │  │ Container      │◄────────┘         │ Key Vault      │       │   │
│  │  │ Registry (ACR) │                   │ • Secrets      │       │   │
│  │  │ • Geo-replicate│                   │ • Certs        │       │   │
│  │  └────────────────┘                   └────────────────┘       │   │
│  └──────────────────────────────────────────────────────────────────┘   │
│                                   │                                      │
│                                   │ (Remote State)                       │
│                                   ▼                                      │
│  ┌──────────────────────────────────────────────────────────────────┐   │
│  │                   APPLICATION LAYER                               │   │
│  │  ┌────────────────────────────────────────────────────────┐      │   │
│  │  │ App Service (Linux)                                    │      │   │
│  │  │  • Node.js 18                                          │      │   │
│  │  │  • Managed Identity                                    │      │   │
│  │  │  • App Insights Integration                            │      │   │
│  │  │  • Auto-scale: 1-3 instances                           │      │   │
│  │  └────────────────────────────────────────────────────────┘      │   │
│  │            │                          │                           │   │
│  │            │ (Read/Write)             │ (Store Files)             │   │
│  │            ▼                          ▼                           │   │
│  │  ┌─────────────────────┐    ┌────────────────────┐              │   │
│  │  │ PostgreSQL          │    │ Storage Account    │              │   │
│  │  │ Flexible Server     │    │  • Uploads         │              │   │
│  │  │  • Version 15       │    │  • Backups         │              │   │
│  │  │  • Zone Redundant   │    │  • Versioning      │              │   │
│  │  │  • Backup 7 days    │    └────────────────────┘              │   │
│  │  └─────────────────────┘                                         │   │
│  └──────────────────────────────────────────────────────────────────┘   │
└───────────────────────────────────────────────────────────────────────────┘
```

## Network Architecture

```
┌─────────────────────────────────────────────────────────────┐
│ Virtual Network: vnet-terralense-demo (10.0.0.0/16)        │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ AKS Subnet (10.0.0.0/20)                           │    │
│  │  • 4,094 usable IPs                                │    │
│  │  • NSG: aks-nsg                                    │    │
│  │  • Service Endpoints: None                         │    │
│  │  ┌──────┐ ┌──────┐ ┌──────┐                       │    │
│  │  │ Node │ │ Node │ │ Pods │                       │    │
│  │  └──────┘ └──────┘ └──────┘                       │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ App Services Subnet (10.0.16.0/24)                 │    │
│  │  • 254 usable IPs                                  │    │
│  │  • NSG: app-services-nsg                           │    │
│  │  • Service Endpoints: Microsoft.Web, Storage       │    │
│  │  ┌──────────────┐                                  │    │
│  │  │ App Service  │                                  │    │
│  │  │ VNet Integ.  │                                  │    │
│  │  └──────────────┘                                  │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ Database Subnet (10.0.17.0/24)                     │    │
│  │  • 254 usable IPs                                  │    │
│  │  • NSG: database-nsg (Allow 5432 from VNet)        │    │
│  │  • Service Endpoints: Microsoft.Sql, Storage       │    │
│  │  ┌──────────────┐                                  │    │
│  │  │ PostgreSQL   │                                  │    │
│  │  │ Flex Server  │                                  │    │
│  │  └──────────────┘                                  │    │
│  └────────────────────────────────────────────────────┘    │
│                                                              │
│  ┌────────────────────────────────────────────────────┐    │
│  │ Management Subnet (10.0.18.0/24)                   │    │
│  │  • 254 usable IPs                                  │    │
│  │  • Reserved for jumpboxes, bastion, etc.           │    │
│  └────────────────────────────────────────────────────┘    │
└─────────────────────────────────────────────────────────────┘
```

## Security Architecture

```
┌──────────────────────────────────────────────────────────┐
│                   Security Layers                         │
│                                                           │
│  ┌─────────────────────────────────────────────────┐    │
│  │ Identity & Access Management                    │    │
│  │  • Azure AD Integration (AKS)                   │    │
│  │  • Managed Identities (App Service)             │    │
│  │  • RBAC (All Resources)                         │    │
│  │  • Key Vault Access Policies                    │    │
│  └─────────────────────────────────────────────────┘    │
│                         │                                 │
│                         ▼                                 │
│  ┌─────────────────────────────────────────────────┐    │
│  │ Secret Management                               │    │
│  │  ┌─────────────────────────────────────┐        │    │
│  │  │ Key Vault: kv-terralense-demo       │        │    │
│  │  │  • DB Passwords                     │        │    │
│  │  │  • API Keys                         │        │    │
│  │  │  • Certificates                     │        │    │
│  │  │  • Soft Delete Enabled              │        │    │
│  │  └─────────────────────────────────────┘        │    │
│  └─────────────────────────────────────────────────┘    │
│                         │                                 │
│                         ▼                                 │
│  ┌─────────────────────────────────────────────────┐    │
│  │ Network Security                                │    │
│  │  • NSGs on all subnets                          │    │
│  │  • Private Endpoints (optional)                 │    │
│  │  • Service Endpoints                            │    │
│  │  • TLS 1.2+ enforcement                         │    │
│  └─────────────────────────────────────────────────┘    │
│                         │                                 │
│                         ▼                                 │
│  ┌─────────────────────────────────────────────────┐    │
│  │ Data Protection                                 │    │
│  │  • Storage encryption at rest                   │    │
│  │  • Database encryption                          │    │
│  │  • Backup retention (7-30 days)                 │    │
│  │  • Soft delete on storage                       │    │
│  └─────────────────────────────────────────────────┘    │
│                         │                                 │
│                         ▼                                 │
│  ┌─────────────────────────────────────────────────┐    │
│  │ Monitoring & Auditing                           │    │
│  │  • Activity logs → Log Analytics                │    │
│  │  • Diagnostic settings on all resources         │    │
│  │  • Security Center integration                  │    │
│  │  • Alert on suspicious activities               │    │
│  └─────────────────────────────────────────────────┘    │
└──────────────────────────────────────────────────────────┘
```

## Data Flow

### Web Application Request Flow

```
┌──────────┐
│ Internet │
└────┬─────┘
     │ HTTPS
     ▼
┌────────────────────┐
│ App Service        │
│ app-terralense-... │
└────┬───────────────┘
     │
     ├─────────────────────────┐
     │                         │
     │ 1. Read Config          │ 2. Log Telemetry
     ▼                         ▼
┌─────────────┐         ┌──────────────────┐
│ Key Vault   │         │ App Insights     │
│ (Secrets)   │         │ (Telemetry)      │
└─────────────┘         └──────────────────┘
     │
     │ 3. Query Data
     ▼
┌───────────────────┐
│ PostgreSQL        │
│ (Database)        │
└───────────────────┘
     │
     │ 4. Store/Retrieve Files
     ▼
┌───────────────────┐
│ Storage Account   │
│ (Blob Storage)    │
└───────────────────┘
```

### Container Deployment Flow

```
┌─────────────────┐
│ Developer       │
│ pushes code     │
└────┬────────────┘
     │
     ▼
┌─────────────────┐
│ CI/CD Pipeline  │
│ (GitHub Actions)│
└────┬────────────┘
     │
     │ 1. Build Image
     ▼
┌─────────────────┐
│ ACR             │
│ Container Image │
└────┬────────────┘
     │
     │ 2. Pull Image
     ▼
┌─────────────────┐
│ AKS Cluster     │
│ Deploy Pod      │
└────┬────────────┘
     │
     │ 3. Log Metrics
     ▼
┌─────────────────┐
│ Log Analytics   │
│ Monitoring      │
└─────────────────┘
```

## Remote State Dependencies

```
┌────────────────────────────────────────────┐
│ 01-foundation/terraform.tfstate            │
│                                            │
│ Outputs:                                   │
│  • vnet_id                                 │
│  • subnet_ids (map)                        │
│  • resource_group_name                     │
│  • project_name                            │
│  • environment                             │
│  • location                                │
│  • random_suffix                           │
│  • tfstate_storage_account_name            │
└───────────────┬────────────────────────────┘
                │
                │ data.terraform_remote_state.foundation
                │
     ┌──────────┴─────────┬────────────────────┐
     │                    │                    │
     ▼                    ▼                    ▼
┌─────────────┐    ┌─────────────┐    ┌─────────────┐
│02-monitoring│    │             │    │             │
│             │    │             │    │             │
│ Reads:      │    │             │    │             │
│ • project   │    │             │    │             │
│ • env       │    │             │    │             │
│ • location  │    │             │    │             │
└──────┬──────┘    │             │    │             │
       │           │             │    │             │
       │ data...   │             │    │             │
       │           ▼             │    │             │
       │     ┌─────────────┐    │    │             │
       └────►│03-platform  │    │    │             │
             │             │    │    │             │
             │ Reads:      │    │    │             │
             │ • vnet_id   │    │    │             │
             │ • subnet_ids│    │    │             │
             │ • workspace │◄───┘    │             │
             └──────┬──────┘         │             │
                    │                │             │
                    │ data...        │             │
                    │                │             │
                    ▼                ▼             ▼
               ┌─────────────────────────────────────┐
               │ 04-application                      │
               │                                     │
               │ Reads:                              │
               │ • random_suffix    (foundation)     │
               │ • app_insights_key (monitoring)     │
               │ • key_vault_id     (platform)       │
               └─────────────────────────────────────┘
```

## Deployment Flow

```
Step 1: Foundation                    Time: ~3 min
┌──────────────────────────────────────────────┐
│ • Create resource groups                      │
│ • Deploy VNet and subnets                     │
│ • Configure NSGs                              │
│ • Create state storage                        │
└──────────────────────────────────────────────┘
                  │
                  ▼
Step 2: Monitoring                    Time: ~2 min
┌──────────────────────────────────────────────┐
│ • Create Log Analytics workspace              │
│ • Deploy Application Insights                 │
│ • Configure action groups and alerts          │
│ • Create dashboard                            │
└──────────────────────────────────────────────┘
                  │
                  ▼
Step 3: Platform                      Time: ~15 min
┌──────────────────────────────────────────────┐
│ • Deploy AKS cluster (longest step)           │
│ • Create container registry                   │
│ • Deploy Key Vault                            │
│ • Configure IAM roles                         │
└──────────────────────────────────────────────┘
                  │
                  ▼
Step 4: Application                   Time: ~5 min
┌──────────────────────────────────────────────┐
│ • Deploy App Service                          │
│ • Create PostgreSQL server                    │
│ • Deploy storage account                      │
│ • Configure managed identity                  │
└──────────────────────────────────────────────┘
```

## High Availability & Resilience

```
┌────────────────────────────────────────────────────┐
│                  Availability Zones                 │
│                                                     │
│  ┌──────────────┐  ┌──────────────┐  ┌──────────┐│
│  │   Zone 1     │  │   Zone 2     │  │  Zone 3  ││
│  │              │  │              │  │          ││
│  │ ┌──────────┐ │  │ ┌──────────┐ │  │┌────────┐││
│  │ │AKS Node 1│ │  │ │AKS Node 2│ │  ││AKS N3  │││
│  │ └──────────┘ │  │ └──────────┘ │  │└────────┘││
│  │              │  │              │  │          ││
│  │ ┌──────────┐ │  │ ┌──────────┐ │  │          ││
│  │ │PostgreSQL│ │  │ │PostgreSQL│ │  │          ││
│  │ │ Primary  │◄─┼──┤│  Standby │ │  │          ││
│  │ └──────────┘ │  │ └──────────┘ │  │          ││
│  └──────────────┘  └──────────────┘  └──────────┘│
└────────────────────────────────────────────────────┘
           │                  │
           ▼                  ▼
    ┌─────────────┐    ┌─────────────┐
    │ GRS Storage │◄──►│ Geo Replica │
    │  East US    │    │  West US    │
    └─────────────┘    └─────────────┘
```

## Monitoring & Observability

```
┌─────────────────────────────────────────────────────┐
│              Log Analytics Workspace                 │
│                                                      │
│  ┌────────────────────────────────────────────┐    │
│  │ Data Sources:                              │    │
│  │  • AKS Logs (kube-apiserver, audit, etc.)  │    │
│  │  • App Service Logs (HTTP, console, app)   │    │
│  │  • PostgreSQL Logs (queries, errors)       │    │
│  │  • Storage Metrics (transactions)          │    │
│  │  • Activity Log (subscription-wide)        │    │
│  └────────────────────────────────────────────┘    │
│                       │                             │
│                       ▼                             │
│  ┌────────────────────────────────────────────┐    │
│  │ Kusto Queries & Analytics                  │    │
│  └────────────────────────────────────────────┘    │
│                       │                             │
│         ┌─────────────┴──────────────┐             │
│         ▼                            ▼             │
│  ┌─────────────┐              ┌─────────────┐     │
│  │ Dashboards  │              │   Alerts    │     │
│  │  • Metrics  │              │  • Email    │     │
│  │  • Logs     │              │  • SMS      │     │
│  │  • Custom   │              │  • Webhook  │     │
│  └─────────────┘              └─────────────┘     │
└─────────────────────────────────────────────────────┘
              │
              ▼
┌─────────────────────────────────────────────────────┐
│           Application Insights                       │
│                                                      │
│  • Distributed Tracing                              │
│  • Performance Monitoring                           │
│  • Failure Analytics                                │
│  • Live Metrics Stream                              │
│  • Custom Events & Metrics                          │
└─────────────────────────────────────────────────────┘
```

## Cost Optimization

```
┌────────────────────────────────────────────┐
│ Cost Breakdown (~$255/month)               │
├────────────────────────────────────────────┤
│                                            │
│ ████████████████████████████  55% AKS      │ $140
│ █████████████  22% App Service             │ $55
│ ██████  10% PostgreSQL                     │ $25
│ ████  8% ACR                               │ $20
│ ██  5% Storage & Monitoring                │ $15
│                                            │
└────────────────────────────────────────────┘

Optimization Strategies:
┌────────────────────────────────────────────┐
│ 1. Use B-series VMs for non-prod          │
│ 2. Enable auto-shutdown for dev/test      │
│ 3. Scale down AKS nodes during off-hours  │
│ 4. Use Azure Reservations for production  │
│ 5. Monitor with cost alerts                │
│ 6. Clean up unused resources               │
└────────────────────────────────────────────┘
```

## Disaster Recovery

```
┌────────────────────────────────────────────────┐
│ Backup Strategy                                 │
├────────────────────────────────────────────────┤
│                                                 │
│ PostgreSQL:                                     │
│  • Automated backups: 7 days retention          │
│  • Point-in-time restore                        │
│  • Zone redundancy enabled                      │
│                                                 │
│ Storage:                                        │
│  • Soft delete: 7 days                          │
│  • Versioning enabled                           │
│  • GRS replication (optional)                   │
│                                                 │
│ AKS:                                            │
│  • Multiple availability zones                  │
│  • Cluster auto-scaler                          │
│  • Pod disruption budgets                       │
│                                                 │
│ Terraform State:                                │
│  • Versioning enabled                           │
│  • Soft delete: 30 days                         │
│  • GRS replication                              │
│                                                 │
│ RTO: < 1 hour                                   │
│ RPO: < 15 minutes                               │
└────────────────────────────────────────────────┘
```

## Scaling Strategy

```
Horizontal Scaling:
┌────────────────────────────────────────────┐
│ AKS:          2 → 5 nodes (auto-scale)     │
│ App Service:  1 → 3 instances (auto-scale) │
│ PostgreSQL:   Zone-redundant HA            │
└────────────────────────────────────────────┘

Vertical Scaling:
┌────────────────────────────────────────────┐
│ AKS:          D2s_v3 → D4s_v3 → D8s_v3     │
│ App Service:  B2 → S2 → P1v2               │
│ PostgreSQL:   B1ms → GP → MO               │
└────────────────────────────────────────────┘

Performance Tiers:
┌────────────────────────────────────────────┐
│ Development:  ~$100/month                  │
│ Staging:      ~$255/month (current)        │
│ Production:   ~$500-1000/month             │
└────────────────────────────────────────────┘
```

## Next Steps

For implementation details, see:
- [README.md](README.md) - Complete overview
- [DEPLOYMENT.md](DEPLOYMENT.md) - Deployment guide
- [STRUCTURE.md](STRUCTURE.md) - Repository structure
- Project-specific READMEs in each `projects/*/README.md`
