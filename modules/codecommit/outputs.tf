output "repository_id" {
  description = "CodeCommit repository ID"
  value       = aws_codecommit_repository.main.repository_id
}

output "repository_arn" {
  description = "CodeCommit repository ARN"
  value       = aws_codecommit_repository.main.arn
}

output "repository_name" {
  description = "CodeCommit repository name"
  value       = aws_codecommit_repository.main.repository_name
}

output "clone_url_http" {
  description = "CodeCommit repository HTTP clone URL"
  value       = aws_codecommit_repository.main.clone_url_http
}

output "clone_url_ssh" {
  description = "CodeCommit repository SSH clone URL"
  value       = aws_codecommit_repository.main.clone_url_ssh
}

output "approval_rule_template_name" {
  description = "Approval rule template name"
  value       = var.create_approval_rule ? aws_codecommit_approval_rule_template.main[0].name : null
}