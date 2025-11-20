variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "deletion_window_in_days" {
  description = "Duration in days after which the key is deleted after destruction of the resource"
  type        = number
  default     = 7
}

variable "enable_key_rotation" {
  description = "Specifies whether key rotation is enabled"
  type        = bool
  default     = true
}

variable "cross_account_role_arns" {
  description = "List of cross-account role ARNs that can use the key"
  type        = list(string)
  default     = []
}

variable "create_s3_key" {
  description = "Whether to create a separate KMS key for S3"
  type        = bool
  default     = true
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}