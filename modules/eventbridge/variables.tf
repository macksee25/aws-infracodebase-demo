variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "codecommit_repository_arn" {
  description = "ARN of the CodeCommit repository"
  type        = string
}

variable "codepipeline_arn" {
  description = "ARN of the CodePipeline"
  type        = string
}

variable "codepipeline_name" {
  description = "Name of the CodePipeline"
  type        = string
  default     = ""
}

variable "eventbridge_role_arn" {
  description = "ARN of the EventBridge service role"
  type        = string
}

variable "trigger_branch" {
  description = "Git branch that triggers the pipeline"
  type        = string
  default     = "main"
}

variable "enable_codebuild_notifications" {
  description = "Enable CodeBuild state change notifications"
  type        = bool
  default     = true
}

variable "enable_codepipeline_notifications" {
  description = "Enable CodePipeline state change notifications"
  type        = bool
  default     = true
}

variable "codebuild_project_names" {
  description = "List of CodeBuild project names to monitor"
  type        = list(string)
  default     = []
}

variable "sns_topic_arn" {
  description = "ARN of SNS topic for notifications"
  type        = string
  default     = null
}

variable "custom_event_rules" {
  description = "Map of custom EventBridge rules"
  type = map(object({
    name                = string
    description         = string
    event_pattern       = string
    schedule_expression = string
    target_arn          = string
    role_arn            = string
  }))
  default = {}
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}