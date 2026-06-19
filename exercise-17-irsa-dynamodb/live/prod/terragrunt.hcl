include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/irsa-dynamodb"
}

dependency "eks" {
  config_path = "../../../exercise-16-eks-platform/live/prod"

  mock_outputs_allowed_terraform_commands = ["init", "validate", "plan"]
  mock_outputs = {
    oidc_provider_arn = "arn:aws:iam::123456789012:oidc-provider/oidc.eks.ap-south-1.amazonaws.com/id/example"
  }
}

inputs = {
  environment = "prod"
  cluster_name = "exercise-16-prod-eks"
  namespace = "prod"
  table_name = "exercise-17-prod-items"
  service_account_name = "dynamodb-app"
  application_name = "dynamodb-irsa-check"
  oidc_provider_arn = dependency.eks.outputs.oidc_provider_arn
}
