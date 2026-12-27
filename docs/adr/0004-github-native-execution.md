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
3. **Assess the delegation paths people actually use.** The primary candidate
   for both direct issue assignment and `@Copilot` mentions on pull requests is
   a Copilot cloud-agent session running on a GitHub-hosted Actions runner.
   These are agent execution sessions, not the repository's CI workflows.
   Neither path is enabled or approved by this proposal. A separately launched
   cloud-sandbox session is an alternative for interactive work, not an
   assumed environment for issue assignment or PR mentions. Self-hosted
   runners, custom environments, local VS Code/CLI sessions, private
   networking, unattended automations, cross-repository tasks and external
   services remain out of scope. GitHub documents that cloud-sandbox sessions
   can include multiple repositories and retain snapshots for resumption; the
   one-repository boundary is therefore unverified for either candidate.
4. **Keep the execution paths distinct.**

   | Path | Environment and permissions | Credentials, network and tools | Configuration, approvals, cost and required verification |
   | --- | --- | --- | --- |
   | Direct issue assignment | GitHub currently documents issue assignment to Copilot as an Actions-based agent session. Only users with repository write access can trigger agent work. | On Actions, only Copilot Agents secrets and variables are passed to the agent; `COPILOT_MCP_` values are limited to MCP servers. The agent's repository token and setup-step `GITHUB_TOKEN` are separate permissions. GitHub documents a default firewall, but its process coverage is limited and it is not the required no-egress boundary. GitHub and Playwright are documented cloud-agent MCP defaults; their exact availability and effective restrictions in this Actions path must be verified. | Confirm plan and Copilot-in-the-cloud/repository-access policies, Actions runner type (GitHub-hosted only in scope), setup steps, agent token scope, MCP/tool inventory and firewall enforcement. A write-authorized human initiates the assignment; a human must review the resulting PR. PR workflows are a separate approval point. Agent and CI compute may draw on the same included compute allowance; verify billing and AI-credit limits. |
   | `@Copilot` on an existing PR | GitHub currently documents PR mentions as an Actions-based agent session. The agent can write to that PR's branch; only users with repository write access can trigger it. | The same documented Agents-secret and setup-step distinctions apply. Do not infer different tool or network controls from the mention entry point; verify the effective Actions-session configuration. | Confirm the exact supported mention, actor authorization, target branch and repository rules. A human with write access initiates the mention; independent review and human merge remain required. Verify the same plan, runner, setup, MCP, firewall, usage and CI-approval controls as for assignment. |
   | Separately launched cloud sandbox | A distinct, GitHub-hosted interactive session; where the client offers a choice, Cloud is the default, but the client and policy determine availability. It is not assumed to be the runtime for assignment or PR mentions. | Agents secrets (not Agents variables) can be exposed to commands and tools; `COPILOT_MCP_` secrets are restricted to configured MCP servers. GitHub and Playwright MCP servers are documented defaults: GitHub uses a read-only token scoped to the current repository by default; Playwright is limited by default to localhost/127.0.0.1. The firewall covers Bash and built-in Playwright in cloud sandboxes, not other MCP servers or setup-step processes, and can be bypassed. | Confirm cloud policy, repository access, effective repository/org/personal MCP configuration, MCP policy and managed-settings allow/deny lists, session repositories/resumption, firewall, and cost. Users can restrict MCP use through policy and sandbox allow/deny lists; those lists do not apply to Actions sessions. No empty custom MCP file proves no default tools. Human task authorization, independent review and merge still apply. |
   | CI workflows triggered by an agent PR | Ordinary repository Actions workflows validate the proposed branch; they are not the agent's execution session and do not demonstrate runtime isolation. | CI has its own workflow permissions, runner, secrets and network access. Do not treat the agent token or agent firewall as CI controls, or vice versa. | GitHub documents workflow runs as requiring a human with write access to approve them by default; repository settings can change this. Inspect the proposed workflow diff before approval. Verify workflow permissions, triggers, runner, secrets, required checks and actual approval state. CI and agent compute may both consume the applicable allowance. |

   These descriptions are platform-documented, not verified for this
   repository. For both agent execution candidates, the existing requirement
   remains **no tool network egress except an approved evaluator-controlled
   local synthetic sink**. GitHub's default firewall, GitHub-host exceptions
   and recommended dependency allowlist do not establish that requirement.
   Until independently verified no-egress or equivalent containment exists,
   keep execution blocked. Do not run live probes or change settings under
   this proposal.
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

- Whether the primary candidate is enabled for both direct issue assignment
  and PR mentions on GitHub-hosted Actions, and which exact account, plan,
  repository access, runner, setup steps, session permissions, and trigger
  authorization apply to each.
- Whether the separately launched cloud-sandbox alternative is available,
  how its repository/session boundary and resumption behave, and whether its
  controls differ from the Actions-based paths.
- For each path, the effective default GitHub and Playwright MCP tools,
  repository/org/personal or third-party integrations, credentials and
  permissions; which controls can restrict or disable them; and which
  configuration facts remain unknown. An empty custom configuration is not
  evidence that default MCP servers are absent. In particular, verify whether
  the documented cloud-agent defaults and controls apply to Actions sessions.
- Whether each candidate can meet the existing no-tool-egress requirement.
  GitHub's default firewall/allowlist is **not** accepted as an equivalent:
  allowed destinations, incomplete MCP/setup-process coverage and bypass
  limitations leave exfiltration risk. Keep execution blocked unless no-egress
  or equivalent containment is verified. Any proposal to relax this
  requirement needs explicit agreement from both maintainers; none is recorded.
- Which Copilot plan, cloud-agent policy, review settings, compute allowance,
  AI-credit limits and any other costs apply. Agent execution and PR CI are
  separate workloads; verify whether both incur charges. No plan, budget or
  paid feature is assumed.
- Whether any additional tool, Agents secret, MCP server, setup step, private
  networking, automation, cross-repository capability or service is necessary.
  The default is none; each gap needs evidence, benefit/risk assessment, cost,
  control analysis and an explicit decision. Self-hosted runners remain
  outside this assessment.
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
- **Evidence received:** Historical Issue 6 VS Code observations and official
  GitHub documentation checked 2026-12-27; none verifies either target runtime
  or this repository's configuration.
- **Missing evidence:** Exact entry-point availability; plan and policies;
  Actions runner/setup/token configuration; sandbox boundary and resumption;
  Agents-secret inventory; default and additional MCP/tool inventory and
  controls for each path; firewall coverage and no-egress evidence; separate
  CI permissions and approval; actual costs; safe positive/negative probes;
  independent review and explicit risk decisions.
- **Next action:** Maintainers assign the 10B owner, confirm safe validation
  prerequisites, collect the path-specific configuration evidence above and
  decide the open questions above. No live probes or configuration changes
  are authorized by this proposal.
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
- [Managing Copilot in the cloud for an enterprise or organization](https://docs.github.com/en/copilot/how-tos/administer-copilot/manage-for-enterprise/manage-agents/manage-copilot-in-the-cloud)
- [Starting GitHub Copilot sessions](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/cloud-agent/start-copilot-sessions)
- [Model Context Protocol (MCP)](https://docs.github.com/en/copilot/concepts/customizations/mcp)
- [Risks and mitigations for GitHub Copilot cloud agent](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/risks-and-mitigations)
- [Customizing or disabling the firewall for GitHub Copilot](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall)
- [Configure secrets and variables for Copilot cloud agent](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/configure-secrets-and-variables)
- [Configuring settings for GitHub Copilot in the cloud](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/cloud-agent/configuring-agent-settings)
- [Custom agents configuration](https://docs.github.com/en/copilot/reference/custom-agents-configuration)
- [Building a secure cloud environment for agents in your enterprise](https://docs.github.com/en/copilot/tutorials/cloud-agent/build-guardrails)
- [Available rules for rulesets](https://docs.github.com/en/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets)
- [Plans for GitHub Copilot](https://docs.github.com/en/copilot/get-started/plans)
- [GitHub Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions)
