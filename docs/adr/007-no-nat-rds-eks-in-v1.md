# ADR 007: No NAT Gateway, RDS, EKS or always-on compute in v1

## Decision
v1 does not use NAT Gateways, RDS, EKS, provisioned OpenSearch, load balancers, an
always-on EC2 fleet or a continuously running container service. EC2 is used
only as a temporary, disposable instance for the CPU demonstration and is
destroyed after the test. scripts/cost_inventory.sh checks for these resources
and lists any that exist; it is read-only and does not fail on findings.
AWS WAF is also excluded: it carries a fixed monthly cost that is not justified
for a private demo.

## Rationale
These services carry fixed hourly or monthly costs that accrue while idle, which
conflicts with the US$140 ceiling and the US$25-40 target. They also add
operational work (patching, upgrades, capacity) that does not serve the goal of
demonstrating the detect, diagnose, approve and audit loop. Serverless
components bill on use, and Lambda functions need no VPC attachment, so no NAT
Gateway is required.

## Trade-offs
Some workloads cannot run on this baseline: anything needing relational queries,
long-running processes or private-subnet egress. Incident storage stays simple
(ADR 002) and is limited by S3 query capabilities. Revisit if a feature needs a
database or a persistent worker, and record the added fixed cost in the cost
model when it does.
