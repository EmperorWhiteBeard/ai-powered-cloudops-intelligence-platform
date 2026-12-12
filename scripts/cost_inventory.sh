#!/usr/bin/env bash
# Read-only inventory of AWS resources that can cost money while idle.
# Makes no changes. The expected account ID comes from the environment so it
# never lives in the repo.
set -euo pipefail

: "${ACIP_EXPECTED_ACCOUNT_ID:?Set ACIP_EXPECTED_ACCOUNT_ID before running}"
REGIONS="${ACIP_REGIONS:-ap-south-2}"
export AWS_PAGER=""

section() {
  printf '\n== %s ==\n' "$1"
}

check_account() {
  local actual
  actual="$(aws sts get-caller-identity --query Account --output text)"
  if [[ "$actual" != "$ACIP_EXPECTED_ACCOUNT_ID" ]]; then
    echo "ABORT: authenticated account does not match ACIP_EXPECTED_ACCOUNT_ID." >&2
    exit 1
  fi
  echo "Account check passed."
}

main() {
  check_account
  section "Regions to inspect"
  echo "$REGIONS"
}

main "$@"
