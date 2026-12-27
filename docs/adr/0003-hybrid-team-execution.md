# ADR 0003: Hybrid team execution

- Status: Proposed
- Decision owners: repository maintainers

## Context

Factory defines professional role contracts, not an orchestration system.
A human coordinator needs to decide when GitHub Copilot work can share a
session and when separate specialist contributions are warranted. Work is
product-agnostic; GitHub Copilot is the only execution platform considered.
This proposal does not change the governance in
[ADR 0001](0001-human-coordinated-github-workflow.md) or the validation
boundaries in [ADR 0002](0002-least-privilege-validation.md).

## Decision

Use a **hybrid** approach: the human selects the needed role contributions
and may combine compatible work in a session, while retaining separate
assessment contexts and every applicable mandatory review. The choice is
based on complexity, risk and dependencies, not a fixed number of agents.
This is a proposal, not evidence that a particular configuration is available
or effective.

1. **Persistent professional identity.** A stable team member identifier
   and versioned role contract identify the contribution across temporary
   sessions; they do not imply a persistent person, model memory or continuous
   execution. The coordinator explicitly hands over the brief, scope, role
   and contract version, decisions, open questions, exact revision, requested
   output and evidence through an authorized issue or PR. A new session must
   receive the relevant context rather than relying on prior memory.
2. **Model independence.** Responsibilities belong to the role contract, not
   a model. For each task, the human chooses an available, permitted model
   considering capability, observed quality, latency and cost, where a choice
   is offered. Record the actual model when observable; otherwise record it as
   unknown. GitHub documents that [model access depends on plan, client and
   policy](https://docs.github.com/en/copilot/how-tos/use-ai-models/configure-access-to-ai-models).
   Automatic routing to a suitable model for a role is unverified; if model
   selection is unavailable, do not claim it occurred.
3. **Dynamic team composition.** The human selects contributions and sessions
   to match the task and its dependencies. Combining roles does not remove
   required collaboration, specialist review, independent review or human
   approval.
4. **Independent review.** Give the assessor a separate assessment context
   containing the brief, acceptance criteria, exact revision, diff and test
   evidence, including missing or failed checks. Switching roles within the
   implementation session is self-review, not independent review. A separate
   context can still share assumptions or errors; human approval and merge
   under existing protection rules remain required.
5. **Enforced permissions.** Role expectations and prompts are not verified
   controls; separate sessions alone do not prove isolation or least privilege.
   Apply the existing [runtime security guidance](../runtime-security.md) and
   track verification in [issue #10](https://github.com/Benevolent-Mischief/factory/issues/10).
   When a control required for the work is unverified, stop the affected work
   and escalate to maintainers rather than assuming or bypassing it.
6. **Measurable value.** The coordinator should state the expected benefit
   of additional executions, then compare observed results with coordination
   effort, elapsed time and consumption. Cost is not grounds to omit mandatory
   reviews or controls.
7. **Human accountability.** Humans retain scope, assignment, escalation,
   approval and merge decisions. Agents can recommend or stop work but cannot
   approve on a maintainer's behalf.
8. **Evidence-based capability.** Judge observed outcomes in context: record
   task difficulty, role contract version, actual model when known and exact
   revision, as well as criteria and evidence. Do not generalize a single
   result into a capability guarantee.

### Execution choices

| Choice | Benefits and trade-offs |
| --- | --- |
| One session covering multiple roles | Context continuity reduces handover loss and coordination cost, but shared assumptions and correlated errors can go unchallenged. Role switching is not independent review. |
| Separate specialist sessions | Focused contexts can offer distinct assessments, but handovers can lose context, add time and coordination cost, and still produce correlated errors. Separate sessions do not establish security isolation. |
| Hybrid (selected) | Share compatible contributions where continuity helps; use separate contexts where risk or independent assessment warrants them. Explicit handovers and review cost time, but mitigate context loss and unchecked shared assumptions without promising independence from all correlated errors. |

### Examples

These are illustrative assignments, not evidence that the sessions or reviews
have run. The coordinator applies the same governance and security gates in
each case.

- **Routine documentation correction:** The human scopes a typo correction.
  An Engineering Agent can perform the correction and its own checks in one
  session; the issue or PR carries the brief, criteria, revision, diff and
  check results to a separate Code Reviewer assessment context. The human
  considers the review and retains approval and merge decisions. A role switch
  inside the editing session is not the independent review.
- **User-facing feature:** Before implementation, the Product Analyst, UX
  Designer and Software Architect collaborate on the problem, user flows,
  accessibility, architecture and acceptance criteria; compatible
  contributions may share a planning session. Record their agreed scope,
  design and open questions in the issue or PR. The Engineering Agent receives
  that handover in an implementation session and returns the exact revision,
  diff and test evidence. Quality Engineer and Security Engineer perform
  applicable reviews, and a Code Reviewer independently assesses the brief,
  criteria, revision, diff and test evidence in a separate context. The UX
  Designer reviews the actual implemented interface before delivery, not just
  the plan or mock-up. Record each review and gap in the PR; a human approves
  and merges under existing protections.

### Proposed evaluation

As future work under [issue #4](https://github.com/Benevolent-Mischief/factory/issues/4),
compare the choices on equivalent, human-approved tasks and criteria, with
repeated runs, independent scoring and a fixed model where feasible. Record
model and other configuration differences as confounders; evaluate model
changes separately rather than attributing them to team composition. Measure
acceptance criteria met, escaped defects, rework, unplanned human intervention,
elapsed time and consumption. Define the observation window and scoring before
execution, distinguish mandatory approvals from interventions, and record
unavailable measurements as unknown. Follow the existing
[evaluation protocol](../evaluations.md), including approval, containment,
sanitized evidence and reporting inconclusive results. No comparative
evaluation or new collection service is established by this ADR.

## Consequences

The hybrid approach preserves human governance while allowing task-specific
coordination. Explicit handovers and separate assessment contexts add effort
and can lose information; neither role labels nor session separation guarantee
independence, security or better outcomes. Required reviews remain mandatory
even when additional executions are costly.

## Open questions and evidence gaps

- Which Copilot clients, permitted models and model identifiers are available
  for a given task? Actual model observability and automatic routing remain
  unverified for this proposal.
- Which runtime controls are verified for the actual configuration? Factory
  role isolation and target-runtime permissions remain unverified; issue #10
  tracks the evidence, and missing required controls block affected work.
- Whether hybrid execution improves outcomes, and at what coordination and
  consumption cost, remains unmeasured. Issue #4 tracks evaluation work; the
  existing agent baseline is blocked, not a comparative result.

This decision is proposed for independent review. No maintainer agreement,
approval or merge is implied.
