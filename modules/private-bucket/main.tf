variable "prefix" {
  description = "Lowercase S3 bucket prefix including a trailing dash. AWS provider adds a unique suffix."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,35}-$", var.prefix))
    error_message = "Provide a bucket prefix of 3 to 37 lowercase characters ending in a dash."
  }
}

resource "aws_s3_bucket" "this" {
  bucket_prefix = var.prefix
  force_destroy = false
}

resource "aws_s3_bucket_public_access_block" "this" {
  bucket                  = aws_s3_bucket.this.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = aws_s3_bucket.this.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = aws_s3_bucket.this.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_policy" "tls" {
  bucket = aws_s3_bucket.this.id
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "DenyInsecureTransport"
      Effect    = "Deny"
      Principal = "*"
      Action    = "s3:*"
      Resource  = [aws_s3_bucket.this.arn, "${aws_s3_bucket.this.arn}/*"]
      Condition = { Bool = { "aws:SecureTransport" = "false" } }
    }]
  })
  depends_on = [aws_s3_bucket_public_access_block.this]
}

output "name" {
  description = "Bucket name after access, versioning and encryption controls are in place."
  value       = aws_s3_bucket.this.id
  depends_on = [
    aws_s3_bucket_versioning.this, aws_s3_bucket_policy.tls,
    aws_s3_bucket_ownership_controls.this, aws_s3_bucket_server_side_encryption_configuration.this
  ]
}

output "arn" {
  description = "Bucket ARN for IAM policies."
  value       = aws_s3_bucket.this.arn
}
