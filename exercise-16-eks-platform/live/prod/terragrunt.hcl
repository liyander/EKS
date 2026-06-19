include "root" {
  path = find_in_parent_folders()
}

terraform {
  source = "../../../modules/eks-platform"
}

inputs = {
  environment = "prod"
  cluster_name = "exercise-16-prod-eks"
  cluster_version = "1.31"
  vpc_cidr = "10.60.0.0/16"
  private_subnet_count = 3
  public_subnet_count = 3
  node_groups = {
    system = {
      instance_types = ["t3.medium"]
      min_size = 2
      max_size = 5
      desired_size = 2
      capacity_type = "ON_DEMAND"
      labels = {
        workload = "system"
      }
    }
    application = {
      instance_types = ["t3.large"]
      min_size = 2
      max_size = 8
      desired_size = 3
      capacity_type = "ON_DEMAND"
      labels = {
        workload = "application"
      }
    }
  }
}
