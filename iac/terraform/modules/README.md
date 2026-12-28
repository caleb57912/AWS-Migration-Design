# Modules

One module per layer of the design. Six are built and used by the [slice](../environments/slice/README.md); three are planned.

[← Back to Terraform](../README.md)

## Built

| Module | Builds |
|---|---|
| `network` | VPC with app, integration, and data subnets across three AZs, a route table per tier with no internet route, a data-tier network ACL, an S3 gateway endpoint, and an optional unrouted internet gateway |
| `security` | KMS key with rotation, log bucket, CloudTrail, GuardDuty (optional), AWS Config with a required-tags rule |
| `compute` | Internal Application Load Balancer, launch template (IMDSv2, encrypted disk), Auto Scaling group across three AZs, and the load balancer and app security groups |
| `database` | Aurora PostgreSQL 16 writer and reader in two AZs, KMS encryption, required TLS, a password held in Secrets Manager, and the database security group |
| `storage` | S3 document bucket with KMS encryption, a policy that refuses uploads that don't name that KMS key, versioning, Object Lock, Intelligent-Tiering, Block Public Access |
| `edge` | AWS WAF, CloudFront distribution, VPC origin, and the rule that lets only CloudFront reach the load balancer |

## Planned

These folders are empty.

| Module | Will build |
|---|---|
| `identity` | IAM roles and instance profiles |
| `imaging` | AWS HealthImaging data store |
| `monitoring` | CloudWatch alarms and SNS topic |
