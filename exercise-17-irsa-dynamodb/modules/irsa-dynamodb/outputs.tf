output "table_name" {
  value = aws_dynamodb_table.items.name
}

output "iam_policy_arn" {
  value = aws_iam_policy.dynamodb_access.arn
}

output "iam_role_arn" {
  value = aws_iam_role.application.arn
}

output "oidc_provider_arn" {
  value = local.oidc_role_arn
}

output "service_account_name" {
  value = kubernetes_service_account.application.metadata[0].name
}

output "validation_job_name" {
  value = kubernetes_job.dynamodb_validation.metadata[0].name
}
