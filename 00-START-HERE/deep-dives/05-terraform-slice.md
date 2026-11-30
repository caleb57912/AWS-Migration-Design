# Deep dive 05 · Terraform and the live slice

Full record of building, testing, and destroying the slice. Code lives in [`iac/terraform`](../../iac/terraform).

## Layout

| Path | Builds |
|---|---|
| `bootstrap/` | State bucket (versioned, encrypted, TLS-only, `prevent_destroy`) and the monthly budget |
| `modules/network` | VPC, 9 subnets, a route table per tier, data-tier NACL, S3 gateway endpoint, optional unrouted internet gateway |
| `modules/security` | KMS key with rotation, log bucket, CloudTrail, GuardDuty (toggle), Config recorder and required-tags rule |
| `modules/storage` | Document bucket: KMS default, encryption-enforcing policy, versioning, Object Lock, Intelligent-Tiering |
| `modules/compute` | Internal ALB, launch template (IMDSv2, encrypted disk), Auto Scaling group across three AZs |
| `modules/database` | Aurora PostgreSQL 16 writer and reader, TLS forced, Secrets Manager password |
| `modules/edge` | WAF in us-east-1, CloudFront VPC origin, distribution, ALB rule for CloudFront's security group |
| `environments/slice` | Wires the modules together; state in S3 at `slice/terraform.tfstate` |

## Commands

```bash
aws sso login --profile bayou
export AWS_PROFILE=bayou
cd iac/terraform/environments/slice
terraform init
terraform plan -var="enable_guardduty=true" -out=slice.tfplan
terraform apply slice.tfplan
terraform destroy
```

## Test commands

```bash
nslookup <internal ALB DNS name>
curl -m 5 http://<internal ALB DNS name>
aws autoscaling describe-auto-scaling-groups --auto-scaling-group-names bayou-slice-app --query "AutoScalingGroups[0].Instances[].[InstanceId,AvailabilityZone,HealthStatus]" --output table
aws ec2 terminate-instances --instance-ids <instance ID>
aws rds failover-db-cluster --db-cluster-identifier bayou-slice-ehr
for i in $(seq 1 400); do curl -s -o /dev/null -w "%{http_code}\n" <portal URL>; done | sort | uniq -c
aws guardduty create-sample-findings --detector-id <detector ID>
aws ec2 create-security-group --group-name untagged-test --description "hand-made test" --vpc-id <VPC ID>
```

## Evidence

All screenshots are in [`screenshots/build-log/05-terraform`](../../screenshots/build-log/05-terraform), with the account number redacted.

| # | Shows |
|---|---|
| 01–04 | CloudFront 504 and the diagnosis: healthy targets, deployed VPC origin, CloudFront's network interfaces |
| 05 | Portal served through CloudFront |
| 06–07 | Load balancer resolves to private addresses; direct request times out |
| 08–11 | Instance terminated, replacement launched, three healthy again |
| 12–13 | Aurora writer and reader before and after failover |
| 14 | WAF: 400 allowed, then 400 blocked |
| 15–16 | GuardDuty sample findings and a linked attack sequence |
| 17–20 | Config noncompliant resources identified; test group deleted |
| 21–22 | CloudTrail write events and the terminate record |
| 23 | Destroy complete, GuardDuty detector removed |

## The 504

| Check | Result | Meaning |
|---|---|---|
| Target health | All healthy | Servers and app fine |
| VPC origin status | Deployed | CloudFront side fine |
| Network interfaces | CloudFront ENIs in the app subnets with their own security group | Traffic source is that group |
| Fix | Allowed `CloudFront-VPCOrigins-Service-SG` into the ALB on port 80 | Portal loaded |

The rule lives in the edge module because AWS creates CloudFront's security group only after the VPC origin exists.
