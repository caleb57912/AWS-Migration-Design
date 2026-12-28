# slice

The live deploy slice: six modules wired together in us-west-2. Applied, tested, screenshotted, then destroyed.

[← Back to Terraform](../../README.md)

- **Results:** [deploy evidence](../../../../deploy-evidence/README.md)
- **Commands and troubleshooting:** [deep dive 05](../../../../00-START-HERE/deep-dives/05-terraform-slice.md)
- **State:** the backend in `versions.tf` names my state bucket. To deploy your own copy, run [`bootstrap/`](../../bootstrap/README.md) and use your bucket's name.
- **GuardDuty:** off by default. Pass `-var="enable_guardduty=true"` on every apply, or a later apply turns it off again.
- **Cost:** budget alerts fire at $10 and $20, but they don't stop spending. My run lasted about 10 days and cost an estimated $40-50.
