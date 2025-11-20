# Main Pipeline Infrastructure (Central Tooling Account)
# This deploys the CI/CD pipeline components

terraform {
  required_version = ">= 1.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.1"
    }
  }

  backend "s3" {
    # Backend configuration will be provided via backend.conf file
    # bucket         = "your-terraform-state-bucket"
    # key            = "pipeline/terraform.tfstate"
    # region         = "us-east-1"
    # encrypt        = true
    # dynamodb_table = "your-terraform-lock-table"
  }
}

# Configure the AWS Provider
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = var.common_tags
  }
}

# Data sources
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

# Local values
locals {
  account_id = data.aws_caller_identity.current.account_id
  region     = data.aws_region.current.name

  # CodeBuild project configurations
  codebuild_projects = {
    tflint = {
      name        = "${var.project_name}-tflint"
      description = "Terraform linting and validation"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_SMALL"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION = local.region
          TF_VERSION         = var.terraform_version
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/tflint.yml"
      }
    }

    checkov = {
      name        = "${var.project_name}-checkov"
      description = "Security and compliance scanning with Checkov"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_SMALL"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION = local.region
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/checkov.yml"
      }
    }

    plan_dev = {
      name        = "${var.project_name}-plan-dev"
      description = "Terraform plan for Development environment"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_SMALL"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION    = local.region
          TF_VERSION           = var.terraform_version
          ENVIRONMENT          = "dev"
          TARGET_ACCOUNT_ID    = var.target_account_ids["dev"]
          CROSS_ACCOUNT_ROLE   = "arn:aws:iam::${var.target_account_ids["dev"]}:role/${var.project_name}-cross-account-deployment-dev"
          EXTERNAL_ID          = var.external_id
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/terraform-plan.yml"
      }
    }

    apply_dev = {
      name        = "${var.project_name}-apply-dev"
      description = "Terraform apply for Development environment"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_SMALL"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION    = local.region
          TF_VERSION           = var.terraform_version
          ENVIRONMENT          = "dev"
          TARGET_ACCOUNT_ID    = var.target_account_ids["dev"]
          CROSS_ACCOUNT_ROLE   = "arn:aws:iam::${var.target_account_ids["dev"]}:role/${var.project_name}-cross-account-deployment-dev"
          EXTERNAL_ID          = var.external_id
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/terraform-apply.yml"
      }
    }

    plan_qa = {
      name        = "${var.project_name}-plan-qa"
      description = "Terraform plan for QA environment"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_SMALL"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION    = local.region
          TF_VERSION           = var.terraform_version
          ENVIRONMENT          = "qa"
          TARGET_ACCOUNT_ID    = var.target_account_ids["qa"]
          CROSS_ACCOUNT_ROLE   = "arn:aws:iam::${var.target_account_ids["qa"]}:role/${var.project_name}-cross-account-deployment-qa"
          EXTERNAL_ID          = var.external_id
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/terraform-plan.yml"
      }
    }

    apply_qa = {
      name        = "${var.project_name}-apply-qa"
      description = "Terraform apply for QA environment"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_SMALL"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION    = local.region
          TF_VERSION           = var.terraform_version
          ENVIRONMENT          = "qa"
          TARGET_ACCOUNT_ID    = var.target_account_ids["qa"]
          CROSS_ACCOUNT_ROLE   = "arn:aws:iam::${var.target_account_ids["qa"]}:role/${var.project_name}-cross-account-deployment-qa"
          EXTERNAL_ID          = var.external_id
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/terraform-apply.yml"
      }
    }

    plan_staging = {
      name        = "${var.project_name}-plan-staging"
      description = "Terraform plan for Staging environment"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_SMALL"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION    = local.region
          TF_VERSION           = var.terraform_version
          ENVIRONMENT          = "staging"
          TARGET_ACCOUNT_ID    = var.target_account_ids["staging"]
          CROSS_ACCOUNT_ROLE   = "arn:aws:iam::${var.target_account_ids["staging"]}:role/${var.project_name}-cross-account-deployment-staging"
          EXTERNAL_ID          = var.external_id
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/terraform-plan.yml"
      }
    }

    apply_staging = {
      name        = "${var.project_name}-apply-staging"
      description = "Terraform apply for Staging environment"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_SMALL"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION    = local.region
          TF_VERSION           = var.terraform_version
          ENVIRONMENT          = "staging"
          TARGET_ACCOUNT_ID    = var.target_account_ids["staging"]
          CROSS_ACCOUNT_ROLE   = "arn:aws:iam::${var.target_account_ids["staging"]}:role/${var.project_name}-cross-account-deployment-staging"
          EXTERNAL_ID          = var.external_id
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/terraform-apply.yml"
      }
    }

    plan_prod = {
      name        = "${var.project_name}-plan-prod"
      description = "Terraform plan for Production environment"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_MEDIUM"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION    = local.region
          TF_VERSION           = var.terraform_version
          ENVIRONMENT          = "prod"
          TARGET_ACCOUNT_ID    = var.target_account_ids["prod"]
          CROSS_ACCOUNT_ROLE   = "arn:aws:iam::${var.target_account_ids["prod"]}:role/${var.project_name}-cross-account-deployment-prod"
          EXTERNAL_ID          = var.external_id
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/terraform-plan.yml"
      }
    }

    apply_prod = {
      name        = "${var.project_name}-apply-prod"
      description = "Terraform apply for Production environment"
      artifacts = {
        type = "CODEPIPELINE"
      }
      environment = {
        compute_type                = "BUILD_GENERAL1_MEDIUM"
        image                      = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
        type                       = "LINUX_CONTAINER"
        image_pull_credentials_type = "CODEBUILD"
        privileged_mode            = false
        variables = {
          AWS_DEFAULT_REGION    = local.region
          TF_VERSION           = var.terraform_version
          ENVIRONMENT          = "prod"
          TARGET_ACCOUNT_ID    = var.target_account_ids["prod"]
          CROSS_ACCOUNT_ROLE   = "arn:aws:iam::${var.target_account_ids["prod"]}:role/${var.project_name}-cross-account-deployment-prod"
          EXTERNAL_ID          = var.external_id
        }
      }
      source = {
        type      = "CODEPIPELINE"
        buildspec = "pipelines/buildspecs/terraform-apply.yml"
      }
    }
  }
}

# KMS Key for Pipeline Encryption
module "kms" {
  source = "../modules/kms"

  name_prefix                = var.project_name
  cross_account_role_arns    = values(module.iam.cross_account_deployment_role_arns)
  deletion_window_in_days    = var.kms_deletion_window_in_days
  enable_key_rotation        = var.enable_kms_key_rotation
  common_tags                = var.common_tags
}

# IAM Roles and Policies
module "iam" {
  source = "../modules/iam"

  name_prefix                  = var.project_name
  tooling_account_id          = local.account_id
  target_account_ids          = values(var.target_account_ids)
  target_environments         = keys(var.target_account_ids)
  external_id                 = var.external_id
  allowed_regions             = var.allowed_regions
  artifacts_bucket_arn        = module.codepipeline.artifacts_bucket_arn
  codecommit_repository_arn   = module.codecommit.repository_arn
  kms_key_arn                = module.kms.codepipeline_kms_key_arn
  common_tags                = var.common_tags
}

# CodeCommit Repository
module "codecommit" {
  source = "../modules/codecommit"

  repository_name        = "${var.project_name}-infra-repo"
  repository_description = "Infrastructure as Code repository for multi-account deployment"
  common_tags           = var.common_tags
}

# CodeBuild Projects
module "codebuild" {
  source = "../modules/codebuild"

  name_prefix                = var.project_name
  codebuild_service_role_arn = module.iam.codebuild_service_role_arn
  build_projects             = local.codebuild_projects
  kms_key_id                = module.kms.codepipeline_kms_key_id
  common_tags               = var.common_tags
}

# CloudWatch for Monitoring
module "cloudwatch" {
  source = "../modules/cloudwatch"

  name_prefix         = var.project_name
  codebuild_projects  = { for k, v in local.codebuild_projects : k => v.name }
  notification_email  = var.notification_email
  common_tags        = var.common_tags
}

# CodePipeline
module "codepipeline" {
  source = "../modules/codepipeline"

  name_prefix                    = var.project_name
  pipeline_name                  = "${var.project_name}-infrastructure-pipeline"
  codepipeline_service_role_arn  = module.iam.codepipeline_service_role_arn
  kms_key_id                    = module.kms.codepipeline_kms_key_id
  codecommit_repository_name    = module.codecommit.repository_name
  source_branch                 = var.source_branch
  approval_sns_topic_arn        = module.cloudwatch.sns_topic_arn

  codebuild_projects = {
    tflint       = module.codebuild.project_names["tflint"]
    checkov      = module.codebuild.project_names["checkov"]
    plan_dev     = module.codebuild.project_names["plan_dev"]
    apply_dev    = module.codebuild.project_names["apply_dev"]
    plan_qa      = module.codebuild.project_names["plan_qa"]
    apply_qa     = module.codebuild.project_names["apply_qa"]
    plan_staging = module.codebuild.project_names["plan_staging"]
    apply_staging = module.codebuild.project_names["apply_staging"]
    plan_prod    = module.codebuild.project_names["plan_prod"]
    apply_prod   = module.codebuild.project_names["apply_prod"]
  }

  common_tags = var.common_tags
}

# EventBridge for Pipeline Triggers
module "eventbridge" {
  source = "../modules/eventbridge"

  name_prefix               = var.project_name
  codecommit_repository_arn = module.codecommit.repository_arn
  codepipeline_arn         = module.codepipeline.pipeline_arn
  codepipeline_name        = module.codepipeline.pipeline_name
  eventbridge_role_arn     = module.iam.eventbridge_role_arn
  trigger_branch           = var.source_branch
  codebuild_project_names  = [for k, v in local.codebuild_projects : v.name]
  sns_topic_arn           = module.cloudwatch.sns_topic_arn
  common_tags             = var.common_tags
}

# CloudTrail for Auditing (optional)
module "cloudtrail" {
  count = var.enable_cloudtrail ? 1 : 0
  source = "../modules/cloudtrail"

  name_prefix            = var.project_name
  cloudtrail_bucket_name = "${var.project_name}-cloudtrail-${local.account_id}-${local.region}"
  kms_key_id            = module.kms.codepipeline_kms_key_id
  common_tags           = var.common_tags
}