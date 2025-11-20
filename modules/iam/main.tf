# IAM Module for Cross-Account Roles and Policies

# Cross-Account Deployment Role
resource "aws_iam_role" "cross_account_deployment" {
  count = length(var.target_account_ids)

  name = "${var.name_prefix}-cross-account-deployment-${var.target_environments[count.index]}"
  path = var.iam_path

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.tooling_account_id}:root"
        }
        Action = "sts:AssumeRole"
        Condition = {
          StringEquals = {
            "sts:ExternalId" = var.external_id
          }
        }
      },
      {
        Effect = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  max_session_duration = var.max_session_duration

  tags = merge(var.common_tags, {
    Name        = "${var.name_prefix}-cross-account-deployment-${var.target_environments[count.index]}"
    Environment = var.target_environments[count.index]
    Purpose     = "CrossAccountDeployment"
  })
}

# Cross-Account Deployment Policy
resource "aws_iam_role_policy" "cross_account_deployment" {
  count = length(var.target_account_ids)

  name = "${var.name_prefix}-cross-account-deployment-policy-${var.target_environments[count.index]}"
  role = aws_iam_role.cross_account_deployment[count.index].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          # EC2 permissions
          "ec2:*",
          # ELB permissions
          "elasticloadbalancing:*",
          # Route53 permissions
          "route53:*",
          # S3 permissions
          "s3:*",
          # IAM permissions (limited)
          "iam:GetRole",
          "iam:GetRolePolicy",
          "iam:GetInstanceProfile",
          "iam:PassRole",
          "iam:ListRoles",
          "iam:ListInstanceProfiles",
          "iam:CreateRole",
          "iam:DeleteRole",
          "iam:AttachRolePolicy",
          "iam:DetachRolePolicy",
          "iam:PutRolePolicy",
          "iam:DeleteRolePolicy",
          "iam:CreateInstanceProfile",
          "iam:DeleteInstanceProfile",
          "iam:AddRoleToInstanceProfile",
          "iam:RemoveRoleFromInstanceProfile",
          "iam:TagRole",
          "iam:UntagRole",
          # CloudWatch permissions
          "logs:*",
          "cloudwatch:*",
          # KMS permissions
          "kms:Decrypt",
          "kms:DescribeKey",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncrypt*",
          # SSM permissions
          "ssm:GetParameter",
          "ssm:GetParameters",
          "ssm:GetParametersByPath",
          # CloudTrail permissions (read-only)
          "cloudtrail:DescribeTrails",
          "cloudtrail:GetTrailStatus",
          "cloudtrail:LookupEvents"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "sts:AssumeRole"
        ]
        Resource = "*"
        Condition = {
          StringEquals = {
            "aws:RequestedRegion" = var.allowed_regions
          }
        }
      }
    ]
  })
}

# CodeBuild Service Role (for Central Tooling Account)
resource "aws_iam_role" "codebuild_service" {
  count = var.create_codebuild_role ? 1 : 0

  name = "${var.name_prefix}-codebuild-service-role"
  path = var.iam_path

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "codebuild.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name    = "${var.name_prefix}-codebuild-service-role"
    Purpose = "CodeBuildService"
  })
}

# CodeBuild Service Role Policy
resource "aws_iam_role_policy" "codebuild_service" {
  count = var.create_codebuild_role ? 1 : 0

  name = "${var.name_prefix}-codebuild-service-policy"
  role = aws_iam_role.codebuild_service[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ]
        Resource = "arn:aws:logs:*:*:*"
      },
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketAcl",
          "s3:GetBucketLocation",
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject"
        ]
        Resource = [
          "${var.artifacts_bucket_arn}",
          "${var.artifacts_bucket_arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "codecommit:GitPull"
        ]
        Resource = var.codecommit_repository_arn
      },
      {
        Effect = "Allow"
        Action = [
          "sts:AssumeRole"
        ]
        Resource = aws_iam_role.cross_account_deployment[*].arn
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:DescribeKey",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncrypt*"
        ]
        Resource = var.kms_key_arn
      }
    ]
  })
}

# CodePipeline Service Role
resource "aws_iam_role" "codepipeline_service" {
  count = var.create_codepipeline_role ? 1 : 0

  name = "${var.name_prefix}-codepipeline-service-role"
  path = var.iam_path

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "codepipeline.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name    = "${var.name_prefix}-codepipeline-service-role"
    Purpose = "CodePipelineService"
  })
}

# CodePipeline Service Role Policy
resource "aws_iam_role_policy" "codepipeline_service" {
  count = var.create_codepipeline_role ? 1 : 0

  name = "${var.name_prefix}-codepipeline-service-policy"
  role = aws_iam_role.codepipeline_service[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:GetBucketVersioning",
          "s3:GetObject",
          "s3:GetObjectVersion",
          "s3:PutObject"
        ]
        Resource = [
          var.artifacts_bucket_arn,
          "${var.artifacts_bucket_arn}/*"
        ]
      },
      {
        Effect = "Allow"
        Action = [
          "codecommit:CancelUploadArchive",
          "codecommit:GetBranch",
          "codecommit:GetCommit",
          "codecommit:GetRepository",
          "codecommit:ListBranches",
          "codecommit:ListRepositories"
        ]
        Resource = var.codecommit_repository_arn
      },
      {
        Effect = "Allow"
        Action = [
          "codebuild:BatchGetBuilds",
          "codebuild:StartBuild"
        ]
        Resource = "*"
      },
      {
        Effect = "Allow"
        Action = [
          "kms:Decrypt",
          "kms:DescribeKey",
          "kms:Encrypt",
          "kms:GenerateDataKey",
          "kms:ReEncrypt*"
        ]
        Resource = var.kms_key_arn
      }
    ]
  })
}

# EventBridge Rule Role
resource "aws_iam_role" "eventbridge_role" {
  count = var.create_eventbridge_role ? 1 : 0

  name = "${var.name_prefix}-eventbridge-role"
  path = var.iam_path

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "events.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name    = "${var.name_prefix}-eventbridge-role"
    Purpose = "EventBridge"
  })
}

# EventBridge Rule Role Policy
resource "aws_iam_role_policy" "eventbridge_role" {
  count = var.create_eventbridge_role ? 1 : 0

  name = "${var.name_prefix}-eventbridge-policy"
  role = aws_iam_role.eventbridge_role[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "codepipeline:StartPipelineExecution"
        ]
        Resource = "*"
      }
    ]
  })
}