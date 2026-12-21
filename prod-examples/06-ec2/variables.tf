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

variable "database_client_sg" {
  description = "Optional client security group ID from 07-rds. Grants network access to PostgreSQL."
  type        = string
  default     = null
  validation {
    condition     = var.database_client_sg == null || can(regex("^sg-[0-9a-f]+$", var.database_client_sg))
    error_message = "Supply a client security group ID from the same VPC."
  }
}

variable "ami_id" {
  description = "Approved x86_64 AL2023 image with a recent SSM Agent. Defaults to the current public parameter."
  type        = string
  default     = null
  validation {
    condition     = var.ami_id == null || can(regex("^ami-[0-9a-f]{17}$", var.ami_id))
    error_message = "Use a regional AMI ID."
  }
}
