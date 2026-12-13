# ADR 002: S3 as the incident ledger in v1

## Decision
Incident records and append-only incident events are stored as JSON objects in a
private, versioned S3 bucket, written by a separate writer role. There is no
database in v1.

## Rationale
Lowest complexity and no idle cost, which fits the serverless-first approach and
the US$140 ceiling. Versioning keeps prior states of each record, and CloudTrail
plus the incident events give the audit trail.

## Trade-offs
S3 versioning is not WORM immutability; Object Lock would need deliberate
retention configuration. S3 has no query or atomic update support, so listing
and filtering happen in application code. Revisit if query or update needs
grow (for example, many concurrent approvals per incident).
