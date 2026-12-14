# ADR 010: Serverless first

## Decision
v1 is built from serverless, pay-per-use services: S3 and CloudFront for the
dashboard, Cognito for operator identity, API Gateway and Lambda for the API and
workflow, EventBridge for routing, CloudWatch for alarms, SNS for notification
and Bedrock for model inference. No compute runs when there is no incident or
user request. The only exception is the temporary EC2 instance used for the CPU
demonstration (ADR 007).

## Rationale
The platform's workload is bursty: a few incidents per day at most, and idle
the rest of the time. Services that bill on use match that pattern and keep
idle cost near zero, which fits the US$140 ceiling and the US$25-40 target.
Serverless also removes patching and capacity work, so the effort goes into the
detect, diagnose, approve and audit loop. It supports the function-per-role IAM
separation in the TDD (section 3.2) and needs no VPC or NAT Gateway (ADR 007).
The inventory run on 2026-12-12 found no EC2 instances, Elastic IPs, NAT
gateways, load balancers, RDS instances, EKS clusters or CloudFront
distributions in ap-south-2 or globally.

## Status
The frontend, Cognito and API were built in the dev stack, which is currently
destroyed on purpose. The orchestrator, collector, alarms, EventBridge routing
and the Bedrock call are not implemented yet (the Bedrock call is blocked, see
the handoff notes).

## Trade-offs
Lambda functions have execution time and concurrency limits, so long-running or
stateful work does not fit. Cold starts add latency. Workflows span several
functions, so idempotency, retries and DLQs (TDD section 2.6) have to be
designed rather than assumed. The design leans on AWS-managed services, which
makes moving to another provider harder. Revisit if a feature needs a
persistent worker or a database, and record the added fixed cost in the cost
model when it does.
