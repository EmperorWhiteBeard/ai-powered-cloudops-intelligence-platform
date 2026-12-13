# ADR 005: Read-only, typed tools for the model

## Decision
The model can only request a small set of typed, read-only operations:
get_alarm_history, query_metric and search_log_events. Each has a fixed schema,
allow-listed targets (for example, named log groups) and bounded results.
propose_remediation records a proposal and changes nothing in AWS. The model is
never given a generic AWS SDK, a shell, or any way to run its own commands. The
tool loop is limited to 2-3 turns. Evidence collection runs under a read-only
role, and execution is a separate role (ADR 004).

## Rationale
Separating reasoning from execution authority limits the damage from a wrong
diagnosis or a prompt injection. A tool call is only a request, and the
application validates the tool name, arguments, target and limits before
anything touches AWS. Bounded results and turns also keep token use and cost
predictable.

## Trade-offs
The model cannot investigate beyond the tools provided, so some incidents end
with evidence gaps and a manual-review outcome. Each new tool needs a schema,
validation, an IAM review and tests. Revisit when adding tools, including the
Week 5 MCP server, which must keep the same read-only boundary.
