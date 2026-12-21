module "data" {
  source = "../../modules/private-bucket"
  prefix = "${local.name}-files-"
}

resource "aws_s3_bucket_lifecycle_configuration" "files" {
  bucket = module.data.name

  rule {
    id     = "limit-old-versions"
    status = "Enabled"
    filter {}

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}
