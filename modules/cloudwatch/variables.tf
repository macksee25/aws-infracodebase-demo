variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "create_dashboard" {
  description = "Whether to create CloudWatch dashboard"
  type        = bool
  default     = true
}

variable "log_retention_days" {
  description = "CloudWatch log retention days"
  type        = number
  default     = 14
}

variable "codebuild_projects" {
  description = "Map of CodeBuild project names"
  type        = map(string)
  default     = {}
}

variable "create_alb_alarms" {
  description = "Whether to create ALB-related alarms"
  type        = bool
  default     = true
}

variable "create_sns_topic" {
  description = "Whether to create SNS topic for notifications"
  type        = bool
  default     = true
}

variable "notification_email" {
  description = "Email address for notifications"
  type        = string
  default     = null
}

variable "sns_topic_arn" {
  description = "ARN of existing SNS topic for notifications"
  type        = string
  default     = null
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}