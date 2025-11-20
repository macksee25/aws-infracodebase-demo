# CloudWatch Module

# CloudWatch Dashboard
resource "aws_cloudwatch_dashboard" "main" {
  count = var.create_dashboard ? 1 : 0

  dashboard_name = "${var.name_prefix}-dashboard"

  dashboard_body = jsonencode({
    widgets = [
      {
        type   = "metric"
        x      = 0
        y      = 0
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/ApplicationELB", "RequestCount"],
            [".", "TargetResponseTime"],
            [".", "HTTPCode_Target_2XX_Count"],
            [".", "HTTPCode_Target_4XX_Count"],
            [".", "HTTPCode_Target_5XX_Count"]
          ]
          view    = "timeSeries"
          stacked = false
          region  = data.aws_region.current.name
          title   = "Application Load Balancer Metrics"
          period  = 300
        }
      },
      {
        type   = "metric"
        x      = 0
        y      = 6
        width  = 12
        height = 6

        properties = {
          metrics = [
            ["AWS/CodeBuild", "Builds", "ProjectName", "${var.name_prefix}-terraform-plan"],
            [".", "Duration", ".", "."],
            [".", "FailedBuilds", ".", "."],
            [".", "SucceededBuilds", ".", "."]
          ]
          view    = "timeSeries"
          stacked = false
          region  = data.aws_region.current.name
          title   = "CodeBuild Metrics"
          period  = 300
        }
      }
    ]
  })
}

# CloudWatch Log Groups
resource "aws_cloudwatch_log_group" "codebuild" {
  for_each = var.codebuild_projects

  name              = "/aws/codebuild/${each.key}"
  retention_in_days = var.log_retention_days

  tags = merge(var.common_tags, {
    Name    = "/aws/codebuild/${each.key}"
    Project = each.key
  })
}

# CloudWatch Metric Alarms
resource "aws_cloudwatch_metric_alarm" "codebuild_failures" {
  for_each = var.codebuild_projects

  alarm_name          = "${var.name_prefix}-${each.key}-build-failures"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "FailedBuilds"
  namespace           = "AWS/CodeBuild"
  period              = "300"
  statistic           = "Sum"
  threshold           = "1"
  alarm_description   = "This metric monitors CodeBuild failed builds"
  alarm_actions       = var.sns_topic_arn != null ? [var.sns_topic_arn] : []

  dimensions = {
    ProjectName = each.key
  }

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-${each.key}-build-failures"
  })
}

# CloudWatch Metric Alarm for ALB Target Health
resource "aws_cloudwatch_metric_alarm" "alb_target_health" {
  count = var.create_alb_alarms ? 1 : 0

  alarm_name          = "${var.name_prefix}-alb-unhealthy-targets"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "2"
  metric_name         = "UnHealthyHostCount"
  namespace           = "AWS/ApplicationELB"
  period              = "300"
  statistic           = "Average"
  threshold           = "0"
  alarm_description   = "This metric monitors ALB unhealthy targets"
  alarm_actions       = var.sns_topic_arn != null ? [var.sns_topic_arn] : []

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-alb-unhealthy-targets"
  })
}

# SNS Topic for notifications (optional)
resource "aws_sns_topic" "alerts" {
  count = var.create_sns_topic ? 1 : 0

  name = "${var.name_prefix}-alerts"

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-alerts"
  })
}

# SNS Topic Subscription
resource "aws_sns_topic_subscription" "email" {
  count = var.create_sns_topic && var.notification_email != null ? 1 : 0

  topic_arn = aws_sns_topic.alerts[0].arn
  protocol  = "email"
  endpoint  = var.notification_email
}

# Data sources
data "aws_region" "current" {}