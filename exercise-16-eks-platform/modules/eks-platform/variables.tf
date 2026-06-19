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

variable "cluster_version" {
  type    = string
  default = "1.31"
}

variable "vpc_cidr" {
  type    = string
  default = "10.60.0.0/16"
}

variable "private_subnet_count" {
  type    = number
  default = 3
}

variable "public_subnet_count" {
  type    = number
  default = 3
}

variable "cluster_endpoint_public_access" {
  type    = bool
  default = true
}

variable "node_groups" {
  type = map(object({
    instance_types = list(string)
    min_size       = number
    max_size       = number
    desired_size   = number
    capacity_type  = string
    labels         = map(string)
  }))
}
