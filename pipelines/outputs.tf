output "codecommit_repository_name" {
  description = "Name of the CodeCommit repository"
  value       = module.codecommit.repository_name
}

output "codecommit_repository_arn" {
  description = "ARN of the CodeCommit repository"
  value       = module.codecommit.repository_arn
}

output "codecommit_clone_url_http" {
  description = "HTTPS clone URL for the repository"
  value       = module.codecommit.clone_url_http
}

output "codecommit_clone_url_ssh" {
  description = "SSH clone URL for the repository"
  value       = module.codecommit.clone_url_ssh
}

output "codepipeline_name" {
  description = "Name of the CodePipeline"
  value       = module.codepipeline.pipeline_name
}

output "codepipeline_arn" {
  description = "ARN of the CodePipeline"
  value       = module.codepipeline.pipeline_arn
}

output "artifacts_bucket_name" {
  description = "Name of the CodePipeline artifacts bucket"
  value       = module.codepipeline.artifacts_bucket_name
}

output "kms_key_arn" {
  description = "ARN of the KMS key used for encryption"
  value       = module.kms.codepipeline_kms_key_arn
}

output "codebuild_project_names" {
  description = "Names of all CodeBuild projects"
  value       = module.codebuild.project_names
}

output "cross_account_role_arns" {
  description = "ARNs of cross-account deployment roles"
  value       = module.iam.cross_account_deployment_role_arns
}

output "cloudwatch_dashboard_url" {
  description = "URL to the CloudWatch dashboard"
  value       = module.cloudwatch.dashboard_url
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic for notifications"
  value       = module.cloudwatch.sns_topic_arn
}

output "pipeline_url" {
  description = "URL to the CodePipeline in AWS Console"
  value       = "https://${data.aws_region.current.name}.console.aws.amazon.com/codesuite/codepipeline/pipelines/${module.codepipeline.pipeline_name}/view"
}

output "codecommit_url" {
  description = "URL to the CodeCommit repository in AWS Console"
  value       = "https://${data.aws_region.current.name}.console.aws.amazon.com/codesuite/codecommit/repositories/${module.codecommit.repository_name}/browse"
}

output "cloudtrail_arn" {
  description = "ARN of the CloudTrail (if enabled)"
  value       = var.enable_cloudtrail ? module.cloudtrail[0].cloudtrail_arn : null
}