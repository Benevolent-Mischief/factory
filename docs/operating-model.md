# Operating model

## Human-coordinated handoffs

Work proceeds through ordinary GitHub Issues, pull requests, and Actions. A human coordinator assigns role contracts and carries context between them; no custom orchestrator is implied. Each handoff names the current revision or issue, the requested output, decisions already made, unresolved questions, and evidence expected.

## Delivery stages

1. **Intake:** Product Analyst frames the problem, users, outcome, and acceptance criteria. Escalate missing authority or conflicting goals.
2. **Design before implementation:** For every user-facing change, Product Analyst, UX Designer, and Software Architect collaborate first. Record agreed requirements, flows, accessibility considerations, and architecture. Do not start implementation until this handoff is clear.
3. **Implementation:** Engineering Agent changes only the authorized scope and reports files, trade-offs, and tests.
4. **Assurance:** Quality Engineer evaluates acceptance criteria and regression risk. Security Engineer reviews relevant threat and data-handling concerns. Code Reviewer independently reviews the actual diff.
5. **Interface review:** UX Designer inspects the actual implemented interface against the agreed design, including relevant accessibility and responsive behavior, before delivery.
6. **Evidence and decision:** The PR records exact revision, commands and outcomes, links to review evidence, limitations, and missing checks or approvals. A human makes the merge decision under existing repository protections.

## Evidence discipline

Evidence must be reproducible and revision-specific. Distinguish “not run,” “not available,” “failed,” and “passed.” A passing local check does not imply a GitHub workflow passed; a completed workflow does not imply independent review or human approval. Never invent approvals, reviewer identities, account mappings, or policy status.

## Stop and escalate

Stop when a request exceeds authorized scope, authority is unclear, the change requires new spending or services, security risk is unresolved, a required role or approval is unavailable, or a required integration cannot be verified. Ask maintainers for direction; do not make irreversible changes or broaden scope to work around the gap.
