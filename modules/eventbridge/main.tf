# EventBridge Module

# EventBridge Rule for CodeCommit repository state changes
resource "aws_cloudwatch_event_rule" "codecommit_main_branch" {
  name        = "${var.name_prefix}-codecommit-main-branch"
  description = "Trigger CodePipeline on commits to main branch"

  event_pattern = jsonencode({
    source      = ["aws.codecommit"]
    detail-type = ["CodeCommit Repository State Change"]
    resources   = [var.codecommit_repository_arn]
    detail = {
      referenceType = ["branch"]
      referenceName = [var.trigger_branch]
    }
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codecommit-main-branch"
  })
}

# EventBridge Target for CodePipeline
resource "aws_cloudwatch_event_target" "codepipeline" {
  rule     = aws_cloudwatch_event_rule.codecommit_main_branch.name
  arn      = var.codepipeline_arn
  role_arn = var.eventbridge_role_arn

  tags = var.common_tags
}

# Additional EventBridge Rule for CodeBuild state changes
resource "aws_cloudwatch_event_rule" "codebuild_state_change" {
  count = var.enable_codebuild_notifications ? 1 : 0

  name        = "${var.name_prefix}-codebuild-state-change"
  description = "Monitor CodeBuild state changes"

  event_pattern = jsonencode({
    source      = ["aws.codebuild"]
    detail-type = ["CodeBuild Build State Change"]
    detail = {
      build-status = ["FAILED", "SUCCEEDED", "STOPPED"]
      project-name = var.codebuild_project_names
    }
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codebuild-state-change"
  })
}

# EventBridge Target for SNS notifications
resource "aws_cloudwatch_event_target" "sns_notification" {
  count = var.enable_codebuild_notifications && var.sns_topic_arn != null ? 1 : 0

  rule = aws_cloudwatch_event_rule.codebuild_state_change[0].name
  arn  = var.sns_topic_arn

  tags = var.common_tags
}

# EventBridge Rule for CodePipeline state changes
resource "aws_cloudwatch_event_rule" "codepipeline_state_change" {
  count = var.enable_codepipeline_notifications ? 1 : 0

  name        = "${var.name_prefix}-codepipeline-state-change"
  description = "Monitor CodePipeline state changes"

  event_pattern = jsonencode({
    source      = ["aws.codepipeline"]
    detail-type = ["CodePipeline Pipeline Execution State Change"]
    detail = {
      state = ["FAILED", "SUCCEEDED"]
      pipeline = [var.codepipeline_name]
    }
  })

  tags = merge(var.common_tags, {
    Name = "${var.name_prefix}-codepipeline-state-change"
  })
}

# EventBridge Target for CodePipeline SNS notifications
resource "aws_cloudwatch_event_target" "codepipeline_sns_notification" {
  count = var.enable_codepipeline_notifications && var.sns_topic_arn != null ? 1 : 0

  rule = aws_cloudwatch_event_rule.codepipeline_state_change[0].name
  arn  = var.sns_topic_arn

  tags = var.common_tags
}

# Custom EventBridge Rules
resource "aws_cloudwatch_event_rule" "custom" {
  for_each = var.custom_event_rules

  name        = each.value.name
  description = each.value.description

  event_pattern   = each.value.event_pattern
  schedule_expression = each.value.schedule_expression

  tags = merge(var.common_tags, {
    Name = each.value.name
  })
}

# Custom EventBridge Targets
resource "aws_cloudwatch_event_target" "custom" {
  for_each = var.custom_event_rules

  rule = aws_cloudwatch_event_rule.custom[each.key].name
  arn  = each.value.target_arn

  dynamic "role_arn" {
    for_each = each.value.role_arn != null ? [each.value.role_arn] : []
    content {
      role_arn = role_arn.value
    }
  }

  tags = var.common_tags
}