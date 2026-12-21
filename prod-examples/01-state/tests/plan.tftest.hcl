mock_provider "aws" {}

variables {
  account_id = "123456789012"
  project    = "nnstore"
}

run "bootstrap" {
  command = plan
}

run "refuse_bad_account" {
  command = plan
  variables {
    account_id = "123"
  }
  expect_failures = [var.account_id]
}

run "private_bucket_controls" {
  command = plan
  module {
    source = "../../modules/private-bucket"
  }
  variables {
    prefix = "test-state-"
  }
  assert {
    condition = (
      !aws_s3_bucket.this.force_destroy &&
      aws_s3_bucket_public_access_block.this.block_public_acls &&
      aws_s3_bucket_public_access_block.this.block_public_policy &&
      aws_s3_bucket_public_access_block.this.ignore_public_acls &&
      aws_s3_bucket_public_access_block.this.restrict_public_buckets &&
      aws_s3_bucket_versioning.this.versioning_configuration[0].status == "Enabled" &&
      one(aws_s3_bucket_server_side_encryption_configuration.this.rule).apply_server_side_encryption_by_default[0].sse_algorithm == "AES256"
    )
    error_message = "Buckets must preserve data, block public access, encrypt and version objects."
  }
}
