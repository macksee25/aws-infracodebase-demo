variable "name_prefix" {
  description = "Prefix for resource names"
  type        = string
}

variable "tooling_account_id" {
  description = "AWS Account ID for the central tooling account"
  type        = string
}

variable "target_account_ids" {
  description = "List of target AWS Account IDs for deployment"
  type        = list(string)
}

variable "target_environments" {
  description = "List of target environment names corresponding to account IDs"
  type        = list(string)
}

variable "external_id" {
  description = "External ID for cross-account role assumption"
  type        = string
}

variable "allowed_regions" {
  description = "List of AWS regions where resources can be deployed"
  type        = list(string)
  default     = ["us-east-1", "us-west-2", "eu-central-1"]
}

variable "iam_path" {
  description = "Path for IAM roles"
  type        = string
  default     = "/"
}

variable "max_session_duration" {
  description = "Maximum session duration in seconds for cross-account roles"
  type        = number
  default     = 3600
}

variable "create_codebuild_role" {
  description = "Whether to create CodeBuild service role"
  type        = bool
  default     = true
}

variable "create_codepipeline_role" {
  description = "Whether to create CodePipeline service role"
  type        = bool
  default     = true
}

variable "create_eventbridge_role" {
  description = "Whether to create EventBridge service role"
  type        = bool
  default     = true
}

variable "artifacts_bucket_arn" {
  description = "ARN of the S3 bucket for CodePipeline artifacts"
  type        = string
  default     = ""
}

variable "codecommit_repository_arn" {
  description = "ARN of the CodeCommit repository"
  type        = string
  default     = ""
}

variable "kms_key_arn" {
  description = "ARN of the KMS key for encryption"
  type        = string
  default     = ""
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}