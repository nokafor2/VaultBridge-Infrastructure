# VaultBridge Infrastructure — Design Report

**Scope:** AWS resources defined in this repository for the VaultBridge “redesign” stack.  
**Tooling:** Terraform (AWS provider ~> 5.x), remote state on **S3** with **DynamoDB** state locking via the `dynamodb_table` backend argument.

## 1. Objectives

- Provide an isolated **VPC** with public and private subnets across two availability zones.
- Run the **application** on **EC2** in a public subnet with a **stable public IPv4** (Elastic IP).
- Run **PostgreSQL** on **Amazon RDS** in **private** subnets, reachable from the application tier only.
- Use **remote state** on S3 with **DynamoDB-backed** locking to serialize `plan` / `apply` across collaborators and automation.

## 2. High-level architecture

```mermaid
flowchart LR
  subgraph internet[Internet]
    U[Operators / users]
  end
  subgraph vpc[VPC]
    subgraph pub[Public subnets]
      EC2[EC2 app instance]
      EIP[Elastic IP]
    end
    subgraph priv[Private subnets]
      RDS[(RDS PostgreSQL)]
    end
  end
  U -->|SSH / app traffic per SG| EIP --> EC2
  EC2 -->|PostgreSQL| RDS
```

- **Edge:** Security groups restrict ingress (for example SSH from configured CIDRs, application ports as defined in Terraform).
- **Data tier:** RDS has `publicly_accessible = false` and is placed on a DB subnet group in private subnets.

## 3. Workspace model

| Workspace | State | Creates |
|-----------|--------|---------|
| `bootstrap/` | Local (default) | S3 bucket for Terraform state (versioning, SSE-S3, public access blocked) and a **DynamoDB** table (`LockID` string partition key) for locks. |
| `infra/` | Remote S3 (`infra/terraform.tfstate`) | VPC, subnets, route tables, security groups, EC2, EIP, RDS, parameter/subnet groups. |

Bootstrap must succeed before `infra init` can use the configured backend (bucket and lock table must exist; IAM must allow state reads/writes and lock table access).

## 4. Notable design choices

- **State locking:** **DynamoDB** is used as the Terraform lock store (`dynamodb_table` in `infra/backend.tf`), provisioned by `bootstrap/`. This avoids concurrent applies corrupting shared state.
- **PostgreSQL version:** Engine version is not hard-coded to a single minor. A data source selects an available **16.x** build compatible with parameter group family `postgres16`, reducing region-specific “invalid engine version” failures.
- **IMDSv2:** EC2 metadata is configured to require HTTP tokens (`http_tokens = "required"`), which is AWS’s recommended posture for the instance metadata service.
- **Tags:** Default tags on the AWS provider label resources with company, project, environment, and `ManagedBy = "Terraform"` for inventory and cost allocation.

## 5. Security posture (summary)

**Strengths**

- RDS is not publicly exposed; network path is VPC-internal from the app security group.
- State bucket is private and versioned, with encryption at rest.
- SSH and database exposure are driven by variables so operators can tighten CIDRs per environment.

**Residual risks / lab defaults**

- Broad SSH CIDR (e.g. `0.0.0.0/0`) is unsafe for production; restrict to known admin IPs.
- Secrets in `terraform.tfvars` must stay local or in a secure secret store; they must not be committed.
- Single-AZ patterns or small instance classes may be acceptable for dev but need revisiting for production SLAs.

## 6. Operational checklist

1. Run `bootstrap` apply; verify `bucket` and `dynamodb_table` in `infra/backend.tf` match outputs / your naming.
2. Maintain `infra/terraform.tfvars` (or equivalent `-var-file`) with environment-specific values.
3. After apply, record outputs (`ec2_public_ip`, `rds_endpoint`) for application configuration.
4. If the Terraform CLI warns that `dynamodb_table` is deprecated, you can ignore it while staying on this design, or plan a migration to S3 `use_lockfile` later (see HashiCorp S3 backend docs).

## 7. Suggested follow-ups

- Add a `terraform.tfvars.example` (non-secret defaults only) for onboarding.
- Narrow security group rules and split environments (`dev` / `staging` / `prod`) via separate workspaces or var files.
- Consider AWS Secrets Manager or SSM for the RDS password instead of a plain variable in tfvars.
- Enable more aggressive backup / `skip_final_snapshot` review for production workloads.

---

*Resource names and tags follow `var.project_name` and `var.environment`.*
