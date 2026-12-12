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

# Run a read-only command; print "none" if empty, print the error if it fails.
report() {
  local out
  if ! out="$("$@" 2>&1)"; then
    echo "  ERROR: $1 $2 $3 failed"
    echo "$out" | sed 's/^/  /'
    return 0
  fi
  if [[ -z "$out" ]]; then
    echo "  none"
  else
    echo "$out" | sed 's/^/  /'
  fi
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

compute_network_checks() {
  local r
  for r in $REGIONS; do
    section "Compute and network ($r)"
    echo "EC2 instances (pending/running/stopping/stopped):"
    report aws ec2 describe-instances --region "$r" \
      --filters Name=instance-state-name,Values=pending,running,stopping,stopped \
      --query 'Reservations[].Instances[].[InstanceId,InstanceType,State.Name]' --output text
    echo "Elastic IPs (AssociationId None = unattached):"
    report aws ec2 describe-addresses --region "$r" \
      --query 'Addresses[].[PublicIp,AssociationId]' --output text
    echo "NAT gateways (pending/available):"
    report aws ec2 describe-nat-gateways --region "$r" \
      --filter Name=state,Values=pending,available \
      --query 'NatGateways[].[NatGatewayId,State]' --output text
    echo "Load balancers (ALB/NLB/GWLB):"
    report aws elbv2 describe-load-balancers --region "$r" \
      --query 'LoadBalancers[].[LoadBalancerName,Type]' --output text
  done
}

main() {
  check_account
  section "Regions to inspect"
  echo "$REGIONS"
  compute_network_checks
}

main "$@"
