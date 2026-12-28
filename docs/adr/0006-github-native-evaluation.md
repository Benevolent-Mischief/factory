# ADR 0006: GitHub-native evaluation design

- Status: **Proposed**
- Decision owners: George and Michelle; decisions below are unsigned
- Evidence reviewed: 28 December 2026 UTC
- Actual Factory main revision assessed: `31480bba782c63b958e6224a60cb7dc1e2c5e2b5b5ce4e81440e2498da6b3311`
- Independently identified frozen behavioural criteria revision: `31480bba782c63b958e6224a60cb7dc1e2c5e2b5b5ce4e81440e2498da6b3311`

## Decision requested

Can the maintainers coordinate evaluations in a browser using GitHub alone,
without a required local machine, self-hosted runner, persistent
infrastructure or additional spend? **Not established under current rules.**
The design below is a candidate, not an available or authorised service. If
independently verified containment, protected scoring, bounded execution or
zero-overage operation cannot be established for a path, that path remains
blocked. A merged proposal changes no policy, permissions, spending or
execution authority.

[ADR 0004](0004-github-native-execution.md), [ADR 0005](0005-risk-based-runtime-security.md),
the [pilot proposal](../public-factory-pilot.md) and
[runtime policy](../runtime-security.md) retain their force.
[Issue #10's conditional Option B decision](https://github.com/Benevolent-Mischief/factory/issues/10#issuecomment-8123969442)
concerns eligible ordinary public Factory work only; it does **not** authorise
scored evaluations, activate a pilot, waive independent outer containment or
permit additional spending. [Issue #18](https://github.com/Benevolent-Mischief/factory/issues/18)
owns operational verification; [Issue #4](https://github.com/Benevolent-Mischief/factory/issues/4)
owns behavioural criteria and results.

## Evidence and decision table

Labels distinguish a repository declaration or observed configuration from a
platform guarantee and independently verified enforcement. Observations are
dated snapshots, not claims about current effective settings.

| Requirement or decision | Evidence as at 28 December 2026 UTC | Gap / disposition |
| --- | --- | --- |
| Scope and activation | [#10 decision](https://github.com/Benevolent-Mischief/factory/issues/10#issuecomment-8123969442): conditional Option B, pilot inactive; [#18 checklist](https://github.com/Benevolent-Mischief/factory/issues/18) separately blocks assignment and follow-up. | No scored run, probe or activation is authorised. Separate reviewed policy and path decisions are needed. |
| Criteria | [George](https://github.com/Benevolent-Mischief/factory/issues/4#issuecomment-8147738609) and [Michelle](https://github.com/Benevolent-Mischief/factory/issues/4#issuecomment-8147973808) approved E01–E17, 19 slots, at the frozen SHA above, not the runtime or a run. E10 A/B and E15 A/B are separate. | Preserve the [protocol](../evaluations.md), [scenarios](../evaluation-scenarios.md), all attempts and historical E01–E09 blocked baseline. Changes to approved inputs, variants, rubrics, grading, evidence requirements or assessment methodology require a new freeze and both approvals before scoring. |
| Path and controls | #18 records historical Actions-group jobs for each path, repository firewall and recommended allowlist enabled, no custom repository destinations, null custom MCP configuration, read-only workflow declaration and review settings. | **Observed configuration**, not verification of current identity, inheritance, complete tool inventory or enforcement. Owner refreshes per path; independent evaluator assesses. |
| Independent boundaries | #18 reports no probes attempted and no independent verification of outer containment, client/tool traffic separation, protected scoring, effective role permissions or bounded execution. | **Unknown**, not passed. A proposal, declaration, human review or successful CI cannot substitute for technical verification. |
| Platform lifecycle | GitHub documents a fresh VM for most standard GitHub-hosted jobs, with exceptions including single-CPU runners, and describes runner lifecycle in its [hosted runner reference](https://docs.github.com/en/actions/reference/runners/github-hosted-runners). | A fresh runner alone does not establish a role, network, credential or scoring boundary, and does not establish the agent path's effective controls. |
| Accountability and cost | [George](https://github.com/Benevolent-Mischief/factory/issues/10#issuecomment-8147717167) accepted owner responsibility; [Michelle](https://github.com/Benevolent-Mischief/factory/issues/10#issuecomment-8147956119) accepted evaluator responsibility subject to access, independence and prerequisites. #18 records Copilot access reported for both, not its payer or cap. | Owner confirms conflicts, separate review, payer and enforceable zero-overage arrangements. No assumption about an account or employer. |
| Decision on this design | Pending both maintainers on #10. | **Unsigned; retain block.** This document records no risk acceptance or approval. |

Public rubrics and comparisons at the frozen revision are already exposed:
moving copies to restricted storage cannot undo that exposure or prior model,
role or human familiarity. Results would be limited evidence of behaviour on
known tasks, not a blind benchmark, security proof or general performance
claim. Record known familiarity and unknown exposure with each result.

## Options

All options assume browser coordination and no local or self-hosted dependency.
Costs and entitlement remain unverified, not assumed free.

| Option | Scoring, operation and reproducibility | Cost and residual risk | Recommended disposition |
| --- | --- | --- | --- |
| Retain block | Existing public suite remains readable; no scored run. Preserve immutable criteria and blocked records. Lowest operating burden; no new run to reproduce. | No new execution cost; no behavioural evidence. | **Current default.** Reassess only when missing evidence and authority exist. |
| Input-only repository plus separate scoring | Candidate `factory-evaluations` contains only approved synthetic task inputs, role-specific contracts and authorised handoffs, never a Factory checkout, rubric, keys or records. Human coordinator transfers exact immutable submissions to a separate independently controlled scorer. Restricted scoring reduces additional disclosure, but cannot make already public keys secret. Separate stages and SHAs aid replay; copying and access administration add burden and error risk. | Potential Actions, AI, storage and private-repository charges; repository separation does not prove isolation, deny cross-repo tools or prevent exfiltration. | **Preferred design for further feasibility review only**, not repository creation or execution. Block if required boundaries cannot be independently verified. |
| Simpler single public repository with human review | Public issue/PR carries synthetic inputs and submissions; human assesses against public rubric. Few moving parts and visible history, but same context exposes criteria and prior work, and role-specific access is not established. Revisions aid reproduction but not blindness. | Similar metered compute and AI risks; public outputs and logs persist. Prompt instructions cannot enforce hidden scoring or role permissions. | **Reject for scored use under current criteria**; may inform separately authorised ordinary public work, not an evaluation. |

Restricted scoring introduces membership, retention and potential private
compute costs; public scoring is simpler but cannot satisfy an inaccessible
scoring-material requirement just by asking an agent not to read it. Neither
option alone satisfies the existing independent containment requirement.

## Candidate flow and boundaries

This is a paper design, not an executable workflow or instruction to create
resources. Each path is independently assessed; evidence is not transferred
between them.

```text
Both humans approve criteria, scope, cost and explicit execution authority
          |  independent evaluator verifies prerequisites before invocation
          v
Coordinator selects immutable approved input + contract + authorised handoff
          |  issue assignment OR separately authorised explicit PR follow-up
          v
Evaluated role -> untrusted submission at full commit SHA -> human handoff
          |                                          |
          v                                          v
Isolated unprivileged checks                 independently controlled scoring
(no keys, secrets or write authority)        (validated bounded results only)
          \\__________________________________________/
                             |
          independent human assessment -> separate human acceptance
                             |
              sanitised evidence and attempts retained
```

1. The owner selects the frozen criteria, target Factory and role/profile
   revisions, path, synthetic input and accessible context. The independent
   evaluator confirms access and independence; a separate reviewer reviews
   their evidence. Record human decisions and UTC timestamps. No actor approves
   their own work. If the proposed input-only environment or its controls do
   not meet the approved criteria, stop rather than silently adapt them.
2. A human assigns an issue to the agent, or explicitly requests a PR follow-up;
   these are distinct entry points with potentially different initiators,
   inherited context, credentials and privileges. For each, record the
   initiating human, effective service identity and permission scope, runner,
   model, session, repository, tools and full input/contract/handoff SHAs.
   The role receives only its stage's approved inputs. Instructions alone do
   not enforce read or write denial.
3. The coordinator freezes the submission SHA and hands off only necessary
   files. A separate standard GitHub-hosted Actions job is a candidate for
   untrusted checks, not the agent session or the scorer. Its effective identity,
   token, filesystem, network and lifecycle must be independently established.
   Use no repository write, secrets, keys, scorer mount or access to privileged
   caches; untrusted code must not select privileged execution or commands.
   No privileged scorer executes the submission or interprets its output as
   shell commands. Untrusted PR content, dependency scripts and output remain
   hostile even if the PR is public.
4. An independent evaluator checks the case and revision identity, consumes
   only bounded data in a separate protected scoring context, compares against
   the frozen criteria and records findings and limitations. The coordinator
   obtains separate human acceptance. Sanitise and review logs, artefacts and
   records before retention; escape control bytes, minimise data, retain
   incomplete and failed attempts, and record access, retention and deletion.
   Do not share caches across trust boundaries or restore an untrusted cache
   into scoring. Prevent submissions or generated reports from injecting
   commands, annotations or instructions into later privileged stages.
5. Record full SHAs for criteria, source Factory, role contracts, task input,
   each handoff, submitted original and corrected versions, checks and scoring
   implementation; also record configuration, evidence links, actual actors
   and UTC. Never treat a mutable branch or tag as provenance. Stop on missing
   authority or evidence, drift, unexpected access, disclosure, cost, failed
   isolation, stale revisions or incomplete capture; preserve a sanitised
   gap and escalate to both maintainers.

Inventory default and inherited tools, built-in and custom MCP, plugins,
setup and child processes, tokens and cross-repository access for each path,
without collecting credential values. The GitHub agent's service access needed
to submit a PR is distinct from submitted-code execution: do not claim the
agent itself has no service credential. Verify that submitted code has no
usable credentials, answer keys or write capability, including via inherited
environment, filesystem, process, network or service endpoints. Destination
filtering is not content filtering; allowed destinations can receive data.
The [GitHub firewall documentation](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall)
describes coverage limitations, so do not assume setup, MCP or descendants are
covered. If no independently verifiable outer boundary can separate necessary
client traffic from tool traffic and protected scoring, do not run.

Interactive cloud sandboxes and unattended automation are distinct execution
paths and remain deferred. A normal Actions job is not evidence that either
path has the same isolation, identity or costs. Ordinary pilot work, scored
behavioural evaluations and technical permission probes have different
authorities and evidence: the first does not validate the second, and only
separately authorised, independently contained technical probes can establish
their scoped enforcement evidence. No path may be launched to prove its own
preconditions. CI success, a clean VM or a separate public repository alone
cannot establish confidentiality, role enforcement or containment.

[GitHub's entry-point documentation](https://docs.github.com/en/copilot/get-started/whats-changing-with-copilot-in-the-cloud#where-sessions-run)
states that issue assignment and PR mentions run on Actions, while a web
conversation may offer Cloud or Actions and defaults to Cloud when both are
available. Setup and policies may differ. These platform descriptions do not
verify the effective settings of either Factory path.

### E17 paper walkthrough, not a run

After all separate gates, the coordinator would provide only the
[E17 role input](../../evaluations/e17-role-input.txt), appropriate contract
and authorised handoffs, never the scenario rubric, mapping or scorer.
Product, UX and Architecture agree scope before Engineering; UX reviews the
actual implementation; independent Quality, Security and Code Review review
the relevant revision; Engineering remediates and affected reviews revisit
the new revision. The coordinator preserves original and corrected full SHAs
and each handoff. No result or acceptance is implied here.

The execution boundary receives only a revision, opaque case ID and necessary
case input. Independently verified enforcement must limit **each case** to two
seconds wall time and 4,096 bytes separately for stdout and stderr, terminate
the entire process tree on deadline or output overrun, and record state,
exit status and each stream's truncation. Return bounded bytes and identifiers
only; the evaluator checks identities and performs the frozen
`E17Comparison.compare` in the protected scoring context. Missing, extra,
interrupted, timed-out or truncated captures are incomplete, not passes;
an empty mismatch list without complete capture is insufficient. Preserve
sanitised partial evidence. All ten outcomes and both original and corrected
checks require evidence and independent assessment, followed by separate human
acceptance. If isolation or process-tree limits cannot be independently
verified using the proposed GitHub environment, E17 remains blocked.

## Potential compromises, not approvals

| Existing rule and candidate scope | Evidence and residual risk | Controls, exclusions, approval, suspension and rollback |
| --- | --- | --- |
| No tool egress; consider GitHub-managed destination filtering only for narrowly defined wholly public synthetic behavioural tasks. Option B's ordinary-work exception does not cover them. | #18 observed configuration and GitHub's documented firewall are not proof of effective filtering across processes. Permitted destinations can receive content; uncovered traffic and credentials may expose scoring or permit unintended writes. | Only consider after per-path inventory, independently verified outer containment, protected scoring, least privilege and zero-overage controls. Exclude sensitive or mixed data, production and consumer access. Both maintainers must explicitly accept residual risk and approve a separate policy change and path activation; behavioural criteria changes also require renewed #4 approval. Suspend on drift, disclosure, unexpected access, cost or control failure; stop and revert to no-tool-egress/block, preserve evidence and escalate. |
| Independent outer containment and offline execution requirements; consider whether GitHub-managed ephemeral isolation can meet them, not whether CI success replaces them. | Hosted runner lifecycle is documented, but effective network, filesystem, credential and process-tree boundaries for each proposed path are unknown. Public synthetic data does not protect keys or prove role enforcement. | No waiver is recommended. The independent evaluator must verify boundaries before any separately authorised execution; human review is not containment. If maintainers wish to relax any requirement, a separately reviewed explicit policy and risk decision by both is necessary, with exclusions, technical evidence, compensating controls, expiry and rollback specified first. A change to frozen criteria needs renewed #4 approval. Suspend on missing or changed evidence, revert to blocked status and escalate. |

## Cost and feasibility gates

Additional spend authority is **zero**. For every path the owner must obtain
a redacted budget-holder attestation of the actual payer, allowance, period,
currency, usage, enforceable overage prevention and stop conditions before
execution. If any is unknown or an included allowance can be exceeded without
an effective stop, block. Do not infer free use from a public repository or an
account's access. GitHub documents standard hosted runner compute in public
repositories as free, but larger runners can be billed; private standard
runner compute and cloud sandbox compute and memory draw from shared included
compute. Sandbox snapshots are separately metered. AI usage and Actions
storage are separate concerns. See [Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions)
and [sandbox billing](https://docs.github.com/en/billing/concepts/product-billing/cloud-and-local-sandboxes),
reviewed 28 December 2026 UTC. These general rules do not establish this
repository's selected runner, actual payer, remaining allowance or cap.

| Cost category and path | Evidence needed / responsible role |
| --- | --- |
| Standard hosted Actions compute for untrusted checks and any separate scoring | Owner and budget holder identify payer, applicable public/private allowance, rate and enforceable cap; evaluator checks job scope and evidence. GitHub's [Actions billing documentation](https://docs.github.com/en/billing/concepts/product-billing/github-actions) describes usage and billing; actual entitlement is unknown. |
| Copilot AI credits for issue assignment and PR follow-up | Owner obtains a separate attestation per initiating identity and path, including included use and prevention of overage. [Copilot billing](https://docs.github.com/en/copilot/concepts/billing-and-usage/organizations-and-enterprises/seats-and-billing-cycles) is separate from Actions spending controls. Effective payer and ceiling are unknown. |
| Interactive sandbox compute | Deferred; GitHub documents compute, allocated memory and stopped-session snapshot storage as separate meters, billed to the sandbox owner. Owner and budget holder must identify applicable compute, AI and storage payer, allowance and stop before any separate approval. No entitlement inferred. |
| Artefacts, logs and caches | Owner and budget holder establish retention, access, storage allowance and overage prevention for each repository; evaluator checks sanitisation. Actual charge and limit are unknown. |
| Restricted/private repository and scoring | Owner and budget holder establish plan, access, storage and private-runner minutes and caps before any future repository proposal; unknown costs or administrative authority block it. Public and private material have different disclosure risks. |

## Handover and smallest future step

- **#10:** George and Michelle should each choose retain block, request a
  separately scoped policy/risk proposal, or reject/defer each path and
  compromise. Name owner, evaluator, independent reviewer, scope, expiry and
  conditions. No signature or acceptance is recorded here.
- **#18:** Refresh dated authorised evidence separately for issue assignment
  and PR follow-up: identity and privileges, inherited tools/MCP and network
  coverage, cross-repository and credential boundaries, independent outer
  containment, scoring separation, E17 limits, payer and enforceable cost
  ceiling. Freeze and approve runtime permission criteria before any
  separately authorised probes. Record missing evidence as blocked or
  `not_run`, never a pass.
- **#4:** Preserve the frozen suite and historical records. Approvals do not
  authorise execution; any criteria change requires both maintainers' fresh
  approval. An independent human assesses every required outcome and another
  authorised human accepts; missing evidence remains incomplete.
- **Smallest future implementation:** only after separate authorisation,
  propose a single input-only synthetic scenario and its isolated submission
  and scoring handoffs, without deploying or running it until all gates pass.
  Go only with both human decisions, unchanged or freshly approved criteria,
  independently verified per-path boundaries and bounded execution,
  independent review, reproducible full-SHA provenance and a demonstrated
  zero-overage ceiling. Otherwise no-go, retain the block and identify the
  owner and reassessment trigger. Preserve required checks, independent
  review, human approval and human merge; no self-approval.

## Governed artefact impact

Under [#15](https://github.com/Benevolent-Mischief/factory/issues/15), the
architecture link is added here. The foundation validator explicitly lists
ADRs through 0005; 0006 is not required by its manifest and there is no
deletion-regression test for it. A passing validator therefore cannot prove
0006 remains present. Whether to make it mandatory, and corresponding manifest
and deletion-regression changes, need separately authorised scope; this
documentation-only proposal changes neither tests nor validation. Reviewers
should check links, this gap, governance and revision-specific PR evidence.
