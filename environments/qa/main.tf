# Development Environment Configuration
# This configuration deploys infrastructure in the DEV account

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    # Backend configuration will be provided via backend.conf file
    # bucket         = "your-terraform-state-bucket"
    # key            = "environments/dev/terraform.tfstate"
    # region         = "us-east-1"
    # encrypt        = true
    # dynamodb_table = "your-terraform-lock-table"
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }

  # Cross-account role assumption (when deployed via CodeBuild)
  dynamic "assume_role" {
    for_each = var.cross_account_role_arn != null ? [1] : []
    content {
      role_arn     = var.cross_account_role_arn
      session_name = "terraform-dev-deployment"
      external_id  = var.external_id
    }
  }
}

# Multi-region provider for us-west-2
provider "aws" {
  alias  = "us_west_2"
  region = "us-west-2"

  default_tags {
    tags = local.common_tags
  }

  dynamic "assume_role" {
    for_each = var.cross_account_role_arn != null ? [1] : []
    content {
      role_arn     = var.cross_account_role_arn
      session_name = "terraform-dev-deployment-west"
      external_id  = var.external_id
    }
  }
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# Local values
locals {
  environment = "dev"

  common_tags = merge(var.common_tags, {
    Environment = local.environment
    Workspace   = terraform.workspace
    Region      = data.aws_region.current.name
  })

  # ALB Target Groups Configuration
  target_groups = {
    web = {
      name        = "${var.project_name}-${local.environment}-web-tg"
      port        = 80
      protocol    = "HTTP"
      target_type = "instance"
      health_check = {
        enabled             = true
        healthy_threshold   = 2
        interval            = 30
        matcher             = "200"
        path                = "/health"
        port                = "traffic-port"
        protocol            = "HTTP"
        timeout             = 5
        unhealthy_threshold = 2
      }
      stickiness = null
    }
    api = {
      name        = "${var.project_name}-${local.environment}-api-tg"
      port        = 8080
      protocol    = "HTTP"
      target_type = "instance"
      health_check = {
        enabled             = true
        healthy_threshold   = 2
        interval            = 30
        matcher             = "200"
        path                = "/api/health"
        port                = "8080"
        protocol            = "HTTP"
        timeout             = 5
        unhealthy_threshold = 3
      }
      stickiness = null
    }
  }
}

# VPC Module - Primary Region (us-east-1)
module "vpc_primary" {
  source = "../../modules/vpc"

  name_prefix             = "${var.project_name}-${local.environment}"
  vpc_cidr               = var.vpc_cidr
  public_subnet_cidrs    = var.public_subnet_cidrs
  private_subnet_cidrs   = var.private_subnet_cidrs
  enable_nat_gateway     = var.enable_nat_gateway
  enable_vpc_flow_logs   = var.enable_vpc_flow_logs
  common_tags           = local.common_tags
}

# Application Load Balancer - Primary Region
module "alb_primary" {
  source = "../../modules/alb"

  name_prefix                = "${var.project_name}-${local.environment}"
  alb_name                  = "${var.project_name}-${local.environment}-alb"
  vpc_id                    = module.vpc_primary.vpc_id
  subnet_ids                = module.vpc_primary.public_subnet_ids
  target_groups             = local.target_groups
  default_target_group_key  = "web"
  certificate_arn           = var.ssl_certificate_arn
  common_tags              = local.common_tags
}

# KMS Keys for Environment
module "kms" {
  source = "../../modules/kms"

  name_prefix                = "${var.project_name}-${local.environment}"
  cross_account_role_arns    = var.cross_account_role_arn != null ? [var.cross_account_role_arn] : []
  deletion_window_in_days    = var.kms_deletion_window_in_days
  enable_key_rotation        = var.enable_kms_key_rotation
  common_tags               = local.common_tags
}

# CloudWatch for Environment Monitoring
module "cloudwatch" {
  source = "../../modules/cloudwatch"

  name_prefix        = "${var.project_name}-${local.environment}"
  create_alb_alarms  = true
  notification_email = var.notification_email
  common_tags       = local.common_tags
}

# CloudTrail for Environment (optional)
module "cloudtrail" {
  count  = var.enable_cloudtrail ? 1 : 0
  source = "../../modules/cloudtrail"

  name_prefix            = "${var.project_name}-${local.environment}"
  cloudtrail_bucket_name = "${var.project_name}-${local.environment}-cloudtrail-${data.aws_caller_identity.current.account_id}-${data.aws_region.current.name}"
  kms_key_id            = module.kms.codepipeline_kms_key_id
  common_tags           = local.common_tags
}

# Multi-region deployment - US West 2
module "vpc_west" {
  count = var.enable_multi_region ? 1 : 0

  source = "../../modules/vpc"
  providers = {
    aws = aws.us_west_2
  }

  name_prefix             = "${var.project_name}-${local.environment}-west"
  vpc_cidr               = var.west_vpc_cidr
  public_subnet_cidrs    = var.west_public_subnet_cidrs
  private_subnet_cidrs   = var.west_private_subnet_cidrs
  enable_nat_gateway     = var.enable_nat_gateway
  enable_vpc_flow_logs   = var.enable_vpc_flow_logs
  common_tags           = merge(local.common_tags, { Region = "us-west-2" })
}

# ALB in US West 2
module "alb_west" {
  count = var.enable_multi_region ? 1 : 0

  source = "../../modules/alb"
  providers = {
    aws = aws.us_west_2
  }

  name_prefix                = "${var.project_name}-${local.environment}-west"
  alb_name                  = "${var.project_name}-${local.environment}-west-alb"
  vpc_id                    = module.vpc_west[0].vpc_id
  subnet_ids                = module.vpc_west[0].public_subnet_ids
  target_groups             = {
    web = {
      name        = "${var.project_name}-${local.environment}-west-web-tg"
      port        = 80
      protocol    = "HTTP"
      target_type = "instance"
      health_check = local.target_groups.web.health_check
      stickiness  = null
    }
  }
  default_target_group_key  = "web"
  certificate_arn           = var.ssl_certificate_arn_west
  common_tags              = merge(local.common_tags, { Region = "us-west-2" })
}