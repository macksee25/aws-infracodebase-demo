output "codepipeline_kms_key_id" {
  description = "ID of the CodePipeline KMS key"
  value       = aws_kms_key.codepipeline.key_id
}

output "codepipeline_kms_key_arn" {
  description = "ARN of the CodePipeline KMS key"
  value       = aws_kms_key.codepipeline.arn
}

output "codepipeline_kms_alias_arn" {
  description = "ARN of the CodePipeline KMS key alias"
  value       = aws_kms_alias.codepipeline.arn
}

output "s3_kms_key_id" {
  description = "ID of the S3 KMS key"
  value       = var.create_s3_key ? aws_kms_key.s3[0].key_id : null
}

output "s3_kms_key_arn" {
  description = "ARN of the S3 KMS key"
  value       = var.create_s3_key ? aws_kms_key.s3[0].arn : null
}

output "s3_kms_alias_arn" {
  description = "ARN of the S3 KMS key alias"
  value       = var.create_s3_key ? aws_kms_alias.s3[0].arn : null
}