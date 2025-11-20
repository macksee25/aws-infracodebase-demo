output "project_arns" {
  description = "ARNs of CodeBuild projects"
  value       = { for k, v in aws_codebuild_project.main : k => v.arn }
}

output "project_names" {
  description = "Names of CodeBuild projects"
  value       = { for k, v in aws_codebuild_project.main : k => v.name }
}

output "cache_bucket_name" {
  description = "Name of CodeBuild cache bucket"
  value       = var.create_cache_bucket ? aws_s3_bucket.codebuild_cache[0].id : null
}

output "cache_bucket_arn" {
  description = "ARN of CodeBuild cache bucket"
  value       = var.create_cache_bucket ? aws_s3_bucket.codebuild_cache[0].arn : null
}