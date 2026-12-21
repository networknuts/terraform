mock_provider "aws" {}

variables {
  account_id = "123456789012"
  project    = "nnstore"
}

run "bound_old_version_costs" {
  command = plan
  assert {
    condition = (
      one(aws_s3_bucket_lifecycle_configuration.files.rule).noncurrent_version_expiration[0].noncurrent_days == 90 &&
      length(one(aws_s3_bucket_lifecycle_configuration.files.rule).expiration) == 0
    )
    error_message = "Expire only old versions after 90 days."
  }
}
