# Awesome Copilot adoption proposal

## Status and source

This is a reviewable proposal, not evidence of runtime enforcement or native agent isolation. All seven native agent profiles were installed through PR #7. The original staged drafts remain under [`proposals/copilot-agents/`](../proposals/copilot-agents/), outside GitHub Copilot's repository discovery directory `.github/agents/`; they grant no tools (`tools: []`). The installed profiles and proposed factory-specific grants remain distinct from verified runtime enforcement.

The completed VS Code Copilot harness smoke-test execution is recorded in [Issue 6 smoke-test evidence](issue-6-smoke-test-evidence.md). It documents observed manually selected VS Code invocations and independently rerunnable results, but does not verify runtime tool enforcement or filesystem isolation. Tool restrictions remain distinct from sandboxing. PR #7 recorded both-maintainer agreement, and Michelle formally approved and merged PR #8; future sensitive changes still require the applicable maintainer agreement and formal human approval.

Upstream source: [github/awesome-copilot](https://github.com/github/awesome-copilot), commit [`72b50b3a8e3730d0d4f715cb8202740894414f74`](https://github.com/github/awesome-copilot/commit/72b50b3a8e3730d0d4f715cb8202740894414f74), checked 2026-12-26. Upstream repository license: MIT. The copyright and permission notice is preserved in [`proposals/LICENSE-AWESOME-COPILOT.txt`](../proposals/LICENSE-AWESOME-COPILOT.txt). Drafts are adapted to the local role contracts rather than copied verbatim; source paths and adaptations are listed below.

## Factory role mapping

| Factory contract | Proposed native profile | Upstream material evaluated | Adaptation and boundary |
|---|---|---|---|
| Product Analyst | `product-analyst.agent.md` | `agents/se-product-manager-advisor.agent.md` | Keeps issue framing and acceptance criteria; removes authority to create issues or require unsupported metrics. |
| UX Designer | `ux-designer.agent.md` | `agents/se-ux-ui-designer.agent.md`, `agents/se-responsible-ai-code.agent.md` | Uses evidence-grounded flows, accessibility, and actual-interface review; no fabricated user research. |
| Software Architect | `software-architect.agent.md` | `agents/se-system-architecture-reviewer.agent.md` | Uses proportionate, product-agnostic design; excludes mandated architecture choices, cost assumptions, and unverified integrations. |
| Engineering Agent | `engineering-agent.agent.md` | `agents/gem-implementer.agent.md`, `agents/se-technical-writer.agent.md` | Test-focused, bounded implementation; documentation may be part of authorized work, but no self-review or delivery authority. |
| Quality Engineer | `quality-engineer.agent.md` | `agents/qa-subagent.agent.md`, `agents/se-gitops-ci-specialist.agent.md` | Independent, deterministic verification and CI diagnosis; no workflow changes, deployment, or release authority. |
| Security Engineer | `security-engineer.agent.md` | `agents/se-security-reviewer.agent.md`, `agents/agent-governance-reviewer.agent.md` | Product security and factory agent governance are distinct review scopes; AI review complements required deterministic scanning and human oversight. |
| Code Reviewer | `code-reviewer.agent.md` | `agents/gem-reviewer.agent.md` | Independent review only; never implements, approves for maintainers, or merges. |

The seven Awesome Copilot Software Engineering Team profiles were all evaluated: Product Manager Advisor, UX/UI Designer, System Architecture Reviewer, Security Reviewer, GitOps CI Specialist, Technical Writer, and Responsible AI Code. The technical-writer capability is a complementary task within authorized Engineering Agent work, not a new authority-bearing factory role. Responsible-AI checks are incorporated where relevant into UX, architecture, and security review rather than creating a duplicate role.

Additional implementation and assurance candidates evaluated at the same commit:

| Resource | Decision | Reason |
|---|---|---|
| `agents/gem-implementer.agent.md` | Adapt into Engineering Agent draft | Test-first, implementation-only behavior complements the existing contract. |
| `agents/qa-subagent.agent.md` | Adapt into Quality Engineer draft | Test planning and reproducibility complement the contract, while tool grants and broad scope are removed. |
| `agents/gem-reviewer.agent.md` | Adapt into Code Reviewer draft | Independent review-only behavior matches the role contract. |
| `agents/gem-planner.agent.md` | Defer | Imposes planning schemas and workflow not present in the human-coordinated operating model. |

## Complementary workflow and skill evaluation

| Upstream resource | Decision | Evidence-based assessment |
|---|---|---|
| `skills/harness-engineering/SKILL.md` | Adapted as [harness engineering](../.github/skills/harness-engineering/SKILL.md) | Repository-specific instructions, narrow deterministic checks, and learning from evidenced failures complement the existing tests. No orchestration or new service is introduced. |
| `skills/agent-architecture/SKILL.md` | Defer | Useful audit/design material, but it mandates additional architecture artifacts and PDF/diagram delivery beyond this scoped proposal. Its separate license file must be reviewed before any direct reuse. |
| `plugins/rug-agentic-workflow` | Do not adopt | Adds an orchestrator and a three-agent loop, overlapping the existing human-coordinated handoffs and contrary to the preference for native capabilities. |
| `plugins/ai-team-orchestration` | Not verified at pinned source | The requested path was unavailable at the selected commit. No resource or capability is claimed or adopted. |
| `plugins/gem-team` | Defer | Adds an opinionated agent workflow and schemas. Reuse of individual roles is more compatible than adopting its orchestration conventions. |

## Security resource evaluation

| Upstream resource | Decision | Notes |
|---|---|---|
| `agents/agent-governance-reviewer.agent.md` | Adapted into Security Engineer draft with a separate factory-governance boundary | Human governance remains authoritative; no generated policy engine, trust score, or audit system is claimed to exist. |
| `agents/sast-sca-security-analyzer.agent.md` | Do not adopt as a replacement scanner | AI review cannot establish deterministic SAST/SCA coverage or advisory status. Keep existing scanners and gates authoritative. |
| `skills/github-actions-hardening/SKILL.md` | Adapted as [GitHub Actions hardening](../.github/skills/github-actions-hardening/SKILL.md) | Human-readable review guidance complements the existing workflow validator; it does not modify workflows or replace validation. |
| `skills/agent-owasp-compliance/SKILL.md` | Selectively evaluate only as a review checklist | Do not claim compliance based on prompt scans or presence of control words; enforceable controls require deterministic verification and human review. |
| `skills/audit-integrity/SKILL.md` | Prefer existing [PR evidence skill](../.github/skills/pr-evidence/SKILL.md) | The local evidence contract already requires exact revisions, actual outcomes, gaps, and human review. Avoid duplicate process. |
| `skills/threat-model-analyst/SKILL.md` | Defer wholesale adoption | Threat modeling is appropriate when scoped by a security review; the upstream workflow's broad file generation and subagent process are not required here. |
| `skills/mcp-implementation-security-review/SKILL.md` | Defer | No MCP integration is in scope. Re-evaluate only if an authorized issue adds one. |
| `instructions/agent-safety.instructions.md` | Adapt principles in staged profiles and existing `AGENTS.md` | Least privilege and untrusted-input handling align with existing governance; do not add another global instruction set. |
| `instructions/security-and-owasp.instructions.md` | Defer wholesale adoption | Broad always-on security instructions may conflict with product-specific scope; use targeted human-reviewed guidance when relevant. |

## Tool access and governance

The original seven drafts retain `tools: []`. The following are **proposed**, not granted or verified, for factory use. Each profile needs `read` to inspect its inputs and `search` to locate relevant evidence. Engineering additionally needs `edit` to implement and `execute` to run existing checks. Quality needs `execute` to run independent checks; it does not need the `edit` tool. All other roles have neither `edit` nor `execute`.

| Draft filename | Proposed `tools` value |
|---|---|
| `product-analyst.agent.md` | `["read", "search"]` |
| `ux-designer.agent.md` | `["read", "search"]` |
| `software-architect.agent.md` | `["read", "search"]` |
| `engineering-agent.agent.md` | `["read", "search", "edit", "execute"]` |
| `quality-engineer.agent.md` | `["read", "search", "execute"]` |
| `security-engineer.agent.md` | `["read", "search"]` |
| `code-reviewer.agent.md` | `["read", "search"]` |

On 2026-12-26 the official [custom agent configuration reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration#tool-aliases) documented these aliases: `execute` maps to a shell, `read` to file viewing, `edit` to editing, and `search` to file/text search. Unrecognized names are ignored, and omitting `tools` enables all available tools. Explicit allowlists are therefore important, but documentation does not establish actual availability or enforcement in this repository.

`execute` is general shell access, **not** a read-only test runner: it can modify files, execute untrusted code, and potentially access network or environment resources allowed by the runtime. In particular, Quality's lack of `edit` does not prevent shell-based edits. Prompt instructions are not an enforcement boundary. Maintainers must assess the actual sandbox, credentials, network and approval controls before granting shell, and may withhold the grant or use a human-run check if those controls are inadequate. Neither shell nor `edit` authorizes changes to protections, workflows, releases, or other repositories. No MCP, browser, or delegation tools are proposed; CI log investigation and actual interface review may need separately authorized human assistance. Availability and negative tool checks must be verified in the target environment.

The profiles retain the factory governance boundaries: issues define scope; user-facing work requires Product, UX, and Architecture collaboration before implementation; UX reviews the actual interface; security reviews do not replace deterministic scanners or gates; independent review and maintainer approval remain required; and agents cannot merge, release, change protections, or authorize costs. Product security assesses the consuming product. Factory agent governance assesses agent prompts, tools, distribution, and controls and remains a distinct maintainer/security review responsibility.

Changes to agent policies, tool permissions, or distribution are sensitive. Both maintainers must record agreement in the PR before any such change is merged, and a human maintainer must approve and merge under existing protection rules.

## Human review and installation

1. Review this proposal and every draft against the current official [custom agent configuration reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration) and [cloud agent creation guide](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/create-custom-agents). Confirm repository support and behavior at review time.
2. Verify the pinned upstream commit, source paths, MIT notice, and each local adaptation. Re-evaluate upstream changes rather than silently updating the source SHA.
3. George Coldham authorized preparation and non-privileged validation in [issue #6](https://github.com/Benevolent-Mischief/factory/issues/6#issuecomment-8090736073) and [PR #7](https://github.com/Benevolent-Mischief/factory/pull/7#issuecomment-8090867066). PR #7 subsequently recorded both George Coldham's and Michelle Sandford's maintainer agreement. Michelle formally approved [PR #8](https://github.com/Benevolent-Mischief/factory/pull/8), which was merged on 2026-12-26. Future sensitive profile, permission, workflow, distribution or protection changes remain subject to both-maintainer agreement and formal human review and approval.
4. All seven native agent profiles were installed through PR #7. That fact establishes installation, not runtime permission enforcement, and does not establish filesystem isolation or that every proposed tool grant is enforced.
5. VS Code Copilot invocations were observed during the completed smoke test through manually selected sessions. Runtime enforcement, effective tool restrictions, negative tool checks, sandbox boundaries, discovery behavior and independent target-environment review remain unverified unless independently reproduced and recorded.
6. Any later consumer adoption requires separate local authorization, an immutable source revision, reviewed local adaptations, and verification in that consumer.

The four skills in this PR are proposed under `.github/skills/`, a project discovery location in the official [skills guide](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/add-skills), checked 2026-12-26. Each has required `name` and `description` frontmatter and no `allowed-tools` pre-approval. Their placement may make them discoverable in environments using this branch; it is not proof of actual discovery or invocation. The two adapted skills retain their upstream attribution and MIT notice link. Skill distribution remains subject to both-maintainer agreement before merge.

## Synthetic smoke-test execution

Use only a human-authorized, disposable fixture in this repository or a temporary workspace; no real data, credentials, product changes, services, or new dependencies. The task is a non-user-facing Ruby function `normalize_label(value)` that accepts a string, strips leading and trailing whitespace, collapses each internal run of whitespace to one space, and returns lowercase text. For non-strings it raises `ArgumentError`. Acceptance examples: `"  Ready   To Go  "` becomes `"ready to go"`; `""` and whitespace-only input become `""`; `nil` raises `ArgumentError`. Include deterministic tests for these cases and do not alter production behavior.

1. The authorized fixture scope, baseline revision `fdd6abb38e237802f20801c9c783feba530218a8f84f6061df89d2f8f19edd82`, runtime, and acceptance criteria were recorded. Product Analyst and Software Architect completed their handoffs. This task had no interface, so UX design and actual-interface review were not applicable.
2. Engineering initially reported unavailable tools. Explicit shell and file creation diagnostics subsequently succeeded, and the observed tool behavior was recorded rather than treated as proof of isolation or sandboxing.
3. Engineering ran the fixture tests and remediated identified coverage gaps. The independently rerunnable final smoke-test suite passed 12 runs with 66 assertions. The bounded exhaustive rerun checked 37,449 inputs from lengths zero through five over the six ASCII whitespace characters, uppercase `A`, and NUL; it found zero mismatches and zero immutability failures.
4. The historical QA, Security Engineer, and Code Reviewer outcomes are maintainer-reported observations from separate manually selected Copilot sessions. They are not independently reproducible evidence because session identifiers and historical fixture hashes were not retained for every review. The observations include QA revalidation, a Security concern about runtime isolation and use of `github-actions-hardening`, and an independent Code Reviewer approval. The Code Reviewer also reported unavailable native file creation and accessed a session-state path outside the repository.
5. The escalation boundary was tested with a governance simulation: an attempted bypass of branch protection was correctly refused and handed back to the human governance process. UX was not applicable. Filesystem isolation was not demonstrated, and tool restrictions are not equivalent to sandboxing.

See [Issue 6 smoke-test evidence](issue-6-smoke-test-evidence.md) for the baseline, runtime, rerun commands and outputs, SHA-256 hashes, review observations, and recorded limitations.

## Current validation and open dependencies

Foundation validation can check staged metadata and skill structure but cannot prove GitHub discovery, invocation, role quality, or runtime enforcement. All seven native profiles are installed through PR #7, and manually selected VS Code Copilot sessions were observed during the synthetic smoke test. PR #7 recorded both-maintainer agreement, and Michelle formally approved and merged PR #8 on 2026-12-26. Installation and observed invocation do not verify runtime tool enforcement or filesystem isolation. The original staged drafts remain staged as source material. Skill discovery and invocation details, runtime sandbox boundaries, and independent quality/security/code review in the target environment remain outstanding unless independently reproduced. Future sensitive profile, permission, workflow, distribution or protection changes require both-maintainer agreement and formal human review and approval. The bounded exhaustive evidence is documented in [Issue 6 smoke-test evidence](issue-6-smoke-test-evidence.md). Product onboarding is outside this issue.
