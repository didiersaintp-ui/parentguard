# ParentGuard System Architecture

## Overview

ParentGuard is a comprehensive parental control platform built on AWS with enterprise-grade infrastructure. This document outlines the complete system architecture, components, and design decisions.

## Architecture Diagram

```
                                    ┌─────────────────────────┐
                                    │    CloudFront CDN       │
                                    │  (Static Assets + API)  │
                                    └───────────┬─────────────┘
                                                │
                                    ┌───────────▼─────────────┐
                                    │     Route53 DNS         │
                                    │  (Global Load Balancer) │
                                    └───────────┬─────────────┘
                                                │
                        ┌───────────────────────┼───────────────────────┐
                        │                       │                       │
              ┌─────────▼─────────┐   ┌────────▼────────┐   ┌─────────▼─────────┐
              │  AWS WAF          │   │  NLB (DNS)      │   │  NLB (VPN)        │
              │  (DDoS + Rules)   │   │                 │   │                   │
              └─────────┬─────────┘   └────────┬────────┘   └─────────┬─────────┘
                        │                      │                       │
              ┌─────────▼─────────┐   ┌────────▼────────┐   ┌─────────▼─────────┐
              │   ALB (API)       │   │  CoreDNS Pods   │   │  WireGuard Pods   │
              │                   │   │  (5-100 pods)   │   │  (2-20 pods)      │
              └─────────┬─────────┘   └────────┬────────┘   └─────────┬─────────┘
                        │                      │                       │
                        │                      │                       │
              ┌─────────▼─────────────────────┬┴───────────────────────┴──────────┐
              │                    EKS Cluster (Multi-AZ)                          │
              │  ┌──────────────┐  ┌──────────────┐  ┌──────────────┐            │
              │  │   Backend    │  │  DNS Filter  │  │ VPN Gateway  │            │
              │  │   (3-50)     │  │   (5-100)    │  │   (2-20)     │            │
              │  └──────┬───────┘  └──────┬───────┘  └──────┬───────┘            │
              └─────────┼──────────────────┼──────────────────┼───────────────────┘
                        │                  │                  │
        ┌───────────────┼──────────────────┼──────────────────┼───────────────┐
        │               │                  │                  │               │
┌───────▼───────┐ ┌────▼─────┐  ┌────────▼────────┐  ┌──────▼──────┐ ┌─────▼─────┐
│ RDS Postgres  │ │  Redis   │  │  S3 Buckets     │  │   SQS/SNS   │ │ Secrets   │
│ (Multi-AZ)    │ │ Cluster  │  │  (Versioned)    │  │   Queues    │ │  Manager  │
│ + Read Replicas│ │ (3 AZs)  │  │                 │  │             │ │           │
└───────────────┘ └──────────┘  └─────────────────┘  └─────────────┘ └───────────┘
```

## Core Components

### 1. API Layer (Backend)

- **Technology**: Node.js 20 + TypeScript
- **Framework**: NestJS
- **Deployment**: EKS (3-50 pods, auto-scaled)
- **Resources**:
  - Requests: 500m CPU, 512Mi Memory
  - Limits: 1000m CPU, 1Gi Memory
- **Features**:
  - RESTful API + GraphQL
  - JWT authentication
  - Rate limiting
  - Request validation
  - Swagger documentation

### 2. DNS Filtering Service

- **Technology**: CoreDNS with custom blocklist plugin
- **Deployment**: EKS (5-100 pods, auto-scaled on QPS)
- **Resources**:
  - Requests: 200m CPU, 256Mi Memory
  - Limits: 500m CPU, 512Mi Memory
- **Features**:
  - Per-family blocklists
  - Category-based filtering
  - Redis caching (1h TTL)
  - Query logging (anonymized)
  - 99.95% uptime SLA
- **Performance**: p99 latency <100ms

### 3. VPN Gateway

- **Technology**: WireGuard
- **Deployment**: EKS (2-20 pods, auto-scaled on connections)
- **Resources**:
  - Requests: 1000m CPU, 1Gi Memory
  - Limits: 2000m CPU, 2Gi Memory
- **Features**:
  - Per-family VPN configs
  - HTTPS filtering (opt-in)
  - Perfect forward secrecy
  - No-logs policy
  - Auto-reconnect

### 4. Data Layer

#### PostgreSQL (RDS)
- **Version**: 15.4
- **Instance**: db.r6g.2xlarge (production)
- **Storage**: 500GB gp3 (IOPS: 3000, Throughput: 125MB/s)
- **Configuration**:
  - Multi-AZ deployment
  - 2 read replicas
  - Automated backups (30-day retention)
  - Point-in-time recovery
  - TimescaleDB extension for metrics
- **Encryption**: At rest (KMS), In transit (SSL/TLS)

#### Redis (ElastiCache)
- **Version**: 7.0
- **Node**: cache.r6g.xlarge
- **Configuration**:
  - Cluster mode (3 shards, 2 replicas each)
  - Multi-AZ with automatic failover
  - AUTH token enabled
  - Encryption at rest and in transit

#### S3
- **Buckets**:
  - `parentguard-prod-data`: User data, telemetry
  - `parentguard-prod-backups`: Automated backups
  - `parentguard-prod-logs`: Application logs
- **Features**:
  - Versioning enabled
  - Lifecycle policies (STANDARD → IA → Glacier)
  - Cross-region replication
  - Server-side encryption (KMS)

### 5. Messaging (SQS/SNS)

- **Queues**:
  - `parentguard-prod-telemetry`: Device telemetry ingestion
  - `parentguard-prod-notifications`: Push notifications
  - `parentguard-prod-analytics`: Analytics processing
- **Topics**:
  - `parentguard-prod-alerts`: CloudWatch alarms
  - `parentguard-prod-events`: System events

## Network Architecture

### VPC Layout

- **CIDR**: 10.0.0.0/16
- **Availability Zones**: 3 (us-east-1a, us-east-1b, us-east-1c)

#### Subnets

**Public Subnets** (10.0.0.0/20, 10.0.16.0/20, 10.0.32.0/20):
- Internet-facing load balancers
- NAT Gateways
- Bastion hosts

**Private Subnets** (10.0.48.0/20, 10.0.64.0/20, 10.0.80.0/20):
- EKS worker nodes
- Application pods
- Internal services

**Database Subnets** (10.0.96.0/20, 10.0.112.0/20, 10.0.128.0/20):
- RDS instances
- ElastiCache clusters
- Isolated from app subnets

### Security

#### Network Security Groups

- **EKS Cluster SG**: Allow API server traffic
- **Node SG**: Allow pod-to-pod, cluster-to-node
- **RDS SG**: Allow only from EKS nodes (port 5432)
- **Redis SG**: Allow only from EKS nodes (port 6379)
- **VPC Endpoints SG**: HTTPS from VPC CIDR

#### Network ACLs

- Public: Allow HTTP/HTTPS inbound, all outbound
- Private: Allow from VPC CIDR, responses from internet
- Database: Allow only from private subnets

### VPC Flow Logs

- Enabled for security monitoring
- Stored in CloudWatch Logs
- 30-day retention

## Kubernetes Architecture

### Node Groups

1. **General Workload** (t3.large):
   - Min: 3, Max: 50, Desired: 10
   - Backend, monitoring, utility pods

2. **High-Memory** (r6g.large, ARM):
   - Min: 1, Max: 10, Desired: 2
   - Analytics, data processing
   - Tainted for memory-intensive workloads

3. **Spot Instances** (t3.large):
   - Min: 2, Max: 20, Desired: 5
   - Non-critical workloads
   - Cost optimization

### Auto-Scaling

#### Cluster Autoscaler
- Automatically adjusts node group sizes
- Based on pending pods and resource utilization
- Scale-down delay: 10 minutes

#### Horizontal Pod Autoscaler (HPA)
- **Backend**: 70% CPU, 80% Memory
- **DNS**: 60% CPU, 500 QPS/pod
- **VPN**: 70% CPU, 500 connections/pod

### Resource Management

- **Requests**: Guaranteed resources
- **Limits**: Maximum allowed resources
- **QoS Classes**: Guaranteed (critical), Burstable (default), BestEffort (batch)

### IRSA (IAM Roles for Service Accounts)

- Pod-level AWS permissions
- No node-level credentials
- Follows principle of least privilege
- Examples:
  - Backend: S3, SQS, SNS access
  - DNS Resolver: DynamoDB (blocklists)
  - VPN Gateway: Secrets Manager

## Monitoring & Observability

### Metrics (Prometheus)

**Collection**:
- API: Request rate, latency, errors
- DNS: Query rate, latency, cache hit ratio
- VPN: Active connections, bandwidth
- Database: Connections, query performance
- Redis: Memory usage, hit rate

**Retention**: 30 days in Prometheus, 1 year in long-term storage

### Logging (ELK Stack)

**Architecture**:
- Filebeat → Logstash → Elasticsearch → Kibana
- 30-day retention in Elasticsearch
- Archived to S3 Glacier after 30 days

**Log Levels**:
- ERROR: Exceptions, failures
- WARN: Anomalies, degradation
- INFO: Significant events
- DEBUG: Detailed troubleshooting (non-prod)

### Tracing (OpenTelemetry + Jaeger)

- Distributed tracing across services
- Request flow visualization
- Performance bottleneck identification
- Sampling: 1% in production, 100% in dev

### Alerting (AlertManager)

**Severity Levels**:
- **Critical**: Page on-call engineer (PagerDuty)
- **Warning**: Slack notification
- **Info**: Logged only

**Alert Routing**:
- Critical → PagerDuty + Slack #critical-alerts
- Warning → Slack #warning-alerts
- Database → Slack #database-alerts

## CI/CD Pipeline

### Backend Pipeline

1. **Lint & Test**:
   - ESLint (code quality)
   - Jest (unit + integration tests)
   - Coverage: >80% required

2. **Security**:
   - Snyk (dependency vulnerabilities)
   - Trivy (container scanning)
   - OWASP ZAP (API security)

3. **Build**:
   - Multi-stage Docker build
   - Multi-arch (amd64, arm64)
   - Push to ECR

4. **Deploy**:
   - Staging: Auto-deploy on `develop`
   - Production: Manual approval on `main`
   - Rolling update strategy
   - Automatic rollback on failure

### Mobile Pipelines

**iOS**:
- SwiftLint → Unit Tests → UI Tests → Build → TestFlight

**Android**:
- ktlint → Unit Tests → Instrumented Tests → Build → Play Store Internal Track
- Enforces Target API 35 (2025 requirement)

### Infrastructure Pipeline

1. **Validate**: `terraform fmt`, `terraform validate`, `tflint`, Checkov
2. **Plan**: Generate and review plan
3. **Apply**: Manual approval for production
4. **Drift Detection**: Daily scheduled checks

## Security

### Encryption

- **At Rest**: All data encrypted with AWS KMS
- **In Transit**: TLS 1.3 for all external communication, mTLS for service-to-service

### Secrets Management

- **AWS Secrets Manager**: API keys, database passwords
- **HashiCorp Vault** (optional): Dynamic secrets, PKI

### WAF Rules

- Rate limiting (100 req/5min per IP)
- SQL injection prevention
- XSS prevention
- Geo-blocking (configurable)

### Compliance

- **GDPR**: Data residency, encryption, right to be forgotten
- **COPPA**: Age verification, parental consent, data minimization
- **SOC 2**: Access controls, audit logging, incident response

## Disaster Recovery

### RTO & RPO

- **RTO**: 4 hours (Recovery Time Objective)
- **RPO**: 1 hour (Recovery Point Objective)

### Backup Strategy

**Daily**:
- RDS automated snapshots (30-day retention)
- Redis snapshots
- Kubernetes resource manifests
- Terraform state

**Weekly**:
- Cross-region RDS snapshot copy
- Full system state backup

### DR Procedures

1. Promote DR database replica
2. Update Route53 to DR region
3. Scale up DR EKS cluster
4. Verify system health
5. Notify stakeholders

**Failover Script**: `infrastructure/scripts/dr-failover.sh`

## Cost Optimization

### Strategies

1. **Spot Instances**: 30% of compute capacity
2. **Reserved Instances**: 1-year commitment for stable workload
3. **S3 Lifecycle**: STANDARD → IA → Glacier
4. **Auto-scaling**: Scale down during off-peak hours
5. **Right-sizing**: Regular review of instance types

### Cost Monitoring

- AWS Cost Explorer dashboards
- Budget alerts ($10k monthly threshold)
- Kubecost for Kubernetes cost allocation
- Monthly cost reports to stakeholders

### Estimated Monthly Costs (Production)

- EKS: $5,000 (compute + control plane)
- RDS: $2,500 (primary + replicas)
- ElastiCache: $1,500
- Data Transfer: $1,000
- S3: $500
- Other Services: $500
- **Total**: ~$11,000/month

## Scalability

### Current Capacity

- **Families**: 100,000
- **Devices**: 1,000,000
- **API Requests**: 10,000/sec peak
- **DNS Queries**: 50,000/sec peak
- **VPN Connections**: 10,000 concurrent

### Scaling Limits

- **Horizontal**: Can scale to 500k families with current architecture
- **Vertical**: Database can scale to db.r6g.16xlarge if needed
- **Regional**: Multi-region deployment for global scale

## SLOs (Service Level Objectives)

- **API Availability**: 99.9% (43 min downtime/month)
- **API Latency**: p95 <500ms, p99 <1s
- **DNS Availability**: 99.95% (22 min downtime/month)
- **DNS Latency**: p99 <100ms
- **Error Rate**: <0.1%

## Contact & Support

- **On-Call Rotation**: PagerDuty
- **Slack**: #parentguard-infra
- **Runbooks**: `/infrastructure/docs/runbooks/`
- **Monitoring**: https://grafana.parentguard.com
