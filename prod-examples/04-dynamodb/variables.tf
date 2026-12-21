variable "account_id" {
  description = "Expected 12-digit AWS account ID. The provider rejects other accounts."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[0-9]{12}$", var.account_id))
    error_message = "Supply a 12-digit AWS account ID as a string."
  }
}

variable "region" {
  description = "Commercial AWS region for the stack."
  type        = string
  default     = "ap-south-1"
  nullable    = false
}

variable "project" {
  description = "Short project name unique within this environment."
  type        = string
  nullable    = false

  validation {
    condition     = can(regex("^[a-z][a-z0-9]{1,13}$", var.project))
    error_message = "Use 2 to 14 lowercase letters or digits, starting with a letter."
  }
}

variable "environment" {
  description = "Deployment environment used in names and tags."
  type        = string
  default     = "dev"
  nullable    = false

  validation {
    condition     = contains(["dev", "stage", "prod"], var.environment)
    error_message = "Choose dev, stage or prod."
  }
}

variable "deletion_protection" {
  description = "Require a separate apply to unprotect the table before deletion."
  type        = bool
  default     = true
  nullable    = false
}
