# Deploy evidence

Eight failure and security tests on the live Terraform slice, plus the teardown.

[← Back to the project README](../README.md)

Screenshots are in [`screenshots/build-log/05-terraform`](../screenshots/build-log/05-terraform) and the write-up is in [build log 05](../00-START-HERE/05-terraform-slice.md).

| Test | Result | Screenshot |
|---|---|---|
| Portal through CloudFront | Loaded; responses rotated across AZs | 05 |
| Load balancer is private | Private DNS only; direct request timed out | 06, 07 |
| Server terminated | Replaced in the same AZ; portal stayed up | 08–11 |
| Database failover | Writer and reader swapped | 12, 13 |
| Request flood | WAF blocked all 400 requests once the rate limit tripped | 14 |
| Threat detection | GuardDuty sample findings and attack sequence | 15, 16 |
| Untagged resource | Flagged by Config | 17–19 |
| Audit trail | CloudTrail recorded the test actions, including a failed attempt | 21, 22 |
| Teardown | 67 resources destroyed | 23 |
