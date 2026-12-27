# Onboarding

## Using this foundation

1. Read the README, [AGENTS.md](../AGENTS.md), governance, operating model, and relevant role contracts.
2. Confirm repository scope, authority, acceptance criteria, and required human approvals.
3. Coordinate roles through an issue and PR; profiles here are contracts, not automatically installed agents.
4. For user-facing work, record Product, UX, and Architecture collaboration before implementation and UX review of the actual interface before delivery.
5. Use the issue, PR, and evidence templates. Record revision-specific outcomes and outstanding gaps.
6. Before any agent execution or adoption, follow [Agent runtime security](runtime-security.md); role contracts and tool declarations do not prove runtime isolation.

## Adopting in a product repository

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

The following are proposed minimum consumer requirements:

1. Use a human-scoped GitHub Issue and a GitHub-hosted Copilot cloud session
   for one authorized repository only. Keep local VS Code and local CLI
   execution, multi-repository sessions, Actions-based agent environments,
   self-hosted/custom runners and private networking outside the supported
   proposal until separately assessed.
2. Before ordinary execution, verify actual session, filesystem, shell,
   network, credential, tool, repository and resumption boundaries with
   approved synthetic evidence. Role prompts, empty tool declarations and
   GitHub documentation alone are not enforcement evidence.
3. Provide no real credentials, personal or sensitive data, production access,
   Agents secrets, MCP servers, external plugins or unneeded tools to an
   eligible task. Keep user and repository content in scope only when its
   disclosure risk is explicitly accepted. A merge gate does not prevent
   disclosure during execution.
4. Keep Actions bounded, read-only where possible, pinned and free of secrets;
   require the applicable checks and independent human review on the current
   revision. Preserve protected branches and human approval and merge. Do not
   enable automations, broaden permissions, or add paid services through
   onboarding.
5. Record the full source revision, consumer adaptations, verified settings,
   plan/cost dependencies, synthetic test results, limitations, owner,
   approvals and residual-risk decision in the authorized issue or PR.
   Obtain explicit consumer-maintainer approval before work begins.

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
