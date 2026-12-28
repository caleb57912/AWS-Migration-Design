# Diagrams

The architecture in three views, drawn in draw.io and exported as PNG and SVG.

[← Back to the project README](../README.md)

| View | What it shows | Exports |
|---|---|---|
| 1 · Production workload | Request flows, private tiers, and three Availability Zones in us-west-2 | [PNG](1-prod-workload.png) · [SVG](1-prod-workload.svg) |
| 2 · Accounts and network | Eight-account landing zone, network hub, and the defense-in-depth path | [PNG](2-org-network.png) · [SVG](2-org-network.svg) |
| 3 · Disaster recovery | Pilot light in us-east-1 and the failover runbook | [PNG](3-dr.png) · [SVG](3-dr.svg) |

| Source file | What it is |
|---|---|
| [`architecture.drawio`](architecture.drawio) | Current source, one page per view |
| [`architecture.manual-start.drawio`](architecture.manual-start.drawio) | My earlier starting point, kept for reference |

Edit `architecture.drawio`, then re-export the PNG and SVG files so they never drift apart.

These diagrams show the full design. Only [part of it](../iac/terraform/README.md) is built.
