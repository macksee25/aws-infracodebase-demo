variable "repository_name" {
  description = "Name of the CodeCommit repository"
  type        = string
}

variable "repository_description" {
  description = "Description of the CodeCommit repository"
  type        = string
  default     = "Infrastructure as Code repository"
}

variable "create_approval_rule" {
  description = "Whether to create approval rule template"
  type        = bool
  default     = false
}

variable "protected_branch" {
  description = "Protected branch name"
  type        = string
  default     = "main"
}

variable "number_of_approvals_needed" {
  description = "Number of approvals needed"
  type        = number
  default     = 1
}

variable "approval_pool_members" {
  description = "List of approval pool members"
  type        = list(string)
  default     = []
}

variable "triggers" {
  description = "List of CodeCommit triggers"
  type = list(object({
    name            = string
    destination_arn = string
    events          = list(string)
    branches        = list(string)
  }))
  default = []
}

variable "common_tags" {
  description = "Common tags to apply to all resources"
  type        = map(string)
  default     = {}
}