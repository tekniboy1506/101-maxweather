variable "project_name" {
  type        = string
  default     = "maxweather"
}

variable "environment" {
  type        = string
}

variable "cluster_name" {
  description = "EKS Cluster name"
  type        = string
}

variable "cluster_version" {
  type        = string
  default     = "1.31"
}

variable "private_subnet_ids" {
  description = "Private subnet IDs for worker nodes"
  type        = list(string)
}

variable "public_subnet_ids" {
  type        = list(string)
}

variable "endpoint_private_access" {
  description = "Whether the EKS API server endpoint is reachable from inside the VPC."
  type        = bool
  default     = true
}

variable "endpoint_public_access" {
  description = "Whether the EKS API server endpoint is reachable from the public internet."
  type        = bool
  default     = true
}

variable "public_access_cidrs" {
  description = "Allowed cidrs/ips to connect to EKS API Server"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "enabled_cluster_log_types" {
  description = "EKS control-plane log types shipped to CloudWatch Logs."
  type        = list(string)
  default     = ["api", "audit", "authenticator", "controllerManager", "scheduler"]
}

variable "cluster_log_retention_days" {
  type        = number
  default     = 90
}

variable "node_instance_types" {
  type        = list(string)
  default     = ["t3.small"] # free-tier eligible under AWS's current ($200 credit) plan; t3.medium is not
}

variable "node_capacity_type" {
  description = "ON_DEMAND or SPOT."
  type        = string
  default     = "ON_DEMAND"
}

variable "node_disk_size" {
  description = "Root EBS volume size (GiB) for worker nodes."
  type        = number
  default     = 20
}

variable "node_min_size" {
  type        = number
  default     = 2
}

variable "node_max_size" {
  type        = number
  default     = 6
}

variable "node_desired_size" {
  type        = number
  default     = 2
}

variable "core_addons" {
  description = "EKS managed add-ons to install"
  type        = set(string)
  default     = ["vpc-cni", "coredns", "kube-proxy"]
}

variable "tags" {
  description = "Additional tags merged onto every resource this module creates."
  type        = map(string)
  default     = {}
}

check "node_group_sizing_valid" {
  assert {
    condition     = var.node_min_size <= var.node_desired_size && var.node_desired_size <= var.node_max_size
    error_message = "node_desired_size (${var.node_desired_size}) must be between node_min_size (${var.node_min_size}) and node_max_size (${var.node_max_size})."
  }
}
