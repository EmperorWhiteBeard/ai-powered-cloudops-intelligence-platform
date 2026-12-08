# ADR 001: Terraform remote state in S3 with native locking

## Decision
Remote state lives in a versioned, SSE-S3 encrypted, private S3 bucket created by a
separate `bootstrap` stack. Locking uses S3 native lockfiles (`use_lockfile`), so no
DynamoDB table is needed.

## Rationale
No fixed cost, fewer moving parts, state is recoverable through versioning,
TLS-only bucket policy, old versions expire after 90 days.

## Trade-offs
The bootstrap stack's own state is local (gitignored) and must be backed up.
The bucket has `prevent_destroy`. Revisit if multiple environments or
team members need stricter state isolation.
