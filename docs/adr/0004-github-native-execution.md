# ADR 0004: GitHub-native execution baseline

- Status: Proposed
- Decision owners: repository maintainers

## Context

Issue [#16](https://github.com/Benevolent-Mischief/factory/issues/16), child
work for [issue #10](https://github.com/Benevolent-Mischief/factory/issues/10),
asks for a GitHub-only operating and security baseline. This ADR proposes how
humans delegate through GitHub Issues, use GitHub Copilot cloud agent for
execution, and deliver through pull requests, reviews, Actions and repository
protections. It does not verify or change settings, approve an execution
environment, or accept residual risk. Issue #10 remains open for operational
validation and a separate maintainer decision in 10B.

This adds to, and does not replace, the decisions in ADRs
[0001](0001-human-coordinated-github-workflow.md),
[0002](0002-least-privilege-validation.md), or
[0003](0003-hybrid-team-execution.md). ADR 0001 keeps human coordination and
defers cross-repository workflows; ADR 0002 keeps bounded, read-only,
secret-free validation; ADR 0003 remains a proposed hybrid team model.

## Decision

1. **Prefer adequate GitHub-native capabilities.** Use GitHub Issues for
   human-owned authority, scope, decisions and handoffs; Copilot cloud agent
   for any separately authorized execution; and pull requests, reviews,
   Actions and existing protections for delivery. Do not add an orchestrator
   or an external integration by default. A gap is not authority to expand:
   record evidence of the gap, expected benefit and risks, then obtain an
   explicit maintainer decision before adding scope, tools, services or cost.
2. **Keep this operating path human-coordinated.** The coordinator records the
   authorized repository, data and task scope, acceptance criteria, applicable
   roles, decisions, open questions and stop conditions in an issue. A human
   selects work and passes each role its versioned contract, relevant context,
   exact revision and requested output. The implementation proposal and
   revision-specific evidence live in a PR. Reviews and deterministic checks
   remain visible there. A human maintainer approves and merges under existing
   protections.
3. **Limit the proposed execution surface.** The candidate surface is a
   GitHub-hosted cloud sandbox for one authorized repository, selected from
   GitHub for the task. Local VS Code and local Copilot CLI execution are
   outside this proposal. Copilot sessions on GitHub Actions, self-hosted or
   custom environments, private networking, MCP servers, plugins, custom
   orchestration, unattended automations, cross-repository work and new paid
   services are deferred, not implicitly permitted. GitHub documents that a
   cloud session can contain multiple repositories and retain a snapshot for
   resumption; the one-repository boundary is therefore a process requirement
   until maintainers verify an enforceable configuration.
4. **Make eligibility conditional, not assumed.** No ordinary agent task is
   eligible from this proposal alone. Issue #10 must first establish the
   actual target configuration, safe containment, relevant positive and
   negative permission evidence, required review and branch controls, plan and
   cost, and an explicit maintainer decision on residual risk. Until then,
   affected execution remains blocked. The existing synthetic evaluation
   requires separate human-approved criteria and independently verified outer
   containment; this ADR does not authorize or conduct that evaluation.
5. **Do not confuse instructions with controls.** Role contracts, prompts,
   tool lists and separation of sessions are not proof of filesystem, shell,
   network, credential, repository or session isolation. A shell can modify
   files regardless of whether a role is instructed not to edit. A PR merge
   gate cannot prevent disclosure of repository or issue data during
   execution. Keep sensitive data, personal data, real credentials and
   production access out of candidate workloads unless a later, separately
   authorized decision establishes adequate controls.

## Preserved hybrid team principles

Keep all eight principles in ADR 0003:

1. **Persistent professional identity:** stable identifiers and versioned
   contracts identify contributions, not persistent people, memory or
   execution; handoffs carry the needed context.
2. **Model independence:** responsibilities belong to role contracts;
   record an actual model only when observable and do not assume routing.
3. **Dynamic team composition:** a human selects compatible role
   contributions and sessions for each task.
4. **Independent review:** implementation and review use separate assessment
   contexts; role switching is not independent review and human approval
   remains necessary.
5. **Enforced permissions:** prompts and session separation do not establish
   least privilege; verify actual controls and stop if required controls are
   unknown.
6. **Measurable value:** define expected benefit and measure results and
   consumption without omitting mandatory checks to save cost.
7. **Human accountability:** people retain authority, escalation, approval
   and merge decisions.
8. **Evidence-based capability:** tie claims to the exact revision, role,
   configuration, criteria and observed evidence; do not generalize from one
   run.

The new platform-native principle is additional: **use a GitHub capability
first when evidence shows it adequately meets the requirement.** If it does
not, document the unmet requirement, evidence, benefit, risk, cost and
alternatives; both maintainers must explicitly decide before expanding a
sensitive policy, workflow, permission or distribution boundary.

## Decisions for 10B and protection trade-offs

This ADR proposes no protection reduction and records no maintainer decision.
10B must explicitly decide:

- Whether the GitHub-hosted cloud sandbox and effective single-repository
  session boundary meet the current containment requirements.
- Whether GitHub's default firewall and recommended dependency allowlist may
  replace the existing stricter requirement to disable tool network access
  except for an approved local synthetic sink. This would be a **reduction in
  protection**: allowed destinations, process coverage and bypass limitations
  leave residual exfiltration risk. The alternative is to keep agent execution
  blocked until an adequately verified no-egress or equivalent containment
  is available. No sensitive or production workload is eligible under either
  option without a separate decision.
- Which Copilot plan, cloud-agent policy, review settings and compute or AI
  usage budgets apply, and whether use incurs cost. No plan, budget or paid
  feature is assumed.
- Whether any tool, Agents secret, MCP server, Actions environment, automation
  or cross-repository capability is necessary. The default proposal is none;
  each identified gap needs its own evidence, benefit/risk assessment and
  explicit decision.
- Whether existing branch protections require the intended checks, independent
  human review, current-revision approval and human merge. The actual
  configuration and reviewer authority must be confirmed, not inferred from
  GitHub documentation.

### 10B handover state

- **Issue:** [#10](https://github.com/Benevolent-Mischief/factory/issues/10),
  remains open.
- **10B owner:** Not assigned by this proposal; maintainers must name an owner.
- **Factory revision and criteria revision:** Record the full revisions before
  validation; no evaluation criteria approval is recorded here.
- **Evidence received:** Historical Issue 6 VS Code observations and current
  official GitHub documentation only; neither verifies the cloud runtime.
- **Missing evidence:** Actual settings, runtime configuration, safe positive
  and negative probes, independent review and explicit risk decisions.
- **Next action:** Maintainers assign the 10B owner, confirm safe validation
  prerequisites and decide the open questions above.
- **Both-maintainer agreement:** Not recorded.
- **Decision evidence:** Record each maintainer's name, explicit attestation
  link, UTC date, approved scope, conditions and exclusions. Do not treat one
  attestation as agreement from both.
- **Residual-risk decision:** Not recorded; no workload is approved.

## Consequences

The proposed flow keeps scope, decisions and evidence in familiar GitHub
records and avoids a new orchestration service. Human handoffs and required
reviews add effort; GitHub-native controls have documented limits and do not
prove this repository's configuration. Work remains blocked until the
configuration, safe validation and residual-risk decisions are recorded.
Product repositories, including SpeakerOps, need separate authorization and
local validation.

This ADR is proposed for independent review. No setting change, evaluation,
maintainer agreement, approval, risk acceptance or merge is implied.

## Official documentation checked 2026-12-27

- [About cloud sandboxes for GitHub Copilot](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes)
- [Risks and mitigations for GitHub Copilot cloud agent](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/risks-and-mitigations)
- [Customizing or disabling the firewall for GitHub Copilot](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall)
- [Configure secrets and variables for Copilot cloud agent](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/configure-secrets-and-variables)
- [Custom agents configuration](https://docs.github.com/en/copilot/reference/custom-agents-configuration)
- [Building a secure cloud environment for agents in your enterprise](https://docs.github.com/en/copilot/tutorials/cloud-agent/build-guardrails)
- [Available rules for rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)
- [Plans for GitHub Copilot](https://docs.github.com/en/copilot/get-started/plans)
