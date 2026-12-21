provider "aws" {
  region              = var.region
  allowed_account_ids = [var.account_id]

  default_tags {
    tags = {
      Project     = var.project
      Environment = var.environment
      ManagedBy   = "Terraform"
      Stack       = "01-state"
    }
  }
}

locals {
  name = "${var.project}-${var.environment}"
}
