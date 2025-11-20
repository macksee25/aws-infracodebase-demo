output "cloudtrail_id" {
  description = "CloudTrail ID"
  value       = aws_cloudtrail.main.id
}

output "cloudtrail_arn" {
  description = "CloudTrail ARN"
  value       = aws_cloudtrail.main.arn
}

output "cloudtrail_bucket_id" {
  description = "S3 bucket ID for CloudTrail"
  value       = aws_s3_bucket.cloudtrail.id
}

output "cloudtrail_bucket_arn" {
  description = "S3 bucket ARN for CloudTrail"
  value       = aws_s3_bucket.cloudtrail.arn
}

output "cloudwatch_log_group_arn" {
  description = "CloudWatch log group ARN for CloudTrail"
  value       = var.enable_log_file_validation ? aws_cloudwatch_log_group.cloudtrail[0].arn : null
}