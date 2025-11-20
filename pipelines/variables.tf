variable "aws_region" {
  description = "AWS region for the pipeline infrastructure"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project (used as prefix for resources)"
  type        = string
  validation {
    condition     = length(var.project_name) <= 20 && can(regex("^[a-z][a-z0-9-]*[a-z0-9]$", var.project_name))
    error_message = "Project name must be lowercase, alphanumeric with hyphens, start with letter, and be <= 20 chars."
  }
}

variable "target_account_ids" {
  description = "Map of environment names to AWS Account IDs"
  type = map(string)
  validation {
    condition = alltrue([
      for env in keys(var.target_account_ids) : contains(["dev", "qa", "staging", "prod"], env)
    ])
    error_message = "Environment names must be one of: dev, qa, staging, prod."
  }
}

variable "external_id" {
  description = "External ID for cross-account role assumption"
  type        = string
  sensitive   = true
  validation {
    condition     = length(var.external_id) >= 8
    error_message = "External ID must be at least 8 characters long."
  }
}

variable "allowed_regions" {
  description = "List of AWS regions where resources can be deployed"
  type        = list(string)
  default     = ["us-east-1", "us-west-2", "eu-central-1"]
}

variable "terraform_version" {
  description = "Terraform version to use in CodeBuild"
  type        = string
  default     = "1.6.6"
}

variable "source_branch" {
  description = "Git branch that triggers the pipeline"
  type        = string
  default     = "main"
}

variable "notification_email" {
  description = "Email address for pipeline notifications"
  type        = string
  default     = null
  validation {
    condition = var.notification_email == null || can(regex("^[\\w\\.-]+@[\\w\\.-]+\\.[a-zA-Z]{2,}$", var.notification_email))
    error_message = "Must be a valid email address or null."
  }
}

variable "kms_deletion_window_in_days" {
  description = "KMS key deletion window in days"
  type        = number
  default     = 7
  validation {
    condition     = var.kms_deletion_window_in_days >= 7 && var.kms_deletion_window_in_days <= 30
    error_message = "KMS deletion window must be between 7 and 30 days."
  }
}

variable "enable_kms_key_rotation" {
  description = "Enable automatic KMS key rotation"
  type        = bool
  default     = true
}

variable "enable_cloudtrail" {
  description = "Enable CloudTrail for auditing"
  type        = bool
  default     = true
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Project     = "terraform-multiaccount-infra"
    ManagedBy   = "Terraform"
    Environment = "pipeline"
  }
}

# Environment-specific overrides
variable "environment_configs" {
  description = "Environment-specific configurations"
  type = map(object({
    vpc_cidr              = string
    public_subnet_cidrs   = list(string)
    private_subnet_cidrs  = list(string)
    enable_nat_gateway    = bool
    instance_types        = map(string)
    min_size             = number
    max_size             = number
    desired_capacity     = number
  }))
  default = {
    dev = {
      vpc_cidr              = "10.1.0.0/16"
      public_subnet_cidrs   = ["10.1.1.0/24", "10.1.2.0/24"]
      private_subnet_cidrs  = ["10.1.10.0/24", "10.1.20.0/24"]
      enable_nat_gateway    = false
      instance_types        = { web = "t3.micro", app = "t3.micro" }
      min_size             = 1
      max_size             = 2
      desired_capacity     = 1
    }
    qa = {
      vpc_cidr              = "10.2.0.0/16"
      public_subnet_cidrs   = ["10.2.1.0/24", "10.2.2.0/24"]
      private_subnet_cidrs  = ["10.2.10.0/24", "10.2.20.0/24"]
      enable_nat_gateway    = true
      instance_types        = { web = "t3.small", app = "t3.small" }
      min_size             = 1
      max_size             = 3
      desired_capacity     = 2
    }
    staging = {
      vpc_cidr              = "10.3.0.0/16"
      public_subnet_cidrs   = ["10.3.1.0/24", "10.3.2.0/24", "10.3.3.0/24"]
      private_subnet_cidrs  = ["10.3.10.0/24", "10.3.20.0/24", "10.3.30.0/24"]
      enable_nat_gateway    = true
      instance_types        = { web = "t3.medium", app = "t3.medium" }
      min_size             = 2
      max_size             = 4
      desired_capacity     = 2
    }
    prod = {
      vpc_cidr              = "10.0.0.0/16"
      public_subnet_cidrs   = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
      private_subnet_cidrs  = ["10.0.10.0/24", "10.0.20.0/24", "10.0.30.0/24"]
      enable_nat_gateway    = true
      instance_types        = { web = "t3.large", app = "t3.large" }
      min_size             = 2
      max_size             = 10
      desired_capacity     = 3
    }
  }
}