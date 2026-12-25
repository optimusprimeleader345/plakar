# VaultOps — Hardened AWS S3 Backup Repository (Terraform)
# Provisions an encrypted, versioned, public-access-blocked, TLS-only,
# Object Lock (WORM) S3 bucket designed for append-only Plakar Kloset stores.
#
# Review placeholders (aws_region, bucket_name, retention_days) before apply.
# NOTE: S3 Object Lock must be enabled at bucket creation time and cannot be
# removed once Compliance mode is applied.

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "aws_region" {
  type        = string
  default     = "ap-south-1"
  description = "AWS region for the encrypted Kloset backup bucket."
}

variable "bucket_name" {
  type        = string
  description = "Globally unique S3 bucket name for VaultOps backups."
}

variable "object_lock_mode" {
  type        = string
  default     = "GOVERNANCE"
  description = "WORM mode: GOVERNANCE (lab/admin-overridable) or COMPLIANCE (strict immutable)."
  validation {
    condition     = contains(["GOVERNANCE", "COMPLIANCE"], var.object_lock_mode)
    error_message = "object_lock_mode must be GOVERNANCE or COMPLIANCE."
  }
}

variable "retention_days" {
  type        = number
  default     = 30
  description = "Default Object Lock retention period in days."
}

provider "aws" {
  region = var.aws_region
}

resource "aws_kms_key" "vaultops" {
  description             = "VaultOps S3 SSE-KMS key for Kloset backup bucket"
  deletion_window_in_days = 30
  enable_key_rotation     = true
}

resource "aws_kms_alias" "vaultops" {
  name          = "alias/vaultops-backup"
  target_key_id = aws_kms_key.vaultops.key_id
}

resource "aws_s3_bucket" "vaultops" {
  bucket              = var.bucket_name
  object_lock_enabled = true
}

resource "aws_s3_bucket_public_access_block" "vaultops" {
  bucket = aws_s3_bucket.vaultops.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "vaultops" {
  bucket = aws_s3_bucket.vaultops.id

  rule {
    object_ownership = "BucketOwnerEnforced"
  }
}

resource "aws_s3_bucket_versioning" "vaultops" {
  bucket = aws_s3_bucket.vaultops.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "vaultops" {
  bucket = aws_s3_bucket.vaultops.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.vaultops.arn
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_object_lock_configuration" "vaultops" {
  bucket = aws_s3_bucket.vaultops.id

  rule {
    default_retention {
      mode = var.object_lock_mode
      days = var.retention_days
    }
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "vaultops" {
  bucket = aws_s3_bucket.vaultops.id

  rule {
    id     = "vaultops-tiering"
    status = "Enabled"

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "GLACIER_IR"
    }

    noncurrent_version_expiration {
      noncurrent_days = 90
    }
  }
}

data "aws_iam_policy_document" "tls_only" {
  statement {
    sid     = "DenyInsecureHTTP"
    effect  = "Deny"
    actions = ["s3:*"]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    resources = [
      aws_s3_bucket.vaultops.arn,
      "${aws_s3_bucket.vaultops.arn}/*",
    ]

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "tls_only" {
  bucket = aws_s3_bucket.vaultops.id
  policy = data.aws_iam_policy_document.tls_only.json
}

output "bucket_name" {
  value = aws_s3_bucket.vaultops.bucket
}

output "kms_key_arn" {
  value = aws_kms_key.vaultops.arn
}
