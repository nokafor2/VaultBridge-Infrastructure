# VaultBridge Infrastructure (Redesign)

Terraform configuration for the VaultBridge application footprint on AWS: networking, a public application server (EC2 with Elastic IP), and a private PostgreSQL database (RDS).

## Requirements

- [Terraform](https://developer.hashicorp.com/terraform/install) **1.6 or newer**.
- An AWS account and credentials (environment variables, shared config, or IAM role) with permission to manage the resources defined under `infra/` and to use the S3 backend and DynamoDB lock table.
- Bootstrap S3 bucket name must be **globally unique**; adjust `bootstrap` variables if the default name is already taken.

## Repository layout

| Path | Purpose |
|------|---------|
| `bootstrap/` | One-time (or rare) **local-state** workspace: creates the **S3 bucket** for remote Terraform state and a **DynamoDB table** for state locking. |
| `infra/` | Main workspace: **VPC**, subnets, security groups, **EC2**, **RDS PostgreSQL**, Elastic IP. Uses the **S3 remote backend** with **DynamoDB** locking (`dynamodb_table` in `infra/backend.tf`). |

## Quick start

### 1. Bootstrap (remote state bucket + lock table)

From `bootstrap/`:

```bash
cd bootstrap
terraform init
terraform plan
terraform apply
```

Confirm **`state_bucket_name`** and **`lock_table_name`** match `infra/backend.tf` (`bucket`, `dynamodb_table`, and `region`). If you change variable defaults, update `infra/backend.tf` accordingly.

### 2. Infrastructure (application stack)

Copy and edit variable values (do not commit secrets):

```bash
cd infra
# Create terraform.tfvars from your team’s template; set db_password, allowed_ssh_cidr, etc.
terraform init
terraform plan
terraform apply
```

`infra/.gitignore` excludes `terraform.tfvars` and local state; keep private keys and passwords out of version control.

### 3. Useful outputs

After `infra` apply, Terraform prints outputs such as:

- `ec2_public_ip` — SSH / HTTP entry point (with security groups as configured).
- `rds_endpoint` — PostgreSQL hostname and port for the application (reachable from the VPC; RDS is not public).

## Configuration notes

- **SSH access:** Restrict `allowed_ssh_cidr` in `terraform.tfvars` to your public IP `/32` (or a tight range) instead of `0.0.0.0/0` for anything beyond a throwaway lab.
- **EC2 key pair:** Terraform generates a key pair via `tls_private_key` and registers the public half in AWS; the private key is written to `ayua-key.pem` (gitignored). Back it up if you need SSH after apply.
- **RDS engine version:** PostgreSQL **16.x** is resolved at plan time via `data.aws_rds_engine_version` so a minor that AWS retired in your region does not break apply.

## IAM permissions

Terraform needs **S3** access to the state bucket and **DynamoDB** access to the lock table (read/write lock items keyed by `LockID`). Use least privilege scoped to that bucket and table.

**Note:** Newer Terraform versions may warn that `dynamodb_table` on the S3 backend is deprecated in favor of S3 native locking (`use_lockfile`). This project intentionally keeps DynamoDB locking until you choose to migrate.

## License / ownership

Project tagging defaults include `Company = "VaultBridge"` and `ManagedBy = "Terraform"` where configured. Adjust defaults in `infra/variables.tf` and provider `default_tags` as needed.

---

For a concise architecture and design summary, see [REPORT.md](REPORT.md).
