variable "project_name" {
  type    = string
  default = "maxweather"
}

variable "environment" {
  type = string
}

variable "cluster_name" {
  type        = string
}

variable "cloudwatch_agent_role_arn" {
  type        = string
}

variable "app_log_retention_days" {
  type        = number
  default     = 14
}

variable "install_observability_addon" {
  type        = bool
  default     = true
}

variable "observability_addon_version" {
  type        = string
  default     = null
}

variable "tags" {
  type        = map(string)
  default     = {}
}
