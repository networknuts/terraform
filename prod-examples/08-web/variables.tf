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

variable "certificate_arn" {
  description = "Issued ACM certificate for the service hostname in this account and region."
  type        = string
  validation {
    condition     = can(regex("^arn:aws:acm:${var.region}:${var.account_id}:certificate/[a-f0-9-]{36}$", var.certificate_arn))
    error_message = "Supply an ACM certificate ARN for this AWS account and region."
  }
}

variable "ami_id" {
  description = "Approved x86_64 EBS image serving HTTP on port 8080 and GET /health on boot."
  type        = string
  validation {
    condition     = can(regex("^ami-[0-9a-f]{17}$", var.ami_id))
    error_message = "Supply a regional application AMI ID."
  }
}

variable "client_cidr" {
  description = "IPv4 source network allowed to reach the HTTPS listener."
  type        = string
  validation {
    condition     = try(cidrnetmask(var.client_cidr) != "" && tonumber(split("/", var.client_cidr)[1]) >= 8 && cidrsubnet(var.client_cidr, 0, 0) == var.client_cidr, false)
    error_message = "Use a specific, aligned IPv4 CIDR (/8 or narrower), such as your VPN egress IP with /32."
  }
}

variable "deletion_protection" {
  description = "Set false and apply before intentionally deleting the ALB."
  type        = bool
  default     = true
  nullable    = false
}
