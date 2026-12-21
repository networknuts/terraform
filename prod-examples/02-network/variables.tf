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

variable "zones" {
  description = "Two standard availability zones, in stable order. Reordering replaces subnets."
  type        = list(string)
  nullable    = false
  validation {
    condition = length(distinct(var.zones)) == 2 && length(var.zones) == 2 && alltrue([
      for zone in var.zones : can(regex("^${var.region}[a-z]$", zone))
    ])
    error_message = "Choose two different standard AZ names in the selected region."
  }
}

variable "vpc_cidr" {
  description = "Canonical private IPv4 /16, checked for overlaps by the operator."
  type        = string
  default     = "10.42.0.0/16"
  validation {
    condition = try(
      cidrsubnet(var.vpc_cidr, 0, 0) == var.vpc_cidr &&
      can(regex("^(10\\.|172\\.(1[6-9]|2[0-9]|3[01])\\.|192\\.168\\.).*/16$", var.vpc_cidr)), false
    )
    error_message = "Choose an aligned RFC 1918 /16, such as 10.42.0.0/16."
  }
}

variable "enable_nat" {
  description = "Create one metered NAT gateway and Elastic IP per zone for application egress."
  type        = bool
  default     = false
  nullable    = false
}
