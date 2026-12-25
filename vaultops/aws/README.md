# VaultOps — AWS S3 Immutable Offsite Backup Lab (IaC + Least-Privilege IAM)

This directory provides **AWS infrastructure-as-code and IAM security controls** for hosting an offsite, ransomware-resistant **Plakar Kloset** store on Amazon S3 (implementing the offsite leg of a **3-2-1 backup strategy**).

## Contents

| File | Purpose | Security & Cost Controls |
| :--- | :--- | :--- |
| [s3-bucket-terraform.tf](./s3-bucket-terraform.tf) | Terraform IaC for AWS S3 backup vault | **Object Lock (WORM)**, **SSE-KMS** with automatic key rotation, Versioning enabled, all 4 Public Access Block flags, `BucketOwnerEnforced`, TLS-only bucket policy (`aws:SecureTransport: false` Deny), lifecycle tiering (`Standard` → `STANDARD_IA` at 30d → `GLACIER_IR` at 90d). |
| [iam-backup-policy.json](./iam-backup-policy.json) | Least-privilege IAM policy for backup host | Prefix-scoped `s3:ListBucket`/`GetObject`/`PutObject`, KMS conditioned on `kms:ViaService`, explicit **`Deny`** on `s3:DeleteObject*`, `s3:DeleteBucket`, `s3:PutBucketPolicy`, `s3:BypassGovernanceRetention`, and non-TLS requests. |

> **Defense-in-Depth:** Plakar encrypts **data and metadata client-side** (AES-256-GCM-SIV + keyed BLAKE3) *before* anything leaves the host. AWS SSE-KMS adds a second server-side envelope layer so neither compromised S3 creds nor plaintext storage access exposes backups.

## 1. Validate & Provision (Terraform)

```sh
cd vaultops/aws

terraform init
terraform fmt -check
terraform validate

# Preview changes before creating AWS resources
terraform plan -var="bucket_name=your-unique-vaultops-backup-bucket"

# Apply when ready (defaults to GOVERNANCE mode, 30-day retention, ap-south-1)
terraform apply -var="bucket_name=your-unique-vaultops-backup-bucket"
```

> **Cost & Lock Safety Warning:** Use `object_lock_mode = "GOVERNANCE"` in lab/test accounts. `COMPLIANCE` mode **cannot** be shortened or bypassed even by the AWS root user until retention expires. Destroy test buckets promptly when finished.

## 2. Connect Plakar to S3 & Sync Offsite

```sh
# Install or build the open-source S3 integration
plakar pkg add s3        # or offline/no-login: plakar pkg build s3

# Register the S3 store (use IAM role / scoped credentials — never root keys)
plakar store add mybucket \
  location=s3://s3.ap-south-1.amazonaws.com/your-unique-vaultops-backup-bucket/kloset \
  access_key="<IAM_ACCESS_KEY>" \
  secret_access_key="<IAM_SECRET_KEY>"

# Initialize, back up, sync (3-2-1), and verify
export PLAKAR_PASSPHRASE="$(openssl rand -hex 24)"
plakar at @mybucket create
plakar at /var/backups/kloset sync to @mybucket
plakar at @mybucket check
```

## 3. Verify AWS Security Posture (CLI Checks)

```sh
BUCKET="your-unique-vaultops-backup-bucket"

# Confirm all 4 Public Access Block controls are true
aws s3api get-public-access-block --bucket "${BUCKET}"

# Confirm Object Lock WORM retention is active
aws s3api get-object-lock-configuration --bucket "${BUCKET}"

# Confirm KMS default encryption is active
aws s3api get-bucket-encryption --bucket "${BUCKET}"

# Confirm versioning is Enabled
aws s3api get-bucket-versioning --bucket "${BUCKET}"

# Confirm TLS-only deny policy is attached
aws s3api get-bucket-policy --bucket "${BUCKET}"

# Negative test: confirm backup IAM principal CANNOT delete objects (expect AccessDenied)
aws s3api delete-object --bucket "${BUCKET}" --key kloset/test-object
```

## 4. Operational Note on Maintenance & Retention

Because the daily backup IAM policy explicitly **denies** `s3:DeleteObject` / `s3:DeleteObjectVersion`, routine compromised-host attacks cannot erase backups. Run `plakar prune -apply` and `plakar maintenance` only from a **separate break-glass admin role** (with MFA + CloudTrail alerting) after any Object Lock retention window expires.
