variable "project_name" {
  description = "Short project prefix for resource names/tags."
  type        = string
  default     = "maxweather"
}

variable "environment" {
  description = "Deployment environment identifier (e.g. staging, production)."
  type        = string
}

variable "repository_name" {
  description = "ECR repository name. Defaults to \"<project_name>-<environment>\" if left null."
  type        = string
  default     = null
}

variable "image_tag_mutability" {
  description = "MUTABLE or IMMUTABLE. IMMUTABLE prevents a pushed tag (e.g. a Git SHA) from silently being overwritten -- recommended once the CI pipeline tags images by commit."
  type        = string
  default     = "IMMUTABLE"

  validation {
    condition     = contains(["MUTABLE", "IMMUTABLE"], var.image_tag_mutability)
    error_message = "image_tag_mutability must be MUTABLE or IMMUTABLE."
  }
}

variable "scan_on_push" {
  description = "Run AWS's basic image vulnerability scan every time an image is pushed."
  type        = bool
  default     = true
}

variable "tags" {
  description = "Additional tags merged onto every resource this module creates."
  type        = map(string)
  default     = {}
}
