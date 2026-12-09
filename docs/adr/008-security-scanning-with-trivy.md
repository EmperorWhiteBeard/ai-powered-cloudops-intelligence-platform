# ADR 008: Security scanning of Terraform with Trivy

Status: Proposed

## Context
Much of the Terraform in this repo is AI-assisted, so it gets an automated misconfiguration scan.
`trivy config .` (Trivy 0.77.0) reported 9 findings on the first run.

## Decision
Run `trivy config` locally and, later, in CI. Fix findings that are cheap and support the project's
incident-operations goals. Accept the rest with a written reason in `.trivyignore`.

## Proposed handling
| ID | Severity | Decision | Reason |
|---|---|---|---|
| AWS-0132 | HIGH | Accept | SSE-S3 chosen over a customer managed KMS key for cost (TDD 3.4). |
| AWS-0011 | HIGH | Accept | WAF has a fixed monthly cost; not justified for a private demo (TDD 4.1, ADR 007). |
| AWS-0010 | MEDIUM | Accept | CloudFront logging needs an extra log bucket. Revisit if the site goes public. |
| AWS-0089 | LOW | Accept | S3 server access logging needs an extra log bucket. |
| AWS-0017 | LOW | Accept | Default CloudWatch Logs encryption is sufficient; a CMK adds fixed cost. |
| AWS-0001 | MEDIUM | Fix | API Gateway access logs are cheap and useful for the operations theme. |
| AWS-0066 | LOW | Fix or accept | X-Ray tracing is cheap at this volume; decide with the observability design. |

## Consequences
Accepted findings are visible and justified rather than silently suppressed. Revisit if the
dashboard becomes public or handles real data.
