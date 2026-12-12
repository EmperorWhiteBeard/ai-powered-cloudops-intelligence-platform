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
  if [[ -z "$out" || "$out" == "None" ]]; then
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

data_platform_checks() {
  local r
  for r in $REGIONS; do
    section "Data and platform ($r)"
    echo "RDS instances:"
    report aws rds describe-db-instances --region "$r" \
      --query 'DBInstances[].[DBInstanceIdentifier,DBInstanceClass,DBInstanceStatus]' --output text
    echo "EKS clusters:"
    report aws eks list-clusters --region "$r" \
      --query 'clusters[]' --output text
    echo "Log groups (name, retention days, stored bytes; retention None = never expires):"
    report aws logs describe-log-groups --region "$r" \
      --query 'logGroups[].[logGroupName,retentionInDays,storedBytes]' --output text
    echo "CloudWatch metric alarms (name, state):"
    report aws cloudwatch describe-alarms --region "$r" \
      --query 'MetricAlarms[].[AlarmName,StateValue]' --output text
  done
}

global_checks() {
  section "Global"
  echo "CloudFront distributions (id, status, enabled):"
  report aws cloudfront list-distributions --region us-east-1 \
    --query 'DistributionList.Items[].[Id,Status,Enabled]' --output text
}

main() {
  check_account
  section "Regions to inspect"
  echo "$REGIONS"
  compute_network_checks
  data_platform_checks
  global_checks
}

main "$@"
