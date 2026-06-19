locals {
  project = "exercise-16-eks-platform"
  region  = "ap-south-1"
}

remote_state {
  backend = "local"
  config = {
    path = "${get_parent_terragrunt_dir()}/terraform.tfstate"
  }
}

inputs = {
  project = local.project
  region  = local.region
}
