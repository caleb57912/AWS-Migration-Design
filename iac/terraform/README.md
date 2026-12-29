# Terraform

Reusable modules and the environment that wires them together. The slice is built and was deployed; `dev` and `prod` are planned.

[← Back to infrastructure as code](../README.md)

| Folder | What's inside | Status |
|---|---|---|
| [`bootstrap/`](bootstrap/README.md) | The encrypted S3 bucket that stores Terraform state, and the budget alerts; created once before anything else | ✅ Built |
| [`modules/`](modules/README.md) | One module per layer of the design | ✅ 6 built · 🔜 3 planned |
| [`environments/slice/`](environments/slice/README.md) | The live deploy slice | ✅ Applied, verified, destroyed |
| [`environments/dev/`](environments/dev/README.md) | Scaled-down dev design | 🔜 Planned |
| [`environments/prod/`](environments/prod/README.md) | Full production design | 🔜 Planned |

## Check the code

Needs Terraform 1.10 or later and no AWS account. Run from this folder:

```bash
terraform fmt -check -recursive
cd environments/slice
terraform init -backend=false
terraform validate
```
