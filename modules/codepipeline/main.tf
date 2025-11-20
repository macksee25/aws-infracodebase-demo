# CodePipeline Module

# S3 Bucket for CodePipeline Artifacts
resource "aws_s3_bucket" "codepipeline_artifacts" {
  bucket        = "${var.name_prefix}-codepipeline-artifacts-${random_id.bucket_suffix.hex}"
  force_destroy = var.force_destroy_artifacts_bucket

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codepipeline-artifacts"
  })
}

# S3 Bucket versioning
resource "aws_s3_bucket_versioning" "codepipeline_artifacts" {
  bucket = aws_s3_bucket.codepipeline_artifacts.id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 Bucket encryption
resource "aws_s3_bucket_server_side_encryption_configuration" "codepipeline_artifacts" {
  bucket = aws_s3_bucket.codepipeline_artifacts.id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = var.kms_key_id
      sse_algorithm     = "aws:kms"
    }
  }
}

# S3 Bucket public access block
resource "aws_s3_bucket_public_access_block" "codepipeline_artifacts" {
  bucket = aws_s3_bucket.codepipeline_artifacts.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# CodePipeline
resource "aws_codepipeline" "main" {
  name     = var.pipeline_name
  role_arn = var.codepipeline_service_role_arn

  artifact_store {
    location = aws_s3_bucket.codepipeline_artifacts.bucket
    type     = "S3"

    encryption_key {
      id   = var.kms_key_id
      type = "KMS"
    }
  }

  # Source Stage
  stage {
    name = "Source"

    action {
      name             = "Source"
      category         = "Source"
      owner            = "AWS"
      provider         = "CodeCommit"
      version          = "1"
      output_artifacts = ["source_output"]

      configuration = {
        RepositoryName = var.codecommit_repository_name
        BranchName     = var.source_branch
      }
    }
  }

  # Validation Stage (tflint, checkov, terraform fmt)
  stage {
    name = "Validate"

    action {
      name             = "TerraformLint"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["tflint_output"]

      configuration = {
        ProjectName = var.codebuild_projects.tflint
      }
    }

    action {
      name             = "CheckovScan"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["checkov_output"]
      run_order        = 1

      configuration = {
        ProjectName = var.codebuild_projects.checkov
      }
    }
  }

  # Development Stage
  stage {
    name = "Deploy-Dev"

    action {
      name             = "TerraformPlan-Dev"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["plan_dev_output"]

      configuration = {
        ProjectName = var.codebuild_projects.plan_dev
      }
    }

    action {
      name             = "TerraformApply-Dev"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output", "plan_dev_output"]
      output_artifacts = ["apply_dev_output"]
      run_order        = 2

      configuration = {
        ProjectName = var.codebuild_projects.apply_dev
      }
    }
  }

  # QA Stage
  stage {
    name = "Deploy-QA"

    action {
      name             = "Manual-Approval-QA"
      category         = "Approval"
      owner            = "AWS"
      provider         = "Manual"
      version          = "1"

      configuration = {
        NotificationArn    = var.approval_sns_topic_arn
        CustomData         = "Please review the Dev deployment and approve for QA deployment."
        ExternalEntityLink = var.external_link_qa
      }
    }

    action {
      name             = "TerraformPlan-QA"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["plan_qa_output"]
      run_order        = 2

      configuration = {
        ProjectName = var.codebuild_projects.plan_qa
      }
    }

    action {
      name             = "TerraformApply-QA"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output", "plan_qa_output"]
      output_artifacts = ["apply_qa_output"]
      run_order        = 3

      configuration = {
        ProjectName = var.codebuild_projects.apply_qa
      }
    }
  }

  # Staging Stage
  stage {
    name = "Deploy-Staging"

    action {
      name             = "Manual-Approval-Staging"
      category         = "Approval"
      owner            = "AWS"
      provider         = "Manual"
      version          = "1"

      configuration = {
        NotificationArn    = var.approval_sns_topic_arn
        CustomData         = "Please review the QA deployment and approve for Staging deployment."
        ExternalEntityLink = var.external_link_staging
      }
    }

    action {
      name             = "TerraformPlan-Staging"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["plan_staging_output"]
      run_order        = 2

      configuration = {
        ProjectName = var.codebuild_projects.plan_staging
      }
    }

    action {
      name             = "TerraformApply-Staging"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output", "plan_staging_output"]
      output_artifacts = ["apply_staging_output"]
      run_order        = 3

      configuration = {
        ProjectName = var.codebuild_projects.apply_staging
      }
    }
  }

  # Production Stage
  stage {
    name = "Deploy-Production"

    action {
      name             = "Manual-Approval-Production"
      category         = "Approval"
      owner            = "AWS"
      provider         = "Manual"
      version          = "1"

      configuration = {
        NotificationArn    = var.approval_sns_topic_arn
        CustomData         = "Please review the Staging deployment and approve for Production deployment. This is the final approval."
        ExternalEntityLink = var.external_link_production
      }
    }

    action {
      name             = "TerraformPlan-Production"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output"]
      output_artifacts = ["plan_prod_output"]
      run_order        = 2

      configuration = {
        ProjectName = var.codebuild_projects.plan_prod
      }
    }

    action {
      name             = "TerraformApply-Production"
      category         = "Build"
      owner            = "AWS"
      provider         = "CodeBuild"
      version          = "1"
      input_artifacts  = ["source_output", "plan_prod_output"]
      output_artifacts = ["apply_prod_output"]
      run_order        = 3

      configuration = {
        ProjectName = var.codebuild_projects.apply_prod
      }
    }
  }

  tags = merge(var.common_tags, {
    Name = var.pipeline_name
  })
}

# Random ID for bucket naming
resource "random_id" "bucket_suffix" {
  byte_length = 4
}