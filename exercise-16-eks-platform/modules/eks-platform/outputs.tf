output "cluster_name" {
  value = module.eks.cluster_name
}

output "cluster_endpoint" {
  value = module.eks.cluster_endpoint
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "private_subnets" {
  value = module.vpc.private_subnets
}

output "dev_namespace" {
  value = kubernetes_namespace.dev.metadata[0].name
}

output "prod_namespace" {
  value = kubernetes_namespace.prod.metadata[0].name
}

output "cluster_autoscaler_role_arn" {
  value = module.cluster_autoscaler_irsa.iam_role_arn
}

output "oidc_provider_arn" {
  value = module.eks.oidc_provider_arn
}
