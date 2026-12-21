mock_provider "aws" {}

variables {
  account_id = "123456789012"
  project    = "nnstore"
  network = {
    account_id = "123456789012"
    name       = "nnstore-dev"
    region     = "ap-south-1"
    vpc_id     = "vpc-0123456789abcdef0"
    public     = ["subnet-00000001", "subnet-00000002"]
    app        = ["subnet-00000003", "subnet-00000004"]
    db         = ["subnet-00000005", "subnet-00000006"]
  }
  snapshot_suffix = "lab01"
}

run "private_database" {
  command = plan
  assert {
    condition = (
      !aws_db_instance.postgres.publicly_accessible &&
      aws_db_instance.postgres.storage_encrypted &&
      aws_db_instance.postgres.manage_master_user_password &&
      aws_db_instance.postgres.multi_az &&
      aws_db_instance.postgres.deletion_protection &&
      !aws_db_instance.postgres.skip_final_snapshot &&
      aws_db_instance.postgres.backup_retention_period >= 14
    )
    error_message = "Preserve private access, RDS credentials, encryption, failover and recovery."
  }
}

run "reject_single_zone_production" {
  command = plan
  variables {
    environment = "prod"
    network = {
      account_id = "123456789012"
      name       = "nnstore-prod"
      region     = "ap-south-1"
      vpc_id     = "vpc-0123456789abcdef0"
      public     = ["subnet-00000001", "subnet-00000002"]
      app        = ["subnet-00000003", "subnet-00000004"]
      db         = ["subnet-00000005", "subnet-00000006"]
    }
    multi_az = false
  }
  expect_failures = [var.multi_az]
}
