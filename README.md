# AI-Powered CloudOps Intelligence Platform (ACIP)

A serverless AWS incident-response platform: it detects operational signals,
collects bounded evidence, asks Claude (via Amazon Bedrock) for an
evidence-grounded diagnosis, validates proposed actions through deterministic
policy, and routes permitted remediation through explicit human approval.

> Claude may recommend an action, but it cannot authorize itself.

**Status:** work in progress. See [docs/progress](docs/progress) for the daily log.

## Planned architecture

CloudWatch alarms -> EventBridge -> Lambda orchestrator -> read-only evidence
collection -> Claude (Bedrock) -> schema validation -> deterministic policy ->
human approval -> narrow remediation -> audit.

Built with Terraform and GitHub Actions (OIDC, no static AWS keys).

## Roadmap

- [ ] Week 1: foundation (state backend, identity, frontend, API skeleton)
- [ ] Week 2: CloudOps pipeline (alarms, EventBridge, evidence collector)
- [ ] Week 3: Claude analysis and guardrails
- [ ] Week 4: dashboard, security review, demos, cost report
- [ ] Week 5 (optional): MCP extension

## Status

Work in progress (Week 1). The dev environment is deliberately torn down between
sessions to avoid cost. Rebuild it with `terraform apply` in
`infrastructure/terraform/environments/dev`.

## License

MIT
