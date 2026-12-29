# Infrastructure as code

The design as code. A Terraform slice is built and was deployed; the CloudFormation and CDK comparison versions are planned.

[← Back to the project README](../README.md)

| Folder | Tool | Scope | Status |
|---|---|---|---|
| [`terraform/`](terraform/README.md) | Terraform | State bucket, 6 modules, and the slice environment | ✅ Slice deployed, tested, destroyed |
| [`cloudformation/`](cloudformation/README.md) | AWS CloudFormation | Network layer | 🔜 Planned |
| [`cdk/`](cdk/README.md) | AWS CDK | Network layer | 🔜 Planned |

The plan is to build the network layer the same way in all three, so they can be compared side by side.
