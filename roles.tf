# IAM roles for Prometheus module

# IRSA role for Prometheus to assume cross-account AMP write role
module "prometheus_irsa" {
  source  = "terraform-aws-modules/iam/aws//modules/iam-role-for-service-accounts-eks"
  version = "~> 5.39"

  role_name = "${var.cluster_name}-prometheus-irsa"

  oidc_providers = {
    this = {
      provider_arn = var.oidc_provider_arn
      # bind to the prometheus service account
      namespace_service_accounts = ["${var.namespace}:prometheus-kube-prometheus-prometheus"]
    }
  }

  role_policy_arns = {
    amp_assume = aws_iam_policy.prometheus_amp_assume.arn
  }
}

# IAM Policy to assume the cross-account AMP write role
resource "aws_iam_policy" "prometheus_amp_assume" {
  name = "${var.cluster_name}-prometheus-amp-assume"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = "sts:AssumeRole"
        Resource = var.assume_role
      }
    ]
  })
}
