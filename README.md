<div align="center">

# ☁️ AWS Migration Design

**A HIPAA-aligned AWS security architecture for an 8-clinic healthcare network, with a Terraform slice that was deployed, failure-tested, and destroyed.**

<img src="https://img.shields.io/badge/Status-Slice_Tested-2E7D32?style=for-the-badge" alt="Status: slice tested">
<img src="https://img.shields.io/badge/Cloud-AWS-232F3E?style=for-the-badge&logo=amazonwebservices&logoColor=white" alt="Cloud: AWS">
<img src="https://img.shields.io/badge/IaC-Terraform-7B42BC?style=for-the-badge&logo=terraform&logoColor=white" alt="Infrastructure as code: Terraform">
<img src="https://img.shields.io/badge/Focus-Cloud_Security-0A7E8C?style=for-the-badge" alt="Focus: cloud security">

</div>

---

> ### 📖 Start here: [**00-START-HERE →**](00-START-HERE/README.md)
> The project in 60 seconds, a reading order, and the build log with every decision, issue, and fix.
> Short on time? Read the [final report](docs/final-report.md) or the [test results](deploy-evidence/README.md).

## 🎯 What it does

This project designs a move from on-premises servers to AWS for **Bayou Clinic Partners**, a fictional network of 8 outpatient clinics and about 400 staff. It started as my final project for INTE 3600. I went past the conceptual design and deployed part of it to test the security and failover claims.

- **Keeps patient data off the internet:** no subnet that holds protected health information (PHI) has a route to the internet, and the load balancer has no public address
- **Limits the blast radius:** eight AWS accounts, with logs stored where workload admins can't delete them
- **Survives failures:** three Availability Zones, plus a pilot light in a second region designed to restore the EHR within 4 hours with about 1 minute of data loss
- **Tests the design:** a 67-resource slice passed [8 failure and security tests](#-test-results) in a live AWS account
- **Explains the choices:** [13 decision records](docs/adr/README.md) compare each major choice with its alternatives
- **Prices the protection:** about [$6,645 a month](docs/cost/README.md) for the full design, 39% of it for security and compliance

### What is built and what is design only

| Part | Status |
|---|---|
| Architecture, cost estimate, diagrams, 13 ADRs, final report | ✅ Done |
| Terraform state bucket, budget alerts, and 6 modules: network, security, compute, database, storage, edge | ✅ Built |
| Slice environment in us-west-2 | ✅ Deployed, tested, destroyed |
| Landing zone, Transit Gateway, Network Firewall, clinic links, Verified Access, HealthImaging, interface engine, DR region | 📐 Designed, not coded |
| Terraform `identity`, `imaging`, and `monitoring` modules; `dev` and `prod` environments | 🔜 Planned |
| CloudFormation and CDK versions of the network layer; Checkov, TFLint, and GitHub Actions | 🔜 Planned |

## 🛡️ Security architecture

| Risk | Control in the design | In the tested slice? |
|---|---|---|
| Attack on the patient portal | CloudFront and AWS WAF in front of a private load balancer, reached through a VPC origin | ✅ Managed rules and a rate limit; Bot Control is design only |
| Lateral movement to the database | App, integration, and data tiers; security groups that reference each other; a network ACL around the data tier | ✅ |
| PHI sent to an attacker's server | No internet route from workload subnets; outbound traffic only through a Network Firewall domain allow-list | ✅ No route · 📐 Firewall |
| Stolen data or disks | Customer managed KMS keys on PHI, TLS-only database connections, encrypted disks by default | ✅ |
| Deleted or altered records | S3 versioning and Object Lock; Vault Lock on backups | ✅ Versioning, Object Lock enabled · 📐 Vault Lock |
| Stolen credentials | Entra ID single sign-on with MFA, just-in-time admin access, Verified Access for remote staff | 📐 |
| Server metadata theft through SSRF | IMDSv2 required on every instance | ✅ |
| Activity nobody notices | CloudTrail, GuardDuty, and AWS Config; Security Hub, Security Lake, and a 24/7 MDR provider | ✅ First three · 📐 Rest |
| Unlabeled data | Data classification tags: blocked at creation by policy, then checked by AWS Config | ✅ Config check · 📐 Policy block |

![Eight-account landing zone, network hub, and the four controls a phished clinic workstation would have to get past](diagrams/2-org-network.png)
*Accounts, network hub, and the defense-in-depth path from a phished clinic workstation to patient data.*

The [Shared Responsibility Model](docs/final-report.md#11-shared-responsibility-model) section maps who secures what, including the EHR vendor and the MDR provider.

## 🧪 Test results

I broke the live slice on purpose and recorded what happened. Full table: [deploy evidence](deploy-evidence/README.md).

| Test | Result |
|---|---|
| Patient path | The portal loaded through CloudFront, and responses rotated across AZs |
| Direct access to the load balancer | DNS returned private addresses only, and the request timed out |
| Terminated a server | Auto Scaling replaced it in the same AZ, and the portal stayed up |
| Forced a database failover | The Aurora writer and reader swapped in under a minute |
| Flooded the portal | The first 400 requests passed; once the rate limit tripped, WAF blocked all of the next 400 |
| Threat detection | GuardDuty raised its built-in sample findings, including a linked attack sequence |
| Created an untagged resource by hand | AWS Config flagged it within minutes |
| Audit trail | CloudTrail showed the test actions, including a failed attempt |

The first deploy returned a 504. I traced it to the load balancer's security group, which didn't match the traffic coming from CloudFront's VPC origin. The diagnosis and fix are in the [deep dive](00-START-HERE/deep-dives/05-terraform-slice.md#the-504).

## 📸 Screenshots

![Demo patient portal page served from a private subnet through CloudFront and AWS WAF](screenshots/build-log/05-terraform/05-portal-through-cloudfront.png)
*The demo portal, served from a private subnet through CloudFront and WAF.*

![AWS Config showing three noncompliant resources for the required-tags rule](screenshots/build-log/05-terraform/17-config-rule-noncompliant.png)
*AWS Config catching untagged resources: my test security group and two that AWS created.*

![GuardDuty sample attack sequence for compromised credentials, mapped to MITRE ATT&CK tactics](screenshots/build-log/05-terraform/16-guardduty-attack-sequence.png)
*A GuardDuty sample finding, generated to confirm detection was on. It is not a real attack.*

## 🏗️ Architecture

### The scenario

| Today (on-premises) | Problem |
|---|---|
| EHR and patient portal on a single server in the main clinic | One hardware failure takes every clinic offline |
| Documents on a local file server | Storage is running out and backups are manual |
| X-ray and ultrasound images on an aging on-prem PACS | Images are stuck at one site with no off-site copy |
| Clinics connect to the flagship clinic over the WAN | The flagship site is a single point of failure for all eight clinics |
| Patching and audits handled by a small IT team | Compliance evidence is slow to produce |

### Target design

![Production workload in us-west-2: patients enter through WAF and CloudFront, clinics through Transit Gateway and Network Firewall, into three private tiers across three Availability Zones](diagrams/1-prod-workload.png)
*Production workload across three Availability Zones. More views, including disaster recovery, are in [`diagrams/`](diagrams/README.md).*

```
Patient        → Route 53 → CloudFront + WAF → private ALB → EHR portal (EC2) → Aurora / S3
Remote staff   → Verified Access → private ALB → EHR (EC2) → Aurora
Clinic staff   → Direct Connect or VPN → Transit Gateway → Network Firewall → EHR
Imaging device → Clinic DICOM router → Direct Connect or VPN → AWS HealthImaging → Web viewer
```

<details>
<summary><b>Every component and its role in the full design</b></summary>

| Tier | Services | Role |
|---|---|---|
| **Governance** | AWS Control Tower, Organizations, SCPs, tag policies, AWS Artifact | Eight-account landing zone; region and tagging guardrails; data classification enforced at creation; the HIPAA BAA |
| **Edge** | Route 53, CloudFront (VPC origins), AWS WAF, Shield Standard | DNS failover, caching, and attack filtering; the load balancer has no public address |
| **Remote access** | AWS Verified Access, IAM Identity Center | Zero-trust access to the EHR for remote staff, checked per request |
| **Network** | Transit Gateway, VPC IPAM, Network Firewall, centralized egress and endpoints | One inspected hub for clinic, inter-VPC, and outbound traffic |
| **Clinic connectivity** | Direct Connect + VPN at the flagship clinic, Site-to-Site VPN at the rest | Encrypted links sized to each clinic's imaging volume |
| **App** | Private Application Load Balancer, EC2 Auto Scaling | The vendor EHR and its patient portal and radiology module across three AZs |
| **Integration** | HL7 interface engine on EC2 | Routes clinical messages; fenced off in its own tier |
| **Data** | Amazon Aurora PostgreSQL | Patient records with a writer and reader in separate AZs, storage across three AZs, KMS encryption, query auditing, and immutable backups |
| **Imaging** | AWS HealthImaging, clinic DICOM routers, OHIF viewer | Managed DICOM store; routers cache at each clinic, upload over encrypted DICOMweb, and keep a replicated S3 archive copy |
| **Storage** | Amazon S3 | Documents: encrypted, versioned, retention-locked, aged to cheaper tiers |
| **Identity** | Microsoft Entra ID, IAM Identity Center, IAM roles, ABAC | One staff identity with MFA, just-in-time admin access, no long-lived keys, tag-based access to PHI |
| **Security & monitoring** | CloudTrail, GuardDuty, Security Hub, AWS Config, Inspector, Macie, CloudWatch | Audit trail, threat detection, compliance checks, vulnerability scans, PHI discovery, alarms |
| **Resilience** | Aurora Global Database, AWS Backup with Vault Lock, S3 replication | Pilot light DR in us-east-1: EHR back in 4 hours with about a minute of data loss |
| **Migration** | AWS Application Migration Service, AWS DMS, AWS DataSync | Moves the app servers, database, file shares, and imaging archive |

</details>

The reason behind every choice is in the [design plan](docs/design-plan.md).

## 🚀 Quick start

Check the code without an AWS account. You need Terraform 1.10 or later.

```bash
git clone https://github.com/caleb57912/AWS-Migration-Design.git
cd AWS-Migration-Design
terraform fmt -check -recursive iac/terraform
cd iac/terraform/environments/slice
terraform init -backend=false
terraform validate
```

Deploying costs money. It needs your own AWS credentials, a state bucket created by [`bootstrap/`](iac/terraform/bootstrap/README.md), and that bucket's name in the slice's `versions.tf`. The commands I used are in the [deep dive](00-START-HERE/deep-dives/05-terraform-slice.md#commands). Run `terraform destroy` when you finish: budget alerts don't stop spending.

## 🔒 Security notes

- **Fictional data only:** Bayou Clinic Partners isn't real, and no patient data is used anywhere.
- **Aligned, not certified:** the design maps to HIPAA requirements. It hasn't been audited.
- **Secrets:** `.gitignore` excludes Terraform state and variable files. The database password is generated and held in Secrets Manager.
- **Slice shortcuts:** traffic from CloudFront to the private load balancer and app is plain HTTP inside AWS; the full design uses HTTPS. The slice also turns off database deletion protection, keeps backups for 1 day, and lets its buckets be emptied, so that `destroy` works cleanly.
- **Object Lock:** the slice's document bucket has it enabled with no default retention period.
- **Cost lesson:** I left the slice running for about 10 days, so it cost an estimated $40-50 against a $20 budget.

## 🧰 Tech stack

| Tool | Purpose |
|---|---|
| Terraform | State bucket, 6 modules, and the deployed slice |
| CloudFront, AWS WAF, internal ALB | Public entry point with a private origin |
| EC2 Auto Scaling, Aurora PostgreSQL | Self-healing app tier and database failover |
| KMS, Secrets Manager, S3 Object Lock | Encryption, credentials, and record protection |
| CloudTrail, GuardDuty, AWS Config | Audit trail, threat detection, and tag checks |
| IAM Identity Center | Short-term credentials for the command line |
| AWS Budgets | Spending alerts at $10 and $20 |
| AWS Pricing Calculator | [Cost estimate](docs/cost/README.md) |
| draw.io | [Architecture diagrams](diagrams/README.md) |

## 🧭 Roadmap

- [x] Phase 1 · Design: requirements, design plan, cost estimate, ADRs
- [x] Phase 2 · Diagram: production, accounts and network, disaster recovery
- [ ] Phase 3 · IaC: slice modules done; remaining modules, `dev` and `prod`, CloudFormation, CDK, and scanning still to come
- [x] Phase 4 · Deploy: slice deployed, tested, destroyed
- [ ] Phase 5 · Present: slide deck and recorded briefing

## 📁 Repository map

| Folder | What's inside |
|---|---|
| [`00-START-HERE/`](00-START-HERE/README.md) | Overview, reading order, and the step-by-step build log |
| [`docs/final-report.md`](docs/final-report.md) | The full recommendation in one document |
| [`docs/design-plan.md`](docs/design-plan.md) | Every design choice and the reason behind it |
| [`docs/healthcare-data-primer.md`](docs/healthcare-data-primer.md) | How HL7, DICOM, and PACS data moves through a clinic visit |
| [`docs/adr/`](docs/adr/README.md) | 13 architecture decision records |
| [`docs/cost/`](docs/cost/README.md) | Pricing Calculator estimate and optimization options |
| [`diagrams/`](diagrams/README.md) | draw.io source and exported images |
| [`iac/`](iac/README.md) | Terraform code, plus placeholders for CloudFormation and CDK |
| [`deploy-evidence/`](deploy-evidence/README.md) | Test results from the live deploy |
| [`screenshots/`](screenshots/README.md) | Evidence for the build log |
| [`scripts/`](scripts/README.md) | Planned helper scripts; none written yet |
| [`presentation/`](presentation/README.md) | Planned slide deck and briefing |

## 🔗 Related work

| Repo | Focus |
|---|---|
| [SOC-Homelab](https://github.com/caleb57912/SOC-Homelab) | Detect and respond: a SOC segment defending a real home network |
| [Threat-Triages](https://github.com/caleb57912/Threat-Triages) | Real EDR, email and sign-in alert triages, sanitized, with runbooks |
| [AI-Tools](https://github.com/caleb57912/AI-Tools) | Free, offline Windows tools for password hygiene and medical scans |
| [Coding-Projects](https://github.com/caleb57912/Coding-Projects) | Python security tooling, built from real tasks |

---

<div align="center">

**Caleb Santora** · Security+ · CySA+ · SecurityX · Associate of ISC2

[GitHub Profile](https://github.com/caleb57912)

</div>
