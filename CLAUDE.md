# AWS Migration Design

A HIPAA-aligned AWS migration design for Bayou Clinic Partners, a fictional network of 8 clinics. The design is documented in full, and a small "slice" of it was deployed with Terraform, failure-tested and destroyed.

## Layout
| Path | What it is |
|---|---|
| `00-START-HERE/` | Build log in reading order, with `deep-dives/` |
| `docs/` | `design-plan.md`, `final-report.md`, `cost/`, and `adr/` (decision records, `template.md`) |
| `diagrams/` | draw.io architecture diagram |
| `iac/terraform/bootstrap/` | S3 state bucket, created once with local state |
| `iac/terraform/modules/` | `network`, `security`, `compute`, `database`, `storage`, `edge` are written; `identity`, `imaging`, `monitoring` are empty |
| `iac/terraform/environments/slice/` | The deployed slice. `dev/` and `prod/` hold only a README |
| `iac/cloudformation/`, `iac/cdk/` | Planned comparison versions, README only |
| `deploy-evidence/`, `screenshots/` | Proof from the live deploy |

## Check
```bash
terraform fmt -check -recursive iac/terraform
cd iac/terraform/environments/slice
terraform init -backend=false
terraform validate
```

- Needs Terraform 1.10 or later. There are no automated tests.
- `plan` and `apply` need AWS credentials and the remote state bucket. `apply` costs money: run it only when asked, and destroy afterwards.

## Conventions
- Each module has `main.tf`, `variables.tf`, `outputs.tf` and `versions.tf`. The main resource is named `this`.
- Tags come from provider `default_tags`: Environment, Owner, CostCenter, Application, DataClass, Compliance, BackupPolicy, ManagedBy.
- No subnet that holds patient data gets a route to the internet.
- A major design choice gets a new numbered ADR from `docs/adr/template.md`, and a row in the ADR README.
- Keep statuses in the READMEs matched to what is really built.
- Never commit state, `.tfvars`, keys or account IDs.
- Commit subjects start with the area: `terraform:`, `adr:`, `diagrams:`.
- Don't add inline comments to new code; leave existing ones alone.
