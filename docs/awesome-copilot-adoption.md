# Awesome Copilot adoption proposal

## Status and source

This is a reviewable proposal, not an installed or operational agent team. Native agent drafts are under [`proposals/copilot-agents/`](../proposals/copilot-agents/), outside GitHub Copilot's repository discovery directory `.github/agents/`. They grant no tools (`tools: []`) and must not be copied or activated until maintainers review them.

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
| `skills/harness-engineering/SKILL.md` | Adapted as [`skills/harness-engineering/SKILL.md`](../skills/harness-engineering/SKILL.md) | Repository-specific instructions, narrow deterministic checks, and learning from evidenced failures complement the existing tests. No orchestration or new service is introduced. |
| `skills/agent-architecture/SKILL.md` | Defer | Useful audit/design material, but it mandates additional architecture artifacts and PDF/diagram delivery beyond this scoped proposal. Its separate license file must be reviewed before any direct reuse. |
| `plugins/rug-agentic-workflow` | Do not adopt | Adds an orchestrator and a three-agent loop, overlapping the existing human-coordinated handoffs and contrary to the preference for native capabilities. |
| `plugins/ai-team-orchestration` | Not verified at pinned source | The requested path was unavailable at the selected commit. No resource or capability is claimed or adopted. |
| `plugins/gem-team` | Defer | Adds an opinionated agent workflow and schemas. Reuse of individual roles is more compatible than adopting its orchestration conventions. |

## Security resource evaluation

| Upstream resource | Decision | Notes |
|---|---|---|
| `agents/agent-governance-reviewer.agent.md` | Adapted into Security Engineer draft with a separate factory-governance boundary | Human governance remains authoritative; no generated policy engine, trust score, or audit system is claimed to exist. |
| `agents/sast-sca-security-analyzer.agent.md` | Do not adopt as a replacement scanner | AI review cannot establish deterministic SAST/SCA coverage or advisory status. Keep existing scanners and gates authoritative. |
| `skills/github-actions-hardening/SKILL.md` | Adapted as [`skills/github-actions-hardening/SKILL.md`](../skills/github-actions-hardening/SKILL.md) | Human-readable review guidance complements the existing workflow validator; it does not modify workflows or replace validation. |
| `skills/agent-owasp-compliance/SKILL.md` | Selectively evaluate only as a review checklist | Do not claim compliance based on prompt scans or presence of control words; enforceable controls require deterministic verification and human review. |
| `skills/audit-integrity/SKILL.md` | Prefer existing [`skills/pr-evidence/SKILL.md`](../skills/pr-evidence/SKILL.md) | The local evidence contract already requires exact revisions, actual outcomes, gaps, and human review. Avoid duplicate process. |
| `skills/threat-model-analyst/SKILL.md` | Defer wholesale adoption | Threat modeling is appropriate when scoped by a security review; the upstream workflow's broad file generation and subagent process are not required here. |
| `skills/mcp-implementation-security-review/SKILL.md` | Defer | No MCP integration is in scope. Re-evaluate only if an authorized issue adds one. |
| `instructions/agent-safety.instructions.md` | Adapt principles in staged profiles and existing `AGENTS.md` | Least privilege and untrusted-input handling align with existing governance; do not add another global instruction set. |
| `instructions/security-and-owasp.instructions.md` | Defer wholesale adoption | Broad always-on security instructions may conflict with product-specific scope; use targeted human-reviewed guidance when relevant. |

## Tool access and governance

All seven proposed agent files declare an explicit empty `tools: []` allowlist. This is intentionally non-operational until a maintainer selects the minimum supported tools for each role after reviewing the current official GitHub configuration reference. Do not substitute upstream tool grants or allow implicit/default access. Validate available tool names and behavior in the actual target repository before enabling any.

The profiles retain the factory governance boundaries: issues define scope; user-facing work requires Product, UX, and Architecture collaboration before implementation; UX reviews the actual interface; security reviews do not replace deterministic scanners or gates; independent review and maintainer approval remain required; and agents cannot merge, release, change protections, or authorize costs. Product security assesses the consuming product. Factory agent governance assesses agent prompts, tools, distribution, and controls and remains a distinct maintainer/security review responsibility.

Changes to agent policies, tool permissions, or distribution are sensitive. Both maintainers must record agreement in the PR before any such change is merged, and a human maintainer must approve and merge under existing protection rules.

## Human review and installation

1. Review this proposal and every draft against the current official [custom agent configuration reference](https://docs.github.com/en/copilot/reference/custom-agents-configuration) and [cloud agent creation guide](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/create-custom-agents). Confirm repository support and behavior at review time.
2. Verify the pinned upstream commit, source paths, MIT notice, and each local adaptation. Re-evaluate upstream changes rather than silently updating the source SHA.
3. Resolve both maintainers' agreement in the PR for profile/tool/distribution policy changes. Confirm product-specific scope, approval, and required human reviewers.
4. For each profile approved for a particular consumer, choose an explicit least-privilege tool allowlist and document why each tool is necessary. Do not grant deployment, secret, write, or other high-impact access without a separately authorized and protected workflow.
5. Only after approval, copy the selected `.agent.md` files into that consumer repository's `.github/agents/` directory, with its local review and required checks. Keep this repository's staging directory non-discoverable; do not add an installer or workflow that copies profiles automatically.
6. In the consumer, verify agent discovery and perform a human-triggered, bounded task plus independent review. Record the exact consumer revision, selected tools, test evidence, failures, and human approval. Until that occurs, discovery and execution are unverified.

The two adapted skills are also human-readable repository material, not proof that a consuming repository has enabled them. Review their content and license notice before deliberately copying either skill into a consumer's supported skill location.

## Current validation and open dependencies

Foundation validation can verify the staged metadata and no-tools default, but cannot prove GitHub agent discovery, execution, role quality, or consumer behavior. The proposed profiles are not active. Product-repository onboarding, current consumer tool availability, the human-triggered execution demonstration, independent review, both-maintainer agreement, and human approval remain outstanding.
