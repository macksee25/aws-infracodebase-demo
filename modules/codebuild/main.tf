# CodeBuild Module

# CodeBuild Projects
resource "aws_codebuild_project" "main" {
  for_each = var.build_projects

  name          = each.value.name
  description   = each.value.description
  service_role  = var.codebuild_service_role_arn

  artifacts {
    type = each.value.artifacts.type

    dynamic "location" {
      for_each = each.value.artifacts.location != null ? [each.value.artifacts.location] : []
      content {
        location = location.value
      }
    }
  }

  environment {
    compute_type                = each.value.environment.compute_type
    image                      = each.value.environment.image
    type                       = each.value.environment.type
    image_pull_credentials_type = each.value.environment.image_pull_credentials_type
    privileged_mode            = each.value.environment.privileged_mode

    dynamic "environment_variable" {
      for_each = each.value.environment.variables
      content {
        name  = environment_variable.key
        value = environment_variable.value
        type  = "PLAINTEXT"
      }
    }
  }

  source {
    type = each.value.source.type

    dynamic "location" {
      for_each = each.value.source.location != null ? [each.value.source.location] : []
      content {
        location = location.value
      }
    }

    dynamic "buildspec" {
      for_each = each.value.source.buildspec != null ? [each.value.source.buildspec] : []
      content {
        buildspec = buildspec.value
      }
    }
  }

  dynamic "vpc_config" {
    for_each = each.value.vpc_config != null ? [each.value.vpc_config] : []
    content {
      vpc_id             = vpc_config.value.vpc_id
      subnets            = vpc_config.value.subnets
      security_group_ids = vpc_config.value.security_group_ids
    }
  }

  dynamic "logs_config" {
    for_each = each.value.logs_config != null ? [each.value.logs_config] : []
    content {
      cloudwatch_logs {
        status      = logs_config.value.cloudwatch_logs.status
        group_name  = logs_config.value.cloudwatch_logs.group_name
        stream_name = logs_config.value.cloudwatch_logs.stream_name
      }
    }
  }

  tags = merge(var.common_tags, {
    Name = each.value.name
  })
}

# S3 Bucket for CodeBuild Cache
resource "aws_s3_bucket" "codebuild_cache" {
  count = var.create_cache_bucket ? 1 : 0

  bucket        = "${var.name_prefix}-codebuild-cache-${random_id.bucket_suffix.hex}"
  force_destroy = var.force_destroy_cache_bucket

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codebuild-cache"
  })
}

# S3 Bucket versioning for cache
resource "aws_s3_bucket_versioning" "codebuild_cache" {
  count = var.create_cache_bucket ? 1 : 0

  bucket = aws_s3_bucket.codebuild_cache[0].id
  versioning_configuration {
    status = "Enabled"
  }
}

# S3 Bucket encryption for cache
resource "aws_s3_bucket_server_side_encryption_configuration" "codebuild_cache" {
  count = var.create_cache_bucket ? 1 : 0

  bucket = aws_s3_bucket.codebuild_cache[0].id

  rule {
    apply_server_side_encryption_by_default {
      kms_master_key_id = var.kms_key_id
      sse_algorithm     = "aws:kms"
    }
  }
}

# S3 Bucket public access block for cache
resource "aws_s3_bucket_public_access_block" "codebuild_cache" {
  count = var.create_cache_bucket ? 1 : 0

  bucket = aws_s3_bucket.codebuild_cache[0].id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Random ID for bucket naming
resource "random_id" "bucket_suffix" {
  byte_length = 4
}