# ADR 009: GitHub OIDC roles for CI

Status: Accepted (not yet implemented)

## Context
CI needs AWS access to run `terraform plan` on pull requests without stored AWS keys (TDD 5.5, 5.6).
GitHub OIDC lets a workflow exchange a short-lived token for a role.

Findings that shape the design (checked 2026-12-12):
- No GitHub OIDC provider exists in the account yet.
- This repo uses GitHub's immutable subject format: `gh api` on the repo's OIDC customization
  endpoint returns `use_immutable_subject: true`, and the `sub` prefix contains the owner ID and
  repository ID. The TDD 5.6 example (`repo:<ORG>/<REPO>:environment:dev`) would not match.
- GitHub documents that the `sub` claim carries `pull_request` for a PR-triggered job with no
  environment, and the environment name only when the job references an environment. A plan job on
  a PR therefore cannot use an `environment:dev` trust condition.
- Terraform state is sensitive (TDD 3.4). With `use_lockfile`, Terraform needs Get, Put and Delete
  on the lock object, so even a plan role needs limited write access to the state bucket.

## Decision
1. Two roles by design, built in phases. A plan role now. An apply role later, when
   `deploy-dev.yml` exists (Week 4) with a protected `dev` environment, reviewer approval and a
   permissions boundary. Nothing in CI can change AWS until then.
2. Plan role trust: the GitHub OIDC provider, audience `sts.amazonaws.com`, and a `sub` condition
   restricted to this repository's `pull_request` subject in the immutable format. The exact string
   is taken from a real token (see Open items), not from the TDD or from documentation examples.
3. Plan role permissions: broad read access so Terraform can refresh resources, read access to
   state, and Put/Delete scoped to the `.tflock` key only. Whether a plan needs Put on the state
   key is tested, not assumed.
4. The roles live in a new persistent `ci-identity` Terraform stack with remote state in the
   existing state bucket under its own key. They do not live in the dev stack (destroyed on
   purpose) or the bootstrap stack (local state, never destroyed). The stack is applied by a human
   with `ACIP-Admin`, never by CI, so CI cannot change its own trust or permissions.
5. GitHub Actions are pinned to full-length commit SHAs with a version comment. Dependabot
   proposes updates with a cooldown. SHAs are taken from the actions' repositories. The existing
   `ci.yml` is retrofitted in a separate commit.

## Consequences
- A pull request can read and plan but cannot mutate AWS. A compromised workflow cannot widen its
  own access.
- The plan role is not harmless: it can read sensitive state. The workflow runs only for pull
  requests from this repository.
- One more stack to maintain, and the apply role still needs its own design and permissions
  boundary in Week 4.
- This deviates from the TDD 5.6 trust-policy shape because of the subject-format findings above.

## Open items
- Print the real `sub` claim from a throwaway PR workflow and use it in the trust policy.
- Choose the read policy for the plan role and review what it exposes.
- Confirm that workflows triggered from forks cannot obtain tokens (unverified).
