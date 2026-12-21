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

variable "network" {
  description = "The network output from 02-network, passed as TF_VAR_network."
  type = object({
    account_id = string
    name       = string
    region     = string
    vpc_id     = string
    public     = list(string)
    app        = list(string)
    db         = list(string)
  })
  nullable = false

  validation {
    condition = (
      var.network.account_id == var.account_id && var.network.region == var.region &&
      var.network.name == local.name && can(regex("^vpc-[0-9a-f]+$", var.network.vpc_id)) &&
      alltrue([for tier in [var.network.public, var.network.app, var.network.db] : length(tier) == 2]) &&
      length(distinct(concat(var.network.public, var.network.app, var.network.db))) == 6
    )
    error_message = "Export the matching 02-network output with six distinct subnets in this account, project, environment and region."
  }
}

variable "multi_az" {
  description = "Maintain a synchronous standby in another zone."
  type        = bool
  default     = true
  nullable    = false
  validation {
    condition     = var.environment != "prod" || var.multi_az
    error_message = "Keep Multi-AZ enabled in prod."
  }
}

variable "deletion_protection" {
  description = "Set false and apply before intentional decommissioning."
  type        = bool
  default     = true
  nullable    = false
}

variable "snapshot_suffix" {
  description = "Unique suffix for the retained final snapshot. Change for each new deployment."
  type        = string
  nullable    = false
  validation {
    condition     = can(regex("^[a-z0-9]{1,20}$", var.snapshot_suffix))
    error_message = "Use 1 to 20 lowercase letters or digits."
  }
}
