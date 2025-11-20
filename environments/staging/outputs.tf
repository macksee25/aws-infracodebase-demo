output "vpc_id" {
  description = "ID of the VPC"
  value       = module.vpc_primary.vpc_id
}

output "vpc_cidr_block" {
  description = "CIDR block of the VPC"
  value       = module.vpc_primary.vpc_cidr_block
}

output "public_subnet_ids" {
  description = "IDs of the public subnets"
  value       = module.vpc_primary.public_subnet_ids
}

output "private_subnet_ids" {
  description = "IDs of the private subnets"
  value       = module.vpc_primary.private_subnet_ids
}

output "alb_dns_name" {
  description = "DNS name of the Application Load Balancer"
  value       = module.alb_primary.alb_dns_name
}

output "alb_zone_id" {
  description = "Zone ID of the Application Load Balancer"
  value       = module.alb_primary.alb_zone_id
}

output "alb_arn" {
  description = "ARN of the Application Load Balancer"
  value       = module.alb_primary.alb_arn
}

output "target_group_arns" {
  description = "ARNs of the target groups"
  value       = module.alb_primary.target_group_arns
}

output "kms_key_arn" {
  description = "ARN of the KMS key"
  value       = module.kms.codepipeline_kms_key_arn
}

output "cloudwatch_dashboard_url" {
  description = "URL to the CloudWatch dashboard"
  value       = module.cloudwatch.dashboard_url
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic for notifications"
  value       = module.cloudwatch.sns_topic_arn
}

# Multi-region outputs
output "west_vpc_id" {
  description = "ID of the VPC in us-west-2"
  value       = var.enable_multi_region ? module.vpc_west[0].vpc_id : null
}

output "west_alb_dns_name" {
  description = "DNS name of the ALB in us-west-2"
  value       = var.enable_multi_region ? module.alb_west[0].alb_dns_name : null
}

output "west_alb_zone_id" {
  description = "Zone ID of the ALB in us-west-2"
  value       = var.enable_multi_region ? module.alb_west[0].alb_zone_id : null
}

# Environment information
output "environment" {
  description = "Environment name"
  value       = "dev"
}

output "region" {
  description = "Primary region"
  value       = data.aws_region.current.name
}

output "account_id" {
  description = "AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}

# CloudTrail outputs (if enabled)
output "cloudtrail_arn" {
  description = "ARN of CloudTrail (if enabled)"
  value       = var.enable_cloudtrail ? module.cloudtrail[0].cloudtrail_arn : null
}

output "cloudtrail_bucket_name" {
  description = "S3 bucket name for CloudTrail (if enabled)"
  value       = var.enable_cloudtrail ? module.cloudtrail[0].cloudtrail_bucket_id : null
}