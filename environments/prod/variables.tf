variable "aws_region" {
  description = "AWS region for the production environment"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project (used as prefix for resources)"
  type        = string
}

variable "cross_account_role_arn" {
  description = "ARN of cross-account role to assume (used by CodeBuild)"
  type        = string
  default     = null
}

variable "external_id" {
  description = "External ID for cross-account role assumption"
  type        = string
  default     = null
  sensitive   = true
}

# VPC Configuration
variable "vpc_cidr" {
  description = "CIDR block for VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "public_subnet_cidrs" {
  description = "CIDR blocks for public subnets"
  type        = list(string)
  default     = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
}

variable "private_subnet_cidrs" {
  description = "CIDR blocks for private subnets"
  type        = list(string)
  default     = ["10.0.10.0/24", "10.0.20.0/24", "10.0.30.0/24"]
}

variable "enable_nat_gateway" {
  description = "Enable NAT Gateways for private subnets"
  type        = bool
  default     = true # Enabled for production
}

variable "enable_vpc_flow_logs" {
  description = "Enable VPC Flow Logs"
  type        = bool
  default     = true
}

# Multi-region Configuration
variable "enable_multi_region" {
  description = "Enable multi-region deployment"
  type        = bool
  default     = false # Disabled by default for dev
}

variable "west_vpc_cidr" {
  description = "CIDR block for VPC in us-west-2"
  type        = string
  default     = "10.11.0.0/16"
}

variable "west_public_subnet_cidrs" {
  description = "CIDR blocks for public subnets in us-west-2"
  type        = list(string)
  default     = ["10.11.1.0/24", "10.11.2.0/24"]
}

variable "west_private_subnet_cidrs" {
  description = "CIDR blocks for private subnets in us-west-2"
  type        = list(string)
  default     = ["10.11.10.0/24", "10.11.20.0/24"]
}

# SSL Certificate ARNs
variable "ssl_certificate_arn" {
  description = "ARN of SSL certificate for ALB (us-east-1)"
  type        = string
  default     = null
}

variable "ssl_certificate_arn_west" {
  description = "ARN of SSL certificate for ALB (us-west-2)"
  type        = string
  default     = null
}

# KMS Configuration
variable "kms_deletion_window_in_days" {
  description = "KMS key deletion window in days"
  type        = number
  default     = 7
}

variable "enable_kms_key_rotation" {
  description = "Enable automatic KMS key rotation"
  type        = bool
  default     = true
}

# CloudTrail Configuration
variable "enable_cloudtrail" {
  description = "Enable CloudTrail for auditing"
  type        = bool
  default     = false # Disabled by default for dev to reduce costs
}

# Notifications
variable "notification_email" {
  description = "Email address for notifications"
  type        = string
  default     = null
}

# Compute Configuration
variable "instance_types" {
  description = "EC2 instance types for different tiers"
  type = map(string)
  default = {
    web = "t3.micro"
    app = "t3.micro"
    db  = "t3.micro"
  }
}

variable "min_size" {
  description = "Minimum number of instances in ASG"
  type        = number
  default     = 1
}

variable "max_size" {
  description = "Maximum number of instances in ASG"
  type        = number
  default     = 2
}

variable "desired_capacity" {
  description = "Desired number of instances in ASG"
  type        = number
  default     = 1
}

# Database Configuration
variable "db_instance_class" {
  description = "RDS instance class"
  type        = string
  default     = "db.t3.micro"
}

variable "db_allocated_storage" {
  description = "RDS allocated storage in GB"
  type        = number
  default     = 20
}

variable "db_backup_retention_period" {
  description = "RDS backup retention period in days"
  type        = number
  default     = 1 # Minimal retention for dev
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default = {
    Project     = "terraform-multiaccount-infra"
    ManagedBy   = "Terraform"
    Environment = "dev"
    CostCenter  = "development"
  }
}