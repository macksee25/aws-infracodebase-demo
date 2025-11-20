variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "codebuild_service_role_arn" {
  description = "ARN of the CodeBuild service role"
  type        = string
}

variable "build_projects" {
  description = "Map of CodeBuild project configurations"
  type = map(object({
    name        = string
    description = string
    artifacts = object({
      type     = string
      location = optional(string)
    })
    environment = object({
      compute_type                = string
      image                      = string
      type                       = string
      image_pull_credentials_type = string
      privileged_mode            = bool
      variables                  = map(string)
    })
    source = object({
      type      = string
      location  = optional(string)
      buildspec = optional(string)
    })
    vpc_config = optional(object({
      vpc_id             = string
      subnets            = list(string)
      security_group_ids = list(string)
    }))
    logs_config = optional(object({
      cloudwatch_logs = object({
        status      = string
        group_name  = string
        stream_name = string
      })
    }))
  }))
}

variable "create_cache_bucket" {
  description = "Whether to create S3 bucket for CodeBuild cache"
  type        = bool
  default     = true
}

variable "force_destroy_cache_bucket" {
  description = "Force destroy cache bucket"
  type        = bool
  default     = false
}

variable "kms_key_id" {
  description = "KMS Key ID for encryption"
  type        = string
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}