variable "project_name" {
  type    = string
  default = "maxweather"
}

variable "environment" {
  type = string
}

variable "zone_name" {
  description = "Existing Route53 hosted zone name"
  type        = string
}

variable "record_fqdn" {
  description = "Fully-qualified hostname to request a certificate for"
  type        = string
}

variable "tags" {
  type        = map(string)
  default     = {}
}
