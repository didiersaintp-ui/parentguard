# Deployment Runbook

## Overview

This runbook covers deployment procedures for ParentGuard infrastructure and applications.

## Prerequisites

- AWS CLI configured with appropriate credentials
- kubectl configured for EKS cluster
- terraform >= 1.6.0
- Docker (for local testing)

## Infrastructure Deployment

### Initial Setup

1. **Create S3 Backend**:
```bash
aws s3 mb s3://parentguard-terraform-state-prod --region us-east-1
aws s3api put-bucket-versioning \
  --bucket parentguard-terraform-state-prod \
  --versioning-configuration Status=Enabled

aws dynamodb create-table \
  --table-name parentguard-terraform-locks \
  --attribute-definitions AttributeName=LockID,AttributeType=S \
  --key-schema AttributeName=LockID,KeyType=HASH \
  --billing-mode PAY_PER_REQUEST \
  --region us-east-1
```

2. **Initialize Terraform**:
```bash
cd infrastructure/terraform/environments/prod
terraform init
```

3. **Plan Infrastructure**:
```bash
terraform plan -out=tfplan
```

4. **Review Plan**:
- Verify all resources
- Check for unintended changes
- Confirm with team lead

5. **Apply Infrastructure**:
```bash
terraform apply tfplan
```

### Deploying Infrastructure Changes

1. **Create Feature Branch**:
```bash
git checkout -b infra/update-eks-version
```

2. **Make Changes**:
- Modify Terraform files
- Update documentation
- Test locally

3. **Push and Create PR**:
```bash
git add .
git commit -m "Update EKS to 1.28"
git push origin infra/update-eks-version
```

4. **CI/CD Pipeline**:
- GitHub Actions validates Terraform
- Generates plan for review
- Manual approval required for production

5. **Apply Changes**:
- Merge PR to main
- GitHub Actions applies changes
- Monitor deployment in Slack

## Application Deployment

### Backend Deployment

#### To Staging

1. **Merge to develop branch**:
```bash
git checkout develop
git merge feature/new-feature
git push origin develop
```

2. **GitHub Actions automatically**:
- Runs tests
- Builds Docker image
- Deploys to staging EKS
- Runs smoke tests

3. **Verify Deployment**:
```bash
kubectl get pods -n parentguard
kubectl logs -f deployment/backend -n parentguard
curl https://api-staging.parentguard.com/health
```

#### To Production

1. **Merge to main branch**:
```bash
git checkout main
git merge develop
git push origin main
```

2. **Manual Approval Required**:
- Go to GitHub Actions
- Review deployment plan
- Click "Approve Deployment"

3. **Monitor Rollout**:
```bash
kubectl rollout status deployment/backend -n parentguard
```

4. **Verify Production**:
```bash
curl https://api.parentguard.com/health
# Check Grafana dashboards
# Review error rates
```

### Rolling Back Deployment

#### Immediate Rollback

```bash
# Connect to cluster
aws eks update-kubeconfig --name parentguard-prod --region us-east-1

# Rollback to previous version
kubectl rollout undo deployment/backend -n parentguard

# Monitor rollback
kubectl rollout status deployment/backend -n parentguard

# Verify health
kubectl get pods -n parentguard -l app=backend
```

#### Rollback to Specific Version

```bash
# View deployment history
kubectl rollout history deployment/backend -n parentguard

# Rollback to specific revision
kubectl rollout undo deployment/backend --to-revision=3 -n parentguard
```

### DNS Resolver Deployment

```bash
# Update DNS resolver image
kubectl set image deployment/dns-resolver \
  coredns=ACCOUNT_ID.dkr.ecr.us-east-1.amazonaws.com/parentguard-dns-resolver:v1.2.3 \
  -n parentguard

# Monitor rollout
kubectl rollout status deployment/dns-resolver -n parentguard

# Test DNS resolution
dig @dns-resolver.parentguard.com example.com
```

### VPN Gateway Deployment

```bash
# VPN gateway requires careful rollout due to active connections
# Use rolling update with maxUnavailable: 0

kubectl apply -f infrastructure/kubernetes/overlays/prod/vpn-gateway-patch.yaml

# Monitor active connections
kubectl exec -n parentguard deployment/vpn-gateway -- wg show

# Verify new pods can handle connections
kubectl logs -f -n parentguard -l app=vpn-gateway --tail=100
```

## Database Migrations

### Running Migrations

1. **Create Migration Job**:
```yaml
apiVersion: batch/v1
kind: Job
metadata:
  name: db-migration-v1-2-3
  namespace: parentguard
spec:
  template:
    spec:
      containers:
        - name: migrate
          image: backend:v1.2.3
          command: ["npm", "run", "migrate"]
          env:
            - name: DATABASE_URL
              valueFrom:
                secretKeyRef:
                  name: database-credentials
                  key: url
      restartPolicy: Never
  backoffLimit: 3
```

2. **Apply Migration**:
```bash
kubectl apply -f migration-job.yaml
kubectl wait --for=condition=complete job/db-migration-v1-2-3 -n parentguard --timeout=300s
```

3. **Verify Migration**:
```bash
kubectl logs job/db-migration-v1-2-3 -n parentguard
```

### Rollback Migration

```bash
# Connect to database
kubectl port-forward svc/backend 5432:5432 -n parentguard

# In another terminal, connect with psql
psql -h localhost -U postgres -d parentguard

# Run rollback SQL
BEGIN;
-- Rollback statements here
COMMIT;
```

## Scaling

### Manual Scaling

#### Scale Deployment
```bash
kubectl scale deployment/backend --replicas=20 -n parentguard
```

#### Scale Node Group
```bash
aws eks update-nodegroup-config \
  --cluster-name parentguard-prod \
  --nodegroup-name general \
  --scaling-config minSize=5,maxSize=100,desiredSize=20 \
  --region us-east-1
```

### Adjust HPA

```bash
kubectl edit hpa backend -n parentguard

# Change maxReplicas value
# Save and exit
```

## Troubleshooting Common Issues

### Pods Not Starting

```bash
# Check pod status
kubectl get pods -n parentguard

# Describe pod for events
kubectl describe pod POD_NAME -n parentguard

# Check logs
kubectl logs POD_NAME -n parentguard

# Common issues:
# - ImagePullBackOff: Check ECR permissions
# - CrashLoopBackOff: Check application logs
# - Pending: Check node capacity
```

### High Error Rates

```bash
# Check recent logs
kubectl logs -f deployment/backend -n parentguard --tail=1000 | grep ERROR

# Check metrics
kubectl top pods -n parentguard

# Check database connections
kubectl exec -n parentguard deployment/backend -- \
  node -e "require('pg').Pool().totalCount"
```

### DNS Issues

```bash
# Test DNS resolution
kubectl run -it --rm debug --image=busybox --restart=Never -- nslookup google.com

# Check CoreDNS logs
kubectl logs -n kube-system -l k8s-app=kube-dns

# Check DNS resolver logs
kubectl logs -n parentguard -l app=dns-resolver
```

## Health Checks

### Pre-Deployment Checks

- [ ] All tests passing
- [ ] Security scans clean
- [ ] Database migrations tested
- [ ] Rollback plan prepared
- [ ] Stakeholders notified

### Post-Deployment Checks

- [ ] All pods running
- [ ] Health endpoints responding
- [ ] Error rates normal
- [ ] Latency within SLO
- [ ] No spike in alerts

## Emergency Contacts

- **On-Call Engineer**: PagerDuty
- **Engineering Lead**: Slack @eng-lead
- **DevOps Team**: Slack #parentguard-infra
- **Incident Channel**: Slack #incidents

## Additional Resources

- Architecture Docs: `/infrastructure/docs/architecture/`
- Monitoring: https://grafana.parentguard.com
- Logs: https://kibana.parentguard.com
- APM: https://jaeger.parentguard.com
