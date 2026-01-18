output "namespace" {
  description = "Prometheus namespace"
  value       = kubernetes_namespace.prometheus.metadata[0].name
}

output "prometheus_service_account_arn" {
  description = "ARN of the Prometheus service account IAM role"
  value       = module.prometheus_irsa.iam_role_arn
}

output "assume_role_arn" {
  description = "ARN of the cross-account role that Prometheus will assume"
  value       = "arn:aws:iam::${var.amp_account_id}:role/${local.assume_role}"
}

output "helm_release_status" {
  description = "Status of the Prometheus Helm release"
  value       = helm_release.prometheus.status
}

output "prometheus_external_labels" {
  description = "External labels configured for Prometheus metrics"
  value = {
    cluster    = var.cluster_name
    account_id = data.aws_caller_identity.current.account_id
  }
}

output "amp_endpoint" {
  description = "Amazon Managed Prometheus remote write endpoint"
  value       = local.amp_endpoint
}
