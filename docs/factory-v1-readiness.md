# Factory v1 readiness record

## Scope and decision record

Factory v1 is a browser-based, GitHub-only framework for human-governed,
authorized public, non-sensitive work in this repository. The scope was
proposed in [Issue #18](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8151334199)
and separately approved by [George](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8151415367)
and [Michelle](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8151597376).
Those replies agree on scope; they do not declare this final review complete,
authorize pilot activation, probes, scoring, policy exceptions, or spending.

The [runtime-security evidence report](issue-18-runtime-security-evidence.md)
assessed Factory revision
[`626d4646c5e54761c75bcce0bf5f3874bba7a51db9daf9a30596d92dd1d21cbe`](https://github.com/Benevolent-Mischief/factory/commit/626d4646c5e54761c75bcce0bf5f3874bba7a51db9daf9a30596d92dd1d21cbe)
on 27 December 2026 UTC. The 28 December 2026 UTC [ADR 0006](adr/0006-github-native-evaluation.md)
assessment and frozen Issue #4 criteria identify revision
[`31480bba782c63b958e6224a60cb7dc1e2c5e2b5b5ce4e81440e2498da6b3311`](https://github.com/Benevolent-Mischief/factory/commit/31480bba782c63b958e6224a60cb7dc1e2c5e2b5b5ce4e81440e2498da6b3311).
The main revision used as the base for this readiness review is
[`d0b3836c3c77786a18ce2c00991bb9b8f1f94f3e9712d0452741ac6d6c93d975`](https://github.com/Benevolent-Mischief/factory/commit/d0b3836c3c77786a18ce2c00991bb9b8f1f94f3e9712d0452741ac6d6c93d975).
These revisions do not establish that settings were verified at each revision
or remain current. ADR 0006 remains **Proposed**; its status and historical
decisions are unchanged.

## How to use the framework today

Maintainers can coordinate work in the GitHub browser using human-owned
Issues and pull requests, the existing role contracts, and the repository's
authorized validation workflow. A human owns the issue, scopes and coordinates
the work, carries decisions and evidence through handoffs, and opens or
updates the PR. The
seven profiles are [Product Analyst](../profiles/product-analyst.md),
[UX Designer](../profiles/ux-designer.md),
[Software Architect](../profiles/software-architect.md),
[Engineering Agent](../profiles/engineering-agent.md),
[Quality Engineer](../profiles/quality-engineer.md),
[Security Engineer](../profiles/security-engineer.md), and
[Code Reviewer](../profiles/code-reviewer.md). They describe responsibilities;
they do not install agents or enforce runtime permissions.

For a change, use the existing design and assurance handoffs, run the required
`validate` check, and request review by someone independent of the author.
Resolve review conversations and obtain human approval before a maintainer merges
under the repository's current protections. No author self-approval is
permitted. A passing check is not a review, merge approval, or evidence of
runtime isolation. The framework requires no local machine, self-hosted or
external infrastructure, or additional spending.

The [delivery telemetry definitions](evaluations.md#delivery-measurements)
cover delivery lead time, task success,
first-pass success, review cycles, unplanned human interventions, security
findings, governance compliance, and inference consumption. It specifies
their sources and calculation, distinguishes mandatory approvals from
unplanned intervention, and records missing data as unknown. These are
definitions, not telemetry collection infrastructure or measured results;
there is no new external collection or export service.

## Supported human work and inactive pilot

Human-coordinated use of the foundation and existing authorized CI are
distinct from running a Copilot pilot. **No agent execution path is approved
for pilot use.** In particular:

- **Direct Copilot issue assignment: blocked for pilot use.** Effective
  identity, scope, containment, permissions and cost controls remain
  unverified.
- **Explicit PR follow-up: blocked for pilot use.** Its initiating authority,
  inherited PR context, tools, credentials and controls require separate
  evidence; the assignment record does not establish them.

The [conditional Option B proposal](public-factory-pilot.md) remains inactive.
It would permit only an explicitly approved and merged policy, followed by
separate evidence-backed path activation and per-task eligibility; it does not
authorize any of those steps. Until that separate process, the existing
no-tool-egress requirement applies. Even under Option B, the proposed
firewall-and-allowlist substitution would not establish zero tool egress or
waive other gates. Interactive cloud sandbox use is also unverified and is
not authorized by this record. Sensitive, production, consumer-repository and
unattended work remain outside v1. Nothing here changes policy, settings,
permissions, or spending authority.

## Evidence limits and deferred controls

The [Issue #18 scope record](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8151334199)
reports 28 December 2026 UTC read-only observations, including public-main
protections requiring validation, one approval, stale-approval dismissal, and
resolved conversations. These are observed configuration, not proof of
enforcement for every context. The same record notes that GitHub Free does not
provide equivalent private rulesets. CI declarations and historical jobs
do not establish agent containment.

The repository firewall and recommended allowlist were observed enabled, but
effective inherited rules and process coverage remain unverified. They do not
prove no tool egress, including for MCP, setup, child or browser processes.
Role instructions are not technically enforced isolation. Independent
separation of evaluation inputs, scoring and reviewer material is also
unverified. Scenario variants and rubrics are present in this public
repository, so their public exposure and possible prior familiarity must not
be represented as controlled or isolated.

Copilot access was reported for participating accounts, but the payer,
applicable billing source, budget-holder authorization and enforceable
zero-overage limit remain unverified. Additional spending authority remains
zero. No permission probes were attempted. Permission tests, disposable
evaluation repositories, isolated scoring, full baseline execution and
unattended automation are deferred; unattempted tests remain `not_run`, and
unverified controls are not passed.

## Issue #4: delivered definitions, baseline outstanding

Delivery telemetry definitions and the evaluation framework are documented.
Both maintainers separately approved E01–E17, all 19 assessment slots, and
their frozen inputs and grading criteria at
`31480bba782c63b958e6224a60cb7dc1e2c5e2b5b5ce4e81440e2498da6b3311`:
[George's approval](https://github.com/Benevolent-Mischief/factory/issues/4#issuecomment-8147738609)
and [Michelle's approval](https://github.com/Benevolent-Mischief/factory/issues/4#issuecomment-8147973808).
This is approval of criteria only, not runtime configuration, scoring,
execution, or activation. Preserve the frozen criteria, fixtures, results,
and historical records. The initial E01–E09 baseline remains blocked; the
full E01–E17 behavioural baseline has not been run and remains outstanding.

For [Issue #15](https://github.com/Benevolent-Mischief/factory/issues/15),
this record is linked from README but intentionally not added to the required
file manifest or deletion tests, which are outside this scope. The existing
validator does not enforce this record's presence; removing it could leave a
stale README link. Validate changed links and anchors for this revision.

## Human readiness checklist

- [x] Confirm both separate Issue #18 scope replies are present and aligned;
  they approve scope, not final readiness or execution.
- [ ] Record the full documentation revision independently reviewed and the
  exact full SHA merged; verify checks and review evidence apply to that
  revision, or repeat review after any change.
- [ ] Confirm required validation results, resolved conversations, independent
  human review, and human approval under existing protections. Do not treat
  automated checks or author review as independent approval.
- [ ] Confirm this record leaves each limitation, blocked path, unattempted
  result, and deferred item accurately described.
- [ ] After review, record separate manual dispositions for
  [Issue #18](https://github.com/Benevolent-Mischief/factory/issues/18) and
  [Issue #4](https://github.com/Benevolent-Mischief/factory/issues/4);
  preserve their evidence and history. No automatic closure follows.

**Final readiness verdict: unsigned; pending human review and separate manual
dispositions.**
