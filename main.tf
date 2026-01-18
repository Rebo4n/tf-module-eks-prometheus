# Prometheus Module
# Installs Prometheus in EKS cluster and configures remote write to central AMP workspace

locals {
  amp_endpoint = "https://aps-workspaces.${data.aws_region.current.name}.amazonaws.com/workspaces/${var.amp_workspace_id}/api/v1/remote_write"
}

# Create namespace
resource "kubernetes_namespace" "prometheus" {
  metadata {
    name = var.namespace
    labels = {
      "name" = var.namespace
    }
  }
}

# Kubernetes Service Account with IRSA annotation
resource "kubernetes_service_account" "prometheus" {
  metadata {
    name      = "prometheus-kube-prometheus-prometheus"
    namespace = kubernetes_namespace.prometheus.metadata[0].name
    annotations = {
      "eks.amazonaws.com/role-arn" = module.prometheus_irsa.iam_role_arn
    }
  }

  depends_on = [kubernetes_namespace.prometheus]
}

# Helm release for kube-prometheus-stack
resource "helm_release" "prometheus" {
  name       = "prometheus"
  repository = "https://prometheus-community.github.io/helm-charts"
  chart      = "kube-prometheus-stack"
  version    = var.chart_version
  namespace  = kubernetes_namespace.prometheus.metadata[0].name

  # Default values for AMP integration
  values = [
    yamlencode({
      prometheus = {
        serviceAccount = {
          create = false
          name   = kubernetes_service_account.prometheus.metadata[0].name
        }
        prometheusSpec = {
          # External labels for all metrics
          externalLabels = {
            cluster    = var.cluster_name
            account_id = data.aws_caller_identity.current.account_id
          }
          
          # Remote write configuration to central AMP
          remoteWrite = [
            {
              url = local.amp_endpoint
              sigv4 = {
                region = data.aws_region.current.name
                roleArn = var.assume_role
              }
              writeRelabelConfigs = [
                {
                  sourceLabels = ["__name__"]
                  regex = "(up|container_.*|kubernetes_.*|node_.*)"
                  action = "keep"
                }
              ]
            }
          ]
          
          # Resource limits - reduced as requested
          resources = {
            limits = {
              cpu    = "200m"
              memory = "512Mi"
            }
            requests = {
              cpu    = "100m"
              memory = "256Mi"
            }
          }
          
          # No local retention - everything goes to central account
          retention = "2h"
          retentionSize = "1GB"
        }
      }
      
      # Disable Grafana and AlertManager
      grafana = {
        enabled = false
      }
      
      alertmanager = {
        enabled = false
      }
      
      # Node exporter
      nodeExporter = {
        enabled = true
      }
      
      # kube-state-metrics
      kubeStateMetrics = {
        enabled = true
      }
      
      # Prometheus operator
      prometheusOperator = {
        enabled = true
      }
    }),
    var.values_yaml
  ]

  depends_on = [
    kubernetes_namespace.prometheus,
    kubernetes_service_account.prometheus
  ]
}
