# prod

Planned: the full production workload, across three AZs with an Aurora PostgreSQL writer and reader. No code is written yet.

[← Back to Terraform](../../README.md)

Outbound traffic will leave through the Network account's inspected egress VPC, so this environment has no NAT gateways of its own. It will be checked with `terraform validate` and scanners, because `plan` needs real accounts to compare against. See [Environments](../../../../docs/design-plan.md#16-environments-) in the design plan.
