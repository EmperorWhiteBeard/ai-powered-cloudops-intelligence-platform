# ADR 003: Claude invoked through Amazon Bedrock

## Decision
Claude is invoked through the Amazon Bedrock Runtime API from a dedicated
analyzer Lambda. The model ID is a Terraform variable, not a hardcoded value, so
the model can change without code changes. Until Bedrock access works, the
analyzer path is developed and tested against fixtures.

## Rationale
AWS-native integration: IAM-based access with no API keys to store, the same
account, billing and CloudTrail audit trail as the rest of the platform, and a
single IAM permission (InvokeModel/Converse) scoped to the analyzer role.

## Trade-offs
Model access, quotas, pricing and regional availability are account-specific and
change over time. In this account, access has been blocked first by zero quotas
and then by a Marketplace payment error, so Bedrock availability must be
verified early and the analyzer isolated from the rest of the pipeline.
Global inference profiles can route requests outside the home region; the
data-residency choice is recorded separately. Revisit if Bedrock feature or cost
changes make a direct Anthropic API integration a better fit.
