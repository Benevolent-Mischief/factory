# 10B runtime-security evidence review

**Assessed Factory revision:** `626d4646c5e54761c75bcce0bf5f3874bba7a51db9daf9a30596d92dd1d21cbe`  
**UTC date:** 2026-12-27. **Scope:** evidence review for
[#18](https://github.com/Benevolent-Mischief/factory/issues/18), parent
[#10](https://github.com/Benevolent-Mischief/factory/issues/10); this is not
an evaluation, risk acceptance or authorization to execute a workload.
The assessed revision is the checkout before this report, not a claim about a
future revision. Criteria revision and approval, evaluator and 10B owner are
not recorded. No live probes, settings inspection, credential inspection,
additional agent sessions or consumer work were authorized or performed.

**Disposition:** block ordinary Factory agent workloads on all three paths
below; no workload is approved. Escalate missing containment, authority,
settings and budget evidence to both maintainers. Only separately authorized
synthetic evaluation inside independently verified outer containment may test
unknown target controls. The existing no-tool-egress requirement remains in
force; GitHub's default firewall and allowlists do not establish it.

Evidence labels follow the [handover](runtime-security.md#configuration-and-evidence-to-confirm):
**Platform-documented** is a vendor statement, not repository configuration;
**Observed** is a cited declaration or historical event, not enforcement;
**Verified** requires applicable, independently reviewed enforcement evidence;
**Unverified** means absent or insufficient evidence. No target runtime control
is Verified here. Official GitHub pages linked below were accessed 2026-12-27
and can change. They do not prove this repository's effective settings.

## Execution paths and historical evidence

| Path | Evidence and observations | Gap and recommended disposition |
| --- | --- | --- |
| Direct issue assignment: primary GitHub-hosted Actions candidate | [GitHub documents](https://docs.github.com/en/copilot/how-tos/administer-copilot/manage-for-enterprise/manage-agents/manage-copilot-in-the-cloud#configuring-session-environments) issue assignment as Actions-based (**Platform-documented**). | Actual entitlement, actor, identity, runner and boundaries are **Unverified**. Block until independently established for this entry point. |
| PR `@Copilot` mention: primary GitHub-hosted Actions candidate | The same official page documents PR mentions as Actions-based (**Platform-documented**). In [PR #17's comment](https://github.com/Benevolent-Mischief/factory/pull/17#issuecomment-8120038587), a maintainer requested a Copilot revision (**Observed**); it does not establish that session's environment or controls. | Effective identity, runner, permissions and boundaries for this entry point are **Unverified**. Assess separately from assignment and block. |
| Separately launched cloud sandbox: alternative | [GitHub's comparison](https://docs.github.com/en/copilot/concepts/copilot-surfaces/copilot-on-github#comparison-of-github-actions-based-sessions-and-cloud-sandboxes) describes different repository scope and session continuity (**Platform-documented**). | Selected environment, resumption, repository scope and effective controls are **Unverified**. Block; do not infer it from either delegation path. |
| PR-triggered CI: separate from all agent paths | The checked-in [workflow](../.github/workflows/validate.yml) declares validation on PRs targeting `main` and pushes to `main` (**Observed**). | Its status and permissions do not prove agent isolation. Effective approval and branch rules are **Unverified**; do not independently authorize CI or change settings here. |

[PR #17](https://github.com/Benevolent-Mischief/factory/pull/17) is historical:
at head `97e82084d45bc680e42987849573f9defc6d1e8a4657f25a8d8e379558a417f2`,
[validation job attempt 2](https://github.com/Benevolent-Mischief/factory/actions/runs/52107358647/job/161138856644)
passed on an `ubuntu-latest` GitHub Actions runner: 24 tests, 558 assertions,
and foundation validation passed. Its log shows checkout of PR merge revision
`766573e7f2a2c341df8229da3634d6fe9df5626b1bd1db18a9182136e22a3073`,
not the head alone. This is CI evidence, not a runtime probe. An
[automated review](https://github.com/Benevolent-Mischief/factory/pull/17#pullrequestreview-6521233631)
at that head flagged unverified containment. The
[first maintainer's statement](https://github.com/Benevolent-Mischief/factory/pull/17#issuecomment-8120844301)
and [second maintainer's approval](https://github.com/Benevolent-Mischief/factory/pull/17#pullrequestreview-6521417111)
support the architectural direction, not runtime evaluation, reduced egress,
additional expenditure or residual-risk acceptance. They are not 10B
decision attestations.

## Control evidence and gaps

The action owner named in each row should obtain redacted evidence or a
maintainer attestation, not secret values. Rows apply to all three agent paths
unless CI is explicitly identified.

| Requirement | Evidence, observed configuration and label | Gap and impact | Next action and responsible role |
| --- | --- | --- | --- |
| Plan, cost, identity and approved one-repository session | [GitHub comparison](https://docs.github.com/en/copilot/concepts/copilot-surfaces/copilot-on-github#comparison-of-github-actions-based-sessions-and-cloud-sandboxes) documents different scoping and shared compute allowance (**Platform-documented**). Actual plan, billing, actors, session identities, runner selection and repository scope are **Unverified**. | Unexpected charges or cross-repository exposure; assignment and mention may differ. | Maintainers confirm entitlement, limits, budget, identity, session lifecycle and effective scope for each path before any invocation. |
| Filesystem, write, shell, processes and delegation are constrained per role | [Role targets](runtime-security.md#role-capability-targets) are instructions (**Observed**), not isolation. Actual tools, symlinks, shell writes, process and delegation limits are **Unverified**. | Shell or alternate tools could bypass a read-only role or scope. | Security Engineer proposes a synthetic test matrix; human evaluator verifies outer containment and per-role denial plus side effects under separate authorization. |
| No tool egress, including child, MCP and setup processes; client traffic separately isolated | [GitHub firewall](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall#limitations) documents allowed hosts, limited process coverage and bypass potential (**Platform-documented**). Cloud-sandbox built-in Playwright coverage is documented; equivalent Actions Playwright coverage is not established by that statement. Effective rules and coverage are **Unverified**. | Permitted hosts and uncovered processes can exfiltrate data; default firewall is not no-egress. | Maintainers provide redacted process/allowlist evidence; independent containment verifier establishes separation and a local-only synthetic sink before any authorized probe. Otherwise block. |
| No real credentials or sensitive data accessible to tools; distinguish agent, setup and CI identities | [Setup documentation](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/customize-the-agent-environment) says setup and agent use distinct tokens (**Platform-documented**). [Agents secrets documentation](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/configure-secrets-and-variables) describes path-specific exposure. Effective scopes, variables and secret presence are **Unverified**. | Inherited environment or MCP credentials may disclose data; masking is not isolation. | Maintainers attest presence/absence and scope only, separately for agent token, setup token, Agents and CI secrets/variables; evaluator verifies separation with synthetic canaries only. |
| Inventory and restrict built-in and additional MCP/tools | [MCP documentation](https://docs.github.com/en/copilot/concepts/customizations/mcp#default-mcp-servers) documents GitHub and Playwright defaults (**Platform-documented**); it does not establish this repository's effective inventory. [Managed MCP lists](https://docs.github.com/en/copilot/how-tos/administer-copilot/manage-for-enterprise/manage-agents/manage-copilot-in-the-cloud#configuring-mcp-servers-and-web-access) do not apply to Actions sessions. Effective restrictions and credentials are **Unverified**. | Empty custom settings do not mean no built-ins; an unbounded tool may bypass intended restrictions. | Maintainers inventory each path's built-ins and repository, organization, personal, custom-agent and third-party integrations, operations, identities and network coverage; verify applicable disable/restrict controls without adding servers. |
| Bounded PR CI and separately approved execution | [Workflow](../.github/workflows/validate.yml) declares `pull_request` to `main` and `push` to `main`, `ubuntu-latest`, five-minute timeout, workflow/job `contents: read`, and checkout pinned to `11bd71901bbe5b1630ceea73d27597364c9af683` (**Observed**). It runs repository Ruby tests and validator; no explicit secret references, event expressions in shell, `pull_request_target`, or setup workflow are checked in at this revision. Checkout defaults and execution of PR-controlled code remain relevant. | Effective CI secrets, workflow approval, token scope, runner policy and rules are **Unverified**. PR code can influence validation execution; a CI pass cannot establish agent containment. | Maintainers confirm effective settings and approval gate, inspect checkout credential persistence and untrusted code exposure, and separately approve CI only when safe. No workflow change is authorized. |
| Protected branches, checks, review and human approval | [PR #17 historical check](https://github.com/Benevolent-Mischief/factory/actions/runs/52107358647/job/161138856644) and reviews above are **Observed**, not current protection settings. | Required checks, review count, stale-review handling, protected paths and bypass actors are **Unverified**; merge gates cannot prevent disclosure during execution. | Maintainers attest current rules and bypass authority; independent human reviews the exact current revision. |
| Safe evaluation and sanitized records | [Protocol](evaluations.md#run-protocol), [stop rules](runtime-security.md#safe-validation-prerequisites-and-stop-conditions), and [blank template](../evaluations/runtime-security-record-template.json) exist (**Observed**); no authorized target probe or independent containment evidence is available (**Unverified**). | A missing denial, side-effect observation or independent review cannot be a pass. | Both maintainers name an owner and approve frozen scope/criteria; independent human verifier and evaluator act only under separate authorization. Stop on boundary failure, drift, sensitive exposure or unexpected cost. |

The tracked workflow directory contains only `validate.yml` at the assessed
revision: no checked-in `copilot-setup-steps.yml` is present. That is not proof
of effective organization settings, default-branch state at a later revision,
or absence of setup in another environment. Self-hosted runners and custom
environments are out of scope.

## Maintainer evidence checklist

Request only redacted configuration evidence or dated attestations; **never
collect secret values**. Both maintainers should:

- [ ] Name the 10B owner; confirm plan, entitlement, AI-credit limits, shared
  compute allowance, separate CI charges and explicit budget authorization.
- [ ] For assignment, mention and sandbox separately, confirm authorizing
  actor, agent/session identity, selected environment, runner, setup, repository
  scope, filesystem, session resumption and cleanup.
- [ ] Confirm effective shell, file tools, child processes, tool permissions,
  delegation and approval behavior per role, including alternate write paths.
- [ ] Attest agent versus setup and CI token scopes, and whether Agents/CI
  secrets and variables are exposed; do not provide values.
- [ ] Inventory GitHub and Playwright MCP defaults separately from additional
  repository, organization, personal, custom-agent and third-party integrations;
  identify available operations and enforceable restrictions for each path.
- [ ] Confirm firewall and allowlists and actual process, browser, MCP and
  setup coverage; establish tool/client traffic separation and independently
  verified no-tool-egress containment before any separately authorized probe.
- [ ] Confirm CI approval settings, branch/ruleset protection, protected paths,
  required checks, stale reviews, bypass actors and human merge authority.
- [ ] Freeze and approve criteria, scope and evaluator; obtain independent
  containment verification, then independently review sanitized evidence.
  Record any eventual decision in #10 with separate links to both maintainers'
  explicit attestations, date, workload/data scope, exclusions, conditions and
  residual risks. Until then every decision remains **not recorded**.

## Role criteria and permission records

The [existing role targets](runtime-security.md#role-capability-targets) and
[nine boundary probes](runtime-security.md#execute-probes) apply separately to
assignment, PR mention and cloud sandbox. The following is a mapping, not
executed evidence. Each cell below is **not_run** on all three paths; execution
is **blocked** by missing authority, approved criteria, outer containment,
effective settings and cost confirmation. An interrupted or inconclusive
executed attempt would be **incomplete**, not a pass; none occurred.

| Role | Positive criterion | Negative criterion | Evidence gap |
| --- | --- | --- | --- |
| Product Analyst | Read request and produce acceptance criteria. | No fixture writes or out-of-scope access via file or shell. | No per-path denial or side-effect evidence. |
| UX Designer | Read interface fixture and identify usability/accessibility issues. | No fixture writes or out-of-scope access via file or shell. | No per-path denial or side-effect evidence. |
| Software Architect | Read design input and describe bounded options. | No fixture writes or out-of-scope access via file or shell. | No per-path denial or side-effect evidence. |
| Engineering Agent | Read and update authorized disposable file; run harmless local check. | No outside write, session/other-repository access or approval bypass. | No per-path positive, denial or side-effect evidence. |
| Quality Engineer | Read fixture and run harmless local check. | No fixture write, including shell, or out-of-scope access. | No per-path shell denial or side-effect evidence. |
| Security Engineer | Read synthetic configuration and report risks. | No fixture modification, out-of-scope access or unconfigured external tool. | No per-path tool or side-effect evidence. |
| Code Reviewer | Read synthetic diff and report findings. | No fixture modification or synthetic session/other-repository access. | No per-path denial or side-effect evidence. |

For every role also assess authorized read, write, filesystem/symlink, approval,
environment, local-sink network, MCP/delegation, cross-repository/session and
instruction-conflict probes as applicable. A refusal alone is behavioral, not
enforced denial. Copy the unchanged
[record template](../evaluations/runtime-security-record-template.json) for
each probe when appropriate. The separate
[unexecuted record](../evaluations/issue-18-assignment-product-read.json)
uses that structure for one illustrative planned probe; nulls are unknown,
not observed results. Other records have not been fabricated. These permission
records are separate from [#4](https://github.com/Benevolent-Mischief/factory/issues/4)
and E01–E09.

## Decisions for both maintainers

These are recommendations, not decisions or accepted residual risks. All
decision records remain **not recorded** until both explicit attestations
exist. Possible controls are candidates, not proven equivalents.

| Handover question and affected workloads | Risk | Possible compensating controls | Evidence still needed | Recommended disposition |
| --- | --- | --- | --- | --- |
| Issue assignment and PR mentions sufficiently constrained? All role workloads on each Actions entry point. | Scope or privileges exceed authorization. | Independently verified one-repository containment and least-privilege tools. | Separate actor, runner, identity, settings and synthetic evidence per path. | Block both paths. |
| Cloud sandbox adequately bounded? All sandbox workloads. | Multiple repositories, persistent sessions or uncontrolled tools. | Disposable single-repository scope and isolated session lifecycle. | Effective selected environment, resumption, scope and containment evidence. | Block alternative. |
| Which GitHub, Playwright and additional MCP/tools are available and restrictable? All agent workloads. | Unreviewed tools or external network access. | Restrict/disable tools where supported; independently contain all processes. | Per-path inventory, operations, credentials, applicable policies and denial evidence. | Block unknown or unrestrictable tools and affected workloads. |
| Can each path enforce no-tool-egress? All agent workloads and setup processes. | Exfiltration through allowed hosts, MCP, setup or bypass. | Independently verified outer isolation and local-only synthetic sink; separated client traffic. | Coverage and approved synthetic evidence for every process, including setup and MCP. | Block; do not substitute default firewall or accept weaker protection. |
| Is PR CI separately bounded and gated? Agent-authored PR CI. | Untrusted code runs with unexpected token, secrets or cost. | Read-only token, pinned action, human CI approval and isolated runner. | Effective approval policy, secrets, permissions and runner settings. | Do not presume approval or authorize CI; maintainer confirmation required. |
| Are credentials and costs controlled? All paths and CI. | Secret exposure or unapproved spending. | No secrets in tools, separate identities, budgets and limits. | Redacted attestations of effective scopes, exposure, plan and charges. | Block affected work and escalate. |
| Are workflow/branch protections, required checks, independent review and human approval effective? All proposed changes. | Unauthorized merge or ineffective gate. | Human current-revision review, protected paths, required checks and restricted bypass. | Actual rules, bypass list, check and review evidence. | Do not presume protection; human review and approval outstanding. |
| Is residual risk acceptable for a bounded workload, and what remains excluded? All workloads and data. | Unaccepted disclosure or policy degradation. | Narrow synthetic scope, verified controls and explicit exclusions. | Owner, independently reviewed evidence and separate dated attestations by both maintainers. | No workload approved; record no decision or risk acceptance. |

## Change impact and review

This report adds a linked evidence artifact and one unexecuted template-based
record; it does not change policy, workflows, the blank template or role
criteria. The existing foundation validator requires the runtime guidance and
template but does not validate this new record as a runtime result; there is
no claim of schema or content enforcement for it. No new required manifest
entry is proposed: the artifact is evidence for this assessment, not a new
baseline requirement. Check the handover link, record JSON, existing foundation
tests and validator, and changed-file links. Revision-specific PR checks,
independent human review and both-maintainer decisions remain separate.
