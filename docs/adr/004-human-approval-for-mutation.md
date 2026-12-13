# ADR 004: Human approval required for any mutation

## Decision
Claude may propose an action but cannot authorize or execute it. A deterministic
policy engine classifies every proposal as ALLOW, REQUIRE_APPROVAL, DENY or
MANUAL_ONLY. Mutating actions run only after an authenticated operator approves
the exact action. The approval is bound to the incident and an action hash,
expires, and is single use. A separate executor role revalidates identity,
expiry, hash, target and policy before acting.

## Rationale
Model output is untrusted and can be wrong or manipulated by content in logs or
runbooks. Keeping authorization in application code, outside the model, means a
bad diagnosis or a prompt injection cannot cause a change by itself. In v1 no
automatic mutation is permitted. Terminating instances, editing security
groups, changing IAM and deleting data are denied outright.

## Trade-offs
Remediation is slower because a human must act, and approvals that expire
unused leave the incident open. The approval and executor paths add code that
must be tested for replay, expiry, wrong actor and hash mismatch. Revisit only
if a specific low-risk, reversible action justifies a narrower automatic path,
and then only with its own ADR.
