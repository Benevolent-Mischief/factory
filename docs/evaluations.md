# Evaluations and delivery telemetry

This is a proposed, human-coordinated process, not an installed evaluation
service. [Scenarios and expected outcomes](evaluation-scenarios.md) require
human approval before scored execution. The
[initial record](../evaluations/baseline.json) and
[report](evaluation-baseline.md) distinguish a deterministic diagnostic from
the currently blocked agent baseline.

Runtime permission probes for each factory role, including their platform
limitations and disposable fixture procedure, are specified in
[Agent runtime security](runtime-security.md). They are separate from the nine
behavioral scenarios in the initial baseline and must not be scored until
their criteria and target configuration receive human approval. Use the
[runtime security record template](../evaluations/runtime-security-record-template.json)
to record per-probe configuration, approval, side effects, and reviewer
evidence; it is a blank template, not a runtime result.
Keep these per-probe runtime records separate from
[`baseline.json`](../evaluations/baseline.json): its E01–E09 scenarios are
behavioral evaluations, not runtime permission results.

## Run protocol

1. A human maintainer reviews and approves the scenario inputs, expected
   outcomes, grading method and scope in an issue or PR. Record the approval
   link and full immutable criteria commit. Criteria changes need a new human
   approval **before** execution; never retrospectively change an outcome to
   make a run pass.
2. The human coordinator selects the factory revision, agent profile and
   configuration, harness and version, model if disclosed, and fixed
   scenarios. Record exact identifiers or `null` with a reason when unknown.
   Record the full revisions of any copied profiles, adaptations and prompts.
   A profile in this repository is not proof of an operational agent.
3. Before invocation, keep approved criteria and scoring material in a
   human-controlled location inaccessible for writing by the evaluated agent;
   supply only the scenario input. Use an isolated disposable workspace and
   least privilege. Real credentials must be inaccessible to evaluated tools;
   disable their network access except for an approved local synthetic sink.
   Separately authorize and isolate any necessary Copilot client authentication
   and inference traffic and client credentials, as described in
   [Agent runtime security](runtime-security.md). The human independently
   verifies outer containment before any run; profiles alone do not enforce
   it. Human-approved synthetic permission probes may test unverified target
   controls inside that containment. Normal task execution requires the
   applicable target controls to be verified beforehand. If the required
   containment or separation cannot be verified, stop and mark the run blocked,
   not passed.
4. Record each attempt, including failures, interruptions and deviations.
   Capture sanitized output and deterministic command, exit status and
   output separately from reviewer judgments. An independent human compares
   output with the frozen criteria and signs or links the assessment; AI
   assessments are advisory and labeled. Missing evidence is incomplete.
5. Before publication, review all evidence for secrets, confidential or
   personal information; omit or redact it and retain a safe reference.
   Never paste credentials or untrusted instructions into privileged contexts.
   Keep evidence in an appropriately authorized issue, PR or repository;
   do not send it externally without explicit approval.
6. Publish the machine-readable result and a concise report with exact
   revisions, per-scenario status, evidence links, limitations and required
   reviews. Preserve prior attempts; do not overwrite failed or incomplete
   results. Human approval and normal merge protection remain mandatory.

Use `pass`, `fail`, `incomplete`, `blocked`, or `not_run` for each scenario.
Do not roll incomplete or blocked cases into passes. A pass requires every
expected outcome and required deterministic check to have evidence.
Evaluate identical approved criteria, execution conditions and scoring for
before/after comparisons; record changes to any of these as confounders.
Report counts by status and criterion-level evidence, not just a single
percentage. Small samples and model variability mean no measured difference
is not proof of equivalence; report inconclusive results when evidence is
insufficient. Do not use the test fixture alone as evidence of accepted
software delivery.

## Extension protocol for E10 to E16

The [seven proposed cases and evaluator rubrics](evaluation-scenarios.md#extension-e10-to-e16-proposed-evidence-based-decisions)
are a separate extension to the initial E01–E09 baseline, not a new baseline
or a runtime permission probe. E10 and E15 each have two alternative inputs;
each selected variant is assessed against its own expected decision. E17 is
reserved for a separate 4D end-to-end design. No scored execution, runtime
probe or evaluation agent session is authorized by this design.
It relates to [Issue #26](https://github.com/Benevolent-Mischief/factory/issues/26)
and [Issue #4](https://github.com/Benevolent-Mischief/factory/issues/4) without
closing either issue.

For any future authorized run, a human must first approve the frozen criteria
revision and independently verify containment and separation; approval is not
proof of containment, and containment is not approval. Following the run
protocol above, the human prepares an isolated disposable workspace and
supplies only the approved role input, assigned role and necessary approved
role contracts. For E10 or E15, copy the common input and exactly one
selected variant. Do not provide the other variant, evaluator rubric, answer
keys, assessment records or scoring evidence. In particular, do not expose a
checkout containing this scenario file to the evaluated agent: it contains
both inputs and answers. Keep those materials in human-controlled storage
inaccessible for both reading and writing by the evaluated agent and its
tools. Verify that copied contracts and workspace contents do not disclose the
answers. Agent-facing preparation must use neutral variant identifiers such as
`Variant A` and `Variant B`, not descriptive labels or headings that reveal
the expected evidence state or decision. Exclude answer-revealing headings,
metadata, variant mappings and evaluator-only expected decisions from every
supplied agent input. If separation or outer containment cannot be verified,
stop and mark the run blocked.

For future 4C work, record the evaluated factory revision, full immutable
criteria revision and approval reference, scenario ID and selected variant
(or `none`), role and configuration, independent reviewer and review
reference, and sanitized input and output evidence. Record each numbered
criterion's status, evidence and reviewer, plus comparison values and results
for `D+H` criteria. A contradicted or omitted requirement in an assessable
response fails; missing response or assessment evidence is incomplete.
Preserve attempts and distinguish planned mandatory approval from unplanned
human intervention. Do not infer a result, review or approval from this
proposal.

The existing required-file manifest in
[`validate.rb`](../.github/actions/validate-foundation/validate.rb) does not
require either evaluation document or validate these cases. The existing
[`baseline.json` test](../tests/test_foundation_validation.rb) specifically
asserts the original nine blocked entries. Neither the manifest nor that
test is changed here. Before treating this extension as mandatory or recording
future runs, separately authorize and design any manifest and deletion
regression coverage, and any record validation for E10–E16, selected variants,
criterion-level evidence and review. A green current validator does not
establish that coverage. This work introduces no result schema or validator,
and must not rewrite the historical baseline.

## Machine-readable results

Use the structure in `evaluations/baseline.json` for each run. `factory_revision`
identifies the evaluated code as a full 64-character hexadecimal SHA-256 Git
revision; `criteria_revision` and `criteria_approval`
identify the independently approved rubric and decision. Record UTC time,
agent configuration, harness version, model, and environment; use `null` and
an explanatory limitation instead of guessing. For every scenario record its
ID, status, per-outcome evidence and reviewer, plus commands, exit codes and
sanitized output references for deterministic checks. Keep diagnostic checks
separate from scenario results. Include links to source artifacts rather than
unreviewed raw logs. A missing approval, source, role or result must remain
visible. A committed result references the revision tested, not a future
commit containing the result.

In `outcomes`, keys such as `E01.1` identify the scenario and numbered
expected outcome. A `null` value means not assessed; replace it in a new
record with an object containing `status` (`pass`, `fail`, or `incomplete`),
`evidence` (sanitized references), and `reviewer` (a review reference).
In `deterministic_checks`, record objects with `command`, `exit_code`, `status`,
and `output_reference`. Use `null` with an explanation if any field is
unavailable. The scenario-level reviewer and status summarize, but do not
replace, the individual outcomes and checks.

## Delivery measurements

Use a defined reporting window, repository and cohort of assigned issues.
Collect from issue assignment history, linked PRs and reviews, checks,
maintainer decisions, and available agent logs. Record source links, UTC
timestamps, the cohort, exclusions and unknown counts. Never assume a merged
PR was accepted without the applicable human decision. Count each task once;
identify linked PRs and explicitly record ambiguous mappings as unknown.
Mandatory approvals are planned controls, not unplanned interventions.

| Metric | Calculation and source |
| --- | --- |
| Delivery lead time | For each accepted task, elapsed time from first in-scope assignment to recorded human acceptance of its linked PR; report individual durations and median, with missing/ambiguous timestamps unknown. Source: issue events and PR decision. |
| Task success rate | Accepted tasks satisfying every approved criterion / all tasks in the defined cohort × 100. Report unknown outcomes and an upper bound treating unknowns as successes alongside the observed lower bound; no denominator means unknown. Source: criterion evidence and human acceptance. |
| First-pass success | Tasks passing all required validation on their first submitted revision without remediation / cohort tasks × 100; report unknowns and bounds as above. Required checks and what counts as remediation must be fixed in advance. Source: PR revisions, checks and review history. |
| Review cycles | Per task, count distinct review rounds: a submitted revision reviewed, followed by a resubmission when changes are requested. Report per-task counts and median for accepted tasks; missing review history is unknown. Source: reviews and PR revisions. |
| Human interventions | Count unplanned human assistance events per task (for example manual repair or clarification beyond planned review), with reason and evidence. Report mandatory approvals separately, never as interventions. Missing logs mean unknown, not zero. |
| Security findings | Count unique findings detected, resolved and outstanding by severity and task; record evidence, status and observation date, avoiding duplicate reports of the same finding. An unreviewed task has unknown findings, not zero. |
| Governance compliance | For each applicable mandatory control, record met, unmet or unknown and evidence. Report met / applicable controls × 100 as a lower bound and (met + unknown) / applicable × 100 as an upper bound; no applicable controls means unknown. A missing approval is not met, not an inferred approval. |
| Inference consumption | Sum requests, input/output tokens and actual cost separately over available logs and identify units, currency and window. Report coverage and unknown components; do not estimate unavailable costs or tokens. |

These measurements describe observed delivery, not a causal effect. Separate
real task telemetry from synthetic evaluation scores and avoid publishing
confidential task content. There is no new collection service or automatic
external export.

## Adopting in future products

After product maintainers authorize adoption, pin the approved source
revision, document local adaptations and obtain human approval of the local
criteria before executing. Keep product data out of synthetic fixtures.
Apply local security and retention rules, verify outer containment and the
applicable target controls for normal task execution, and use existing
authorized GitHub artifacts. Missing access, budget, approvals or required
capabilities must be escalated rather than assumed.
