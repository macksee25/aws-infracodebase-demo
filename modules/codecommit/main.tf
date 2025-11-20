# CodeCommit Module

# CodeCommit Repository
resource "aws_codecommit_repository" "main" {
  repository_name = var.repository_name
  description     = var.repository_description

  tags = merge(var.common_tags, {
    Name = var.repository_name
  })
}

# CodeCommit Approval Rule Template (optional)
resource "aws_codecommit_approval_rule_template" "main" {
  count = var.create_approval_rule ? 1 : 0

  name        = "${var.repository_name}-approval-rule"
  description = "Approval rule for ${var.repository_name}"

  content = jsonencode({
    Version               = "2018-11-08"
    DestinationReferences = ["refs/heads/${var.protected_branch}"]
    Statements = [{
      Type                    = "Approvers"
      NumberOfApprovalsNeeded = var.number_of_approvals_needed
      ApprovalPoolMembers     = var.approval_pool_members
    }]
  })
}

# Associate Approval Rule Template with Repository
resource "aws_codecommit_approval_rule_template_association" "main" {
  count = var.create_approval_rule ? 1 : 0

  approval_rule_template_name = aws_codecommit_approval_rule_template.main[0].name
  repository_name             = aws_codecommit_repository.main.repository_name
}

# CodeCommit Trigger (for EventBridge integration)
resource "aws_codecommit_trigger" "main" {
  count = length(var.triggers)

  repository_name = aws_codecommit_repository.main.repository_name

  trigger {
    name            = var.triggers[count.index].name
    destination_arn = var.triggers[count.index].destination_arn
    events          = var.triggers[count.index].events
    branches        = var.triggers[count.index].branches
  }
}