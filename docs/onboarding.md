# Onboarding

## Using this foundation

1. Read the README, [AGENTS.md](../AGENTS.md), governance, operating model, and relevant role contracts.
2. Confirm repository scope, authority, acceptance criteria, and required human approvals.
3. Coordinate roles through an issue and PR; profiles here are contracts, not automatically installed agents.
4. For user-facing work, record Product, UX, and Architecture collaboration before implementation and UX review of the actual interface before delivery.
5. Use the issue, PR, and evidence templates. Record revision-specific outcomes and outstanding gaps.
6. Before any agent execution or adoption, follow [Agent runtime security](runtime-security.md); role contracts and tool declarations do not prove runtime isolation.

## Adopting in a product repository

The public Factory-only assessment in [ADR 0005](adr/0005-risk-based-runtime-security.md)
and [conditional pilot proposal](public-factory-pilot.md) are not consumer
authorization or a relaxation of the existing requirements. The pilot is
inactive. Consumer adoption remains subject to this guide and
[runtime security](runtime-security.md).

Adoption is a later, deliberate, reviewed action. Copy only the needed material into the product repository after its maintainers approve. Record the source repository and full immutable commit SHA, list every local adaptation, and review those copies against local security and governance rules. Profiles and skills are not inherited automatically.

Do not claim a reusable workflow or external integration works in a consumer until its current official documentation and availability have been checked and the actual consumer behavior has been validated. A shared cross-repository workflow remains deferred.

## Reviewing proposed Copilot agents

The [Awesome Copilot adoption proposal](awesome-copilot-adoption.md) contains original no-tool agent drafts, proposed factory-specific permissions, and a human installation and smoke-test plan. Native agent installation and runtime behavior have not been verified. The repository includes proposed factory skills in a supported discovery location, but their discovery and invocation have not been verified. Neither agents nor skills are automatically inherited by a consumer.

## Local checks

Ruby is required for the foundation checks; no Ruby gems are needed:

```sh
ruby tests/test_foundation_validation.rb
ruby .github/actions/validate-foundation/validate.rb .
```

GitHub workflow status, independent review, and maintainer approval must be checked separately. Local test results do not stand in for them.

## Proposed GitHub-native baseline

The proposed [ADR 0004](adr/0004-github-native-execution.md) and
[runtime-security baseline](runtime-security.md) are not active configuration
or approval. Before a consumer runs an agent, its maintainers must authorize
the repository, task, role, data and runtime; identify a human owner; and
confirm the exact Copilot plan and policies. No consumer may infer that this
foundation's documentation, roles or validation apply automatically.

### Candidate agent paths

The primary candidates for the delegation routes used by maintainers are
Copilot agent sessions on GitHub-hosted Actions: direct issue assignment and
`@Copilot` mentions on an existing PR. A separately launched cloud-sandbox
session is a different interactive alternative, not an assumed environment
for either delegation route. An agent session is not the PR-triggered CI
workflow; each has its own permissions, credentials, network boundary and
approval point.

| Path | What to verify before any future use |
| --- | --- |
| Issue assignment | Confirm the plan/policy enables it, the assigning actor has write access, and the session uses an in-scope GitHub-hosted Actions runner. Verify setup steps, agent token, Agents secrets/variables, tools and repository/session boundary. |
| PR mention | Confirm the exact supported mention and authorized actor, target PR branch, runner and effective controls. Verify the same credential, tool, network and configuration boundaries as issue assignment; do not assume the path is safer because it starts in a PR. |
| Separately launched cloud sandbox | Confirm it is explicitly selected and available for the client and policy. Verify repository scope, session resumption, Agents-secret exposure, MCP/tool inventory and sandbox controls. GitHub and Playwright MCP servers are documented cloud-agent defaults. |
| CI triggered by an agent PR | Treat as a separate Actions workflow. Inspect its own permissions, secrets, triggers, runner and checks. GitHub documents human approval before these workflows run by default, but repository settings can change this. Review the proposed workflow diff before separately authorizing a run. CI success does not establish agent-runtime containment. |

For both agent paths, GitHub's documented default firewall and dependency
allowlist do not satisfy the existing requirement of no tool-network egress
except to an approved evaluator-controlled local synthetic sink. Until
equivalent no-egress containment is verified and any required decision is
explicitly recorded by both maintainers, execution remains blocked. Self-hosted
runners are outside this proposal.

The following are proposed minimum consumer requirements:

1. Select and document one authorized agent path, task, repository, data
   scope, acceptance criteria, human owner and entry-point authorizer. The
   direct-assignment and PR-mention paths are Actions-based; a cloud sandbox
   must be separately launched and selected. Do not include self-hosted
   runners.
2. Before any future ordinary execution, verify the actual environment,
   filesystem, shell, network, credential, tools/MCP, repository and session
   boundaries with approved synthetic evidence. Prompts, empty custom
   configurations and GitHub documentation alone are not enforcement
   evidence. Unknown or unavailable controls are blockers, not denials.
3. Inventory the documented GitHub and Playwright MCP defaults and all
   repository, organization, personal, custom-agent and third-party
   integrations on the selected path. Record which MCP policies and
   allow/deny controls apply; verify Actions-session behavior separately.
   Never infer that an empty custom configuration means no MCP tools are
   available.
4. Provide no real credentials, personal/sensitive data, production access,
   Agents secrets/variables, MCP servers or unneeded tools to a candidate
   task. Actions agent sessions receive Copilot Agents secrets/variables, not
   Actions secrets/variables; cloud sandboxes receive Agents secrets but not
   Agents variables. `COPILOT_MCP_` values are limited to MCP servers.
   Credential masking is not prevention of tool access.
5. Preserve no tool-network egress except an approved evaluator-controlled
   local synthetic sink. Do not substitute GitHub's firewall/default
   allowlist without explicit agreement from both maintainers. If the
   requirement cannot be enforced and verified for the agent, MCP, setup-step
   and child-process paths, keep execution blocked.
6. Keep Actions bounded, read-only where possible, pinned and free of secrets.
   Inspect PR CI permissions and approval separately from agent execution;
   require applicable checks and independent human review on the current
   revision, protected branches, human approval and merge. Do not enable
   automations, broaden permissions or add paid services through onboarding.
7. Record full source and criteria revisions, consumer adaptations, verified
   configuration, tool inventory, plan and cost dependencies, evidence,
   limitations, owner, approvals and residual-risk decisions in the
   authorized issue or PR. Confirm Copilot AI-credit limits and any compute
   charges for both agent execution and PR CI; neither cost nor entitlement
   is assumed. Obtain explicit consumer-maintainer approval before work.

### Blocked workloads and escalation

Ordinary execution of Factory roles remains blocked until issue
[#10](https://github.com/Benevolent-Mischief/factory/issues/10) has verified
the target controls and the required residual-risk decisions are recorded.
A consumer must independently meet these prerequisites and record its own
approval; issue #10 does not approve consumer use.

Block work that needs local-machine access; multiple repositories or sessions
with an unverified boundary; real secrets, credentials or sensitive data;
production or private-network access; unrestricted network access; unverified
filesystem or shell restrictions; MCP, plugins or delegated tools not
explicitly reviewed; unapproved setup steps or self-hosted runners; changed
branch protections; unattended automation; or unconfirmed expenditure.
Unknown controls are blockers, not exceptions. Stop and escalate to the
consumer's maintainers if authority, evidence, plan, cost, review, protection
or data classification is unclear, or if observed behavior differs from the
approved setup. Do not broaden scope as a workaround.

For this foundation, issue [#10](https://github.com/Benevolent-Mischief/factory/issues/10)
remains open for operational checks, safe validation and explicit residual-risk
acceptance. Handover and evaluation evidence reuse the
[existing evaluation protocol](evaluations.md) and
[runtime security record template](../evaluations/runtime-security-record-template.json).
Comparative effectiveness remains tracked in [issue #4](https://github.com/Benevolent-Mischief/factory/issues/4).

### Official documentation checked 2026-12-27

- [Managing Copilot in the cloud for an enterprise or organization](https://docs.github.com/en/copilot/how-tos/administer-copilot/manage-for-enterprise/manage-agents/manage-copilot-in-the-cloud)
- [About cloud sandboxes for GitHub Copilot](https://docs.github.com/en/copilot/concepts/security-governance-and-network-settings/about-cloud-sandboxes)
- [Model Context Protocol (MCP)](https://docs.github.com/en/copilot/concepts/customizations/mcp)
- [Configure secrets and variables for Copilot cloud agent](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/configure-secrets-and-variables)
- [Customizing or disabling the firewall for GitHub Copilot](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall)
- [Configuring settings for GitHub Copilot in the cloud](https://docs.github.com/en/copilot/how-tos/use-copilot-agents/cloud-agent/configuring-agent-settings)
- [GitHub Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions)
