variable "namespace" {
  description = "Kubernetes namespace to install Prometheus"
  type        = string
  default     = "monitoring"
}

variable "chart_version" {
  description = "Helm chart version for kube-prometheus-stack"
  type        = string
  default     = "55.5.0"
}

variable "amp_account_id" {
  description = "AWS account ID where the central AMP workspace is located"
  type        = string
  default     = "524356681644"
}

variable "amp_workspace_id" {
  description = "Amazon Managed Prometheus workspace ID in the central account"
  type        = string
}

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "oidc_provider_arn" {
  description = "EKS cluster OIDC provider ARN"
  type        = string
}

variable "values_yaml" {
  description = "Additional Helm values as YAML string (optional)"
  type        = string
  default     = ""
}

variable "assume_role" {
  description = "ARN of the role to assume for remote write to AMP"
  type        = string
}
