output "cross_account_deployment_role_arns" {
  description = "ARNs of cross-account deployment roles"
  value       = aws_iam_role.cross_account_deployment[*].arn
}

output "cross_account_deployment_role_names" {
  description = "Names of cross-account deployment roles"
  value       = aws_iam_role.cross_account_deployment[*].name
}

output "codebuild_service_role_arn" {
  description = "ARN of CodeBuild service role"
  value       = var.create_codebuild_role ? aws_iam_role.codebuild_service[0].arn : null
}

output "codebuild_service_role_name" {
  description = "Name of CodeBuild service role"
  value       = var.create_codebuild_role ? aws_iam_role.codebuild_service[0].name : null
}

output "codepipeline_service_role_arn" {
  description = "ARN of CodePipeline service role"
  value       = var.create_codepipeline_role ? aws_iam_role.codepipeline_service[0].arn : null
}

output "codepipeline_service_role_name" {
  description = "Name of CodePipeline service role"
  value       = var.create_codepipeline_role ? aws_iam_role.codepipeline_service[0].name : null
}

output "eventbridge_role_arn" {
  description = "ARN of EventBridge service role"
  value       = var.create_eventbridge_role ? aws_iam_role.eventbridge_role[0].arn : null
}

output "eventbridge_role_name" {
  description = "Name of EventBridge service role"
  value       = var.create_eventbridge_role ? aws_iam_role.eventbridge_role[0].name : null
}