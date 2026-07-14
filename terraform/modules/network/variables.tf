variable "project_name" {
  type        = string
  default     = "maxweather"
}

variable "environment" {
  type        = string
}

variable "vpc_cidr_block" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "az_count" {
  type        = number
  default     = 3

}

variable "enable_nat_per_az" {
  description = "If true, create one NAT Gateway per AZ. If false, create a single shared NAT Gateway"
  type        = bool
  default     = false
}

variable "public_subnet_mask" {
  description = "CIDR mask (prefix length) for each public subnet, e.g. 24 for a /24. One subnet of this size is created per AZ, drawn from the public half of vpc_cidr_block."
  type        = number
  default     = 24
 
  validation {
    condition     = var.public_subnet_mask >= 16 && var.public_subnet_mask <= 28
    error_message = "public_subnet_mask must be between 16 and 28 (AWS subnet size limits)."
  }
}
 
variable "private_subnet_mask" {
  description = "CIDR mask (prefix length) for each private subnet, e.g. 20 for a /20. One subnet of this size is created per AZ, drawn from the private half of vpc_cidr_block. Kept smaller (more IPs) than public by default since EKS pods each consume a VPC IP."
  type        = number
  default     = 20
 
  validation {
    condition     = var.private_subnet_mask >= 16 && var.private_subnet_mask <= 28
    error_message = "private_subnet_mask must be between 16 and 28 (AWS subnet size limits)."
  }
}

variable "cluster_name" {
  description = "Name of the EKS cluster"
  type        = string
}

variable "tags" {
  description = "Additional tags"
  type        = map(string)
  default     = {}
}