# 05 · Terraform and the live slice

**Phase:** 2 · Build
**Result:** ✅ The core of the design written as Terraform modules, a production-shaped slice deployed to us-west-2, eight failure and security tests passed, and all 67 resources destroyed. Full record: [deep dive](deep-dives/05-terraform-slice.md)

## What I built

- `bootstrap/`: encrypted, versioned S3 bucket for remote state and budget alerts at $10 and $20
- Six modules: `network`, `security`, `storage`, `compute`, `database`, `edge`, plus the slice environment that wires them together
- A private 3-AZ workload VPC with app, integration, and data tiers and no route to the internet
- CloudFront and WAF in front of an internal ALB, an Auto Scaling group across three AZs, Aurora PostgreSQL with a writer and reader, a KMS-encrypted document bucket with Object Lock, and CloudTrail, GuardDuty, and Config
- IAM Identity Center sign-in for the CLI, so the build didn't need access keys

## Tests

| Test | Result |
|---|---|
| Patient path | Portal loaded through CloudFront; responses rotated across AZs |
| Direct access to the load balancer | DNS returned private addresses only; request timed out |
| Terminated a server | Auto Scaling replaced it in the same AZ; portal stayed up |
| Forced database failover | Writer and reader swapped in under a minute |
| Flooded the portal | WAF blocked all 400 requests once the rate limit tripped |
| Threat detection | GuardDuty sample findings, including a linked attack sequence |
| Hand-made untagged resource | Config flagged it within minutes |
| Audit trail | CloudTrail recorded every action, including a failed attempt |

## Issues

| Issue | Cause | Fix |
|---|---|---|
| CLI signed in as an old IAM user | A new terminal had no `AWS_PROFILE`, so the default profile's access keys were used | Set `AWS_PROFILE` in every session; flagged the old keys for removal |
| Console rejected the Identity Center user | Used the IAM user sign-in page | Signed in through the access portal URL |
| CloudFront returned 504 | The ALB allowed the VPC range, which didn't match CloudFront's traffic | Allowed CloudFront's VPC origin security group instead, in the edge module |
| VPC origin needed an internet gateway | CloudFront VPC origins require one on the VPC | Attached a gateway with no routes; changed the design wording from "no internet gateway" to "no route to the internet" |
| GuardDuty turned off mid-build | A later apply omitted `enable_guardduty=true` | Re-enabled, then removed the hand-made detector after destroy |
| Slice ran about 10 days instead of hours | I stepped away before destroying it | Estimated $40–50 against a $20 budget; budget alerts fired but alerts don't stop spending |

## Decisions

| Decision | Why |
|---|---|
| Slice first, written as reusable modules | Real results early, and the same modules can build Prod and Dev later |
| Remote state with native S3 locking | State holds sensitive values and two applies must never run at once |
| Random suffix on the state bucket name | The name can be committed without exposing the account number |
| SSE-S3 on log and state buckets, KMS on PHI | Customer managed keys where the data class requires them |
| `force_destroy` on slice buckets | The slice must tear down cleanly; Log Archive uses compliance-mode Object Lock instead |
| Smallest instance sizes (t3.micro, db.t4g.medium) | Same architecture, a fraction of the cost |

## What I learned

- A timeout means something dropped the traffic; a refusal means nothing was listening
- Attached and routed are different things; the route table decides what can reach the internet
- Provider `default_tags` don't reach instances an Auto Scaling group launches
- NACLs need rules for return traffic because they're stateless
- Hand-made changes are drift, and the next apply will undo them
- Budgets alert; only `destroy` stops the bill

## Skills

Terraform modules · Remote state and locking · IAM Identity Center · VPC design · CloudFront VPC origins · AWS WAF · Auto Scaling · Aurora failover · KMS · S3 Object Lock · CloudTrail · GuardDuty · AWS Config · Troubleshooting
