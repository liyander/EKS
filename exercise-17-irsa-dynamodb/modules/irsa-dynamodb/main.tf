data "tls_certificate" "oidc" {
  url = data.aws_eks_cluster.this.identity[0].oidc[0].issuer
}

locals {
  oidc_issuer      = data.aws_eks_cluster.this.identity[0].oidc[0].issuer
  oidc_provider    = replace(local.oidc_issuer, "https://", "")
  oidc_role_arn    = var.oidc_provider_arn != null ? var.oidc_provider_arn : aws_iam_openid_connect_provider.this[0].arn
  service_account  = "system:serviceaccount:${var.namespace}:${var.service_account_name}"
  dynamodb_actions = ["dynamodb:GetItem", "dynamodb:PutItem", "dynamodb:UpdateItem"]
  tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

resource "aws_iam_openid_connect_provider" "this" {
  count = var.oidc_provider_arn == null ? 1 : 0

  url             = local.oidc_issuer
  client_id_list  = ["sts.amazonaws.com"]
  thumbprint_list = [data.tls_certificate.oidc.certificates[0].sha1_fingerprint]
}

resource "aws_dynamodb_table" "items" {
  name         = var.table_name
  billing_mode = "PAY_PER_REQUEST"
  hash_key     = "id"

  attribute {
    name = "id"
    type = "S"
  }
}

resource "aws_iam_policy" "dynamodb_access" {
  name = "${var.application_name}-dynamodb-access"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = local.dynamodb_actions
        Resource = aws_dynamodb_table.items.arn
      }
    ]
  })
}

resource "aws_iam_role" "application" {
  name = "${var.application_name}-irsa"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = local.oidc_role_arn
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${local.oidc_provider}:aud" = "sts.amazonaws.com"
            "${local.oidc_provider}:sub" = local.service_account
          }
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "application" {
  role       = aws_iam_role.application.name
  policy_arn = aws_iam_policy.dynamodb_access.arn
}

resource "kubernetes_service_account" "application" {
  metadata {
    name      = var.service_account_name
    namespace = var.namespace
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.application.arn
    }
  }
}

resource "kubernetes_job" "dynamodb_validation" {
  metadata {
    name      = var.application_name
    namespace = var.namespace
  }

  spec {
    backoff_limit = 1

    template {
      metadata {
        labels = {
          app = var.application_name
        }
      }

      spec {
        restart_policy       = "Never"
        service_account_name = kubernetes_service_account.application.metadata[0].name

        container {
          name  = var.application_name
          image = "amazon/aws-cli:2.15.40"

          command = ["/bin/sh", "-c"]
          args = [
            <<-EOT
            set -e
            aws dynamodb put-item --region ${var.region} --table-name ${aws_dynamodb_table.items.name} --item '{"id":{"S":"item-1"},"value":{"S":"created"}}'
            aws dynamodb get-item --region ${var.region} --table-name ${aws_dynamodb_table.items.name} --key '{"id":{"S":"item-1"}}'
            aws dynamodb update-item --region ${var.region} --table-name ${aws_dynamodb_table.items.name} --key '{"id":{"S":"item-1"}}' --update-expression 'SET #value = :value' --expression-attribute-names '{"#value":"value"}' --expression-attribute-values '{":value":{"S":"updated"}}'
            EOT
          ]
        }
      }
    }
  }

  depends_on = [aws_iam_role_policy_attachment.application]
}
