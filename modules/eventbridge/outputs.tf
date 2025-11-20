output "codecommit_rule_arn" {
  description = "ARN of the CodeCommit EventBridge rule"
  value       = aws_cloudwatch_event_rule.codecommit_main_branch.arn
}

output "codebuild_rule_arn" {
  description = "ARN of the CodeBuild EventBridge rule"
  value       = var.enable_codebuild_notifications ? aws_cloudwatch_event_rule.codebuild_state_change[0].arn : null
}

output "codepipeline_rule_arn" {
  description = "ARN of the CodePipeline EventBridge rule"
  value       = var.enable_codepipeline_notifications ? aws_cloudwatch_event_rule.codepipeline_state_change[0].arn : null
}

output "custom_rule_arns" {
  description = "ARNs of custom EventBridge rules"
  value       = { for k, v in aws_cloudwatch_event_rule.custom : k => v.arn }
}