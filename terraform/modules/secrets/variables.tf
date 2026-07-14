variable "project_name" {
  type    = string
  default = "maxweather"
}

variable "environment" {
  type = string
}

variable "recovery_window_in_days" {
  description = "AWS-enforced tombstone window before a deleted secret's name can be reused. 0 = delete immediately (no recovery). Defaults to 0 since this account has gone through repeated destroy/recreate cycles and a recovery window just causes 'already scheduled for deletion' errors on the next apply. Bump this to 7-30 for a real production account."
  type        = number
  default     = 0
}

variable "tags" {
  description = "Additional tags merged onto every resource this module creates."
  type        = map(string)
  default     = {}
}
