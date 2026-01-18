# Prometheus Module

Installs Prometheus in EKS cluster and sends metrics to central Amazon Managed Prometheus (AMP) workspace.

## What's Included

- **Prometheus Server**: Collects and forwards metrics to central AMP
- **Node Exporter**: System metrics from each EKS node (CPU, memory, disk, network)
- **Kube State Metrics**: Kubernetes object metrics (pods, services, deployments)
- **Prometheus Operator**: Manages Prometheus resources and CRDs

## Configuration

```hcl
module "prometheus" {
  source = "./modules/prometheus"
  
  namespace         = "monitoring"
  amp_workspace_id  = "ws-xxxxxxxx-xxxx-xxxx-xxxx-xxxxxxxxxxxx"
  cluster_name      = module.eks.cluster_name
  oidc_provider_arn = aws_iam_openid_connect_provider.eks.arn
  assume_role       = "arn:aws:iam::<amp-account>:role/<role-name>"
}
```

## Verification

### 1. Check Pods are Running
```bash
kubectl get pods -n monitoring
# Should see: prometheus, node-exporter, kube-state-metrics, operator pods
```

### 2. Check Prometheus Targets
```bash
# Port forward to Prometheus UI
kubectl port-forward -n monitoring svc/prometheus-kube-prometheus-prometheus 9090:9090

ssh -N -L 9090:127.0.0.1:9090 bastion-host #From the BastionHost
# Visit http://localhost:9090/targets - all should be "UP"
```

### 3. Verify Remote Write
Query in Prometheus UI (`http://localhost:9090/graph`):
```promql
# Check samples being sent to AMP
prometheus_remote_storage_samples_total

# Check for errors
prometheus_remote_storage_samples_failed_total

# Verify metrics flow
rate(prometheus_remote_storage_samples_total[5m])
```

### 4. Check Service Account
```bash
kubectl get serviceaccount prometheus-kube-prometheus-prometheus -n monitoring -o yaml | grep eks.amazonaws.com/role-arn
```

## Troubleshooting

**Pods not starting:**
```bash
kubectl describe pod -n monitoring prometheus-kube-prometheus-prometheus-0
```

**IRSA/Auth issues:**
```bash
kubectl logs -n monitoring prometheus-kube-prometheus-prometheus-0 -c prometheus | grep -i "assume\|role\|auth"
```

**Remote write problems:**
```bash
kubectl logs -n monitoring prometheus-kube-prometheus-prometheus-0 -c prometheus | grep -i "remote"
```

## What Metrics You Get

- **Node Metrics**: `node_cpu_seconds_total`, `node_memory_*`, `node_filesystem_*`
- **Container Metrics**: `container_cpu_usage_seconds_total`, `container_memory_*`
- **Kubernetes Metrics**: `kube_pod_status_phase`, `kube_deployment_*`, `kube_node_*`
- **Prometheus Metrics**: `prometheus_*`, `up` (target health)

All metrics are automatically sent to the central AMP workspace with `cluster` and `account_id` labels.

## Cross-Account Setup

The module creates an IRSA role that assumes role in the central account to write metrics to the AMP workspace.
