# ADR 006: Single-region baseline in ap-south-2

## Decision
All regional resources are deployed in one region, ap-south-2 (Hyderabad), in a
single account. The region is a Terraform variable, not a hardcoded value.
Multi-region and multi-account deployments are out of scope for v1.

## Rationale
One region keeps cost, IAM and operations simple, and avoids cross-region data
transfer charges. The region already hosts the Identity Center instance, the
Terraform state bucket and the Bedrock quotas for this account.

## Trade-offs
A regional outage takes the platform down, and v1 makes no availability claim
beyond that. Some services are global or tied to us-east-1 (for example
CloudFront), so the baseline is not strictly one region. Model availability
differs by region: ap-south-2 has no Amazon Nova models, and Claude is reached
through a global inference profile that can route requests outside the region.
Revisit if a resilience objective, a data-residency requirement or model
availability justifies a second region.
