variable "project" {
  type = string
}

variable "environment" {
  type = string
}

variable "region" {
  type = string
}

variable "cluster_name" {
  type = string
}

variable "namespace" {
  type    = string
  default = "prod"
}

variable "table_name" {
  type = string
}

variable "service_account_name" {
  type    = string
  default = "dynamodb-app"
}

variable "application_name" {
  type    = string
  default = "dynamodb-irsa-check"
}

variable "oidc_provider_arn" {
  type    = string
  default = null
}
