variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "pipeline_name" {
  description = "Name of the CodePipeline"
  type        = string
}

variable "codepipeline_service_role_arn" {
  description = "ARN of the CodePipeline service role"
  type        = string
}

variable "kms_key_id" {
  description = "KMS Key ID for encryption"
  type        = string
}

variable "codecommit_repository_name" {
  description = "Name of the CodeCommit repository"
  type        = string
}

variable "source_branch" {
  description = "Source branch for the pipeline"
  type        = string
  default     = "main"
}

variable "codebuild_projects" {
  description = "Map of CodeBuild project names for different stages"
  type = object({
    tflint       = string
    checkov      = string
    plan_dev     = string
    apply_dev    = string
    plan_qa      = string
    apply_qa     = string
    plan_staging = string
    apply_staging = string
    plan_prod    = string
    apply_prod   = string
  })
}

variable "approval_sns_topic_arn" {
  description = "SNS topic ARN for manual approval notifications"
  type        = string
  default     = null
}

variable "external_link_qa" {
  description = "External link for QA approval"
  type        = string
  default     = null
}

variable "external_link_staging" {
  description = "External link for Staging approval"
  type        = string
  default     = null
}

variable "external_link_production" {
  description = "External link for Production approval"
  type        = string
  default     = null
}

variable "force_destroy_artifacts_bucket" {
  description = "Force destroy artifacts bucket"
  type        = bool
  default     = false
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}