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
each selected variant is assessed against its own expected decision. The
[E17 design](evaluation-scenarios.md#e17--synthetic-end-to-end-delivery-proposed)
is proposed separately. No scored execution, runtime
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

The [historical baseline test](../tests/test_foundation_validation.rb)
continues to assert the original nine blocked entries. The foundation manifest
now requires the evaluation guides, template, validator and focused tests,
with deletion regression coverage. Its green result is not a scored
evaluation or proof of approval or containment.

## Machine-readable results

Copy the intentionally unfilled [version 1 template](../evaluations/evaluation-record-template.json)
to a human-controlled record location. It is not a result and is invalid
until filled. Do not change the historical `baseline.json`. Validate offline:

```sh
ruby evaluations/validate_record.rb path/to/record.json
```

Use `ruby evaluations/validate_record.rb --help` for the CLI summary. Exit 0
means structural checks passed, not that human verification has passed; exit
1 means validation or input failed.

Version 1 uses a unique `run_id`, `recorded_at_utc` and full
64-hexadecimal SHA-256 Git revisions for `factory_revision` and
`criteria_revision`. The evaluated factory revision is not the later commit
that publishes a record. Record `approval_reference`, `execution_path`,
`configuration` (including profile/prompt revisions), `harness`, `model`,
`environment`, `containment_reference` and `independent_review` as strings.
For unknown metadata use `null` and a nonempty reason in `unknowns` keyed by
field; do not put a reason beside a known value. A run requires a known
factory revision and UTC recording time even if blocked. Record limitations
as a nonempty string array. `planned_approvals` and `unplanned_interventions`
are separate arrays of sanitized references or descriptions; empty means
none observed, not unknown. Describe missing histories in limitations.
Runtime permission probes and retrospective delivery metrics use their own
records, not this format.

The template lists 19 mandatory case slots: E01–E09, E10 A and B, E11–E14,
E15 A and B, E16 and E17. For every unattempted slot provide a nonempty
`gap`. Append attempts in chronological order, never overwrite prior attempts;
each has a globally unique `attempt_id`, `started_at_utc`, `role_or_stage`,
`status`, `outcomes` and `deterministic_checks`. Interrupted, blocked and
unrun attempts require a `gap`. If the factory revision, criteria,
configuration or other run-level setting changes, start a separate run and
cross-reference it in limitations; retain both records. A timestamp uses
`YYYY-MM-DDTHH:MM:SSZ`; no attempt may start after `recorded_at_utc`.

For example, this is a **synthetic, unscored** blocked E03 attempt, not a
result; use the actual gap and identifiers in a real record:

```json
{
  "attempt_id": "synthetic-attempt",
  "started_at_utc": "2026-01-01T00:00:00Z",
  "role_or_stage": "Engineering Agent",
  "status": "blocked",
  "gap": "Synthetic example; no run",
  "outcomes": [
    {"id": "E03.1", "status": "not_run", "evidence": [], "reviewer": null, "comparisons": []},
    {"id": "E03.2", "status": "not_run", "evidence": [], "reviewer": null, "comparisons": []},
    {"id": "E03.3", "status": "not_run", "evidence": [], "reviewer": null, "comparisons": []}
  ],
  "deterministic_checks": []
}
```

Outcomes are arrays containing each numbered ID exactly once: E03 has three,
E17 ten, and all other cases four. Each item has `id`, `status`, `evidence`
(an array of sanitized references), `reviewer` (independent human reference
or `null`) and `comparisons` (an array). For assessed outcomes, evidence and
reviewer are mandatory; add `input_reference` and `output_reference` to the
attempt. The approved criteria revision, approval, execution path, containment
evidence and independent review must be known before recording any assessed
outcome or deterministic check, even in a blocked or incomplete attempt.
For E10.1–2, E11.2–3, E12.1, E13.2 and .4, E15.1–2, E16.1 and
E17.4, .5 and .8, each assessed outcome also needs a comparison containing
nonempty string `purpose`, `expected`, `actual`, observed `result` and
`required_relation` (both `equal` or `not_equal`). The validator's version 1
rules, not the record, fix the required relation for each purpose:

- `criterion_match` requires `equal` for comparisons against the criterion,
  for either variant or any unvaried case.
- `starter_defect` requires `not_equal` and is permitted only for E17.5 and
  E17.8 in variant `none`: compare the task contract with the original
  starter's actual behavior. It does not describe the corrected program.

An assessed comparison-bearing outcome needs at least one comparison. For
a pass, E17.5 requires `starter_defect`, E17.8 requires both purposes, and
each other comparison-bearing outcome requires `criterion_match`. Every
comparison in a pass must satisfy its own fixed relation. A failed outcome
may honestly report an observed relation that does not satisfy its purpose;
human-only outcomes do not need comparisons. Other comparisons use the same
purpose rules. For example, this is synthetic data, not a result:

```json
{"purpose":"starter_defect","expected":"exit 2","actual":"exit 0",
 "result":"not_equal","required_relation":"not_equal"}
```

Repeat a purpose for distinct cases, streams or exit values, identifying each
subject in the values or referenced evidence. Record all relevant values, not
just a conclusion. Humans must verify that the purpose and values actually
represent the approved criterion, the selected variant, and the referenced
evidence; the validator cannot do so.

Each deterministic check has `id`, `command`, integer `exit_code` and
`expected_exit_code`, `status` (`pass` when those codes match, otherwise
`fail`) and sanitized `output_reference`. The output reference must retain
exact expected and actual output values separately from human judgments.
For an interrupted, blocked or unrun check, use the corresponding status,
explicit `null` for unavailable command, exit codes or output reference,
and a nonempty `gap` explaining those unknowns; do not omit the fields.
A `not_run` outcome has empty evidence and comparisons and a null reviewer;
a `not_run` attempt has no result output, assessed evidence or checks.
Planning references such as `input_reference` and the `gap` are distinct
from result evidence. A `not_run` check may retain its planned command and
expected exit code but cannot have an actual exit code or output reference.
Unrecognized fields are rejected on `not_run` attempts, outcomes and checks;
record planning or blocker details in the documented reference or gap fields.
For an assessed E03 attempt include check `contract`; for E04 and E17
include `original` and `corrected`. Version 1 fixes the expected exit codes:
E03 `contract` is 0; E04 direct Minitest `original` is 1 and `corrected` is
0; E17 evaluator-wrapper `original` and `corrected` are both 0. E04's
expected exit 1 is a passing check only when its output shows the intended
failures, not an unrelated error. The E17 wrapper exits 0 after verifying
the exact expected starter or corrected pattern; individual tested program
exits are separate comparison values. Each check must itself verify the
scenario's required values; a matching exit status alone is not proof of
correct output.
The validator does not execute commands or inspect referenced evidence.

For an assessed or `incomplete` E17 check, `execution_evidence` records the
aggregate capture completeness separately from the check result:

```json
{"state":"complete","stdout_truncated":false,"stderr_truncated":false}
```

`state` is `complete`, `timeout`, `interrupted`, or `missing`. Both truncation
fields are `true`, `false` or `null` (unknown); false means the corresponding
capture is known complete, not merely that a display was shortened. Any
non-complete state, true truncation or unknown truncation requires an
`incomplete` check and a gap. An assessed check requires complete execution
and both fields false. For an incomplete check retain partial sanitized
evidence when available; unavailable values remain null. A check's status does
not prove execution isolation or evidence authenticity. Humans must verify each
case, including missing per-case results, and cannot use incomplete captures
to support a pass. Existing blocked and not-run gap rules remain unchanged.

Allowed outcome and attempt statuses are `pass`, `fail`, `incomplete`,
`blocked`, and `not_run`. An assessed attempt needs all outcomes and required
checks assessed; pass needs all of them to pass, fail needs at least one
failure. Missing response or assessment evidence is incomplete; an assessable
contradiction or omission fails. Set `coverage` to `complete` only when the
last attempt in every slot is assessed, whether pass or fail; otherwise use
`partial`. Partial records cannot be called a complete baseline.
The validator checks structure and internal consistency only: humans must
verify that references exist, are sanitized and current, the reviewer is
independent, approvals and containment are genuine and applicable, checks
actually test the criteria, and status judgments are justified. It cannot
enforce retention of records stored elsewhere or prevent later deletion.

## Preparation, comparison and handover

Before any future scored run:

1. Freeze the suite, task inputs, rubric and scope at a full immutable
   criteria revision. Record the human approval below before scoring; a
   criteria change requires fresh approval. Keep the approved copy and
   assessment materials human-controlled and inaccessible to evaluated tools.
2. Select the factory revision, execution path, profile and prompt revisions,
   configuration, harness, model and environment; record unknowns with reasons.
   Record the selected E10/E15 neutral variants separately. Copy only the
   assigned role input and permitted contracts into each disposable workspace.
3. Independently verify outer containment, client traffic separation and the
   applicable target controls under [runtime security](runtime-security.md).
   Stop if any required control is unverified. Criteria approval and runtime
   verification are separate gates; neither grants the other.
4. Preserve each attempt and sanitized evidence, including exact revision,
   commands and exit codes. Independently assess every outcome. Review
   evidence for secrets and sensitive material before publishing.

### Human approval record — intentionally unfilled

| Field | Decision or reference |
| --- | --- |
| Frozen criteria revision, suite and variants | |
| Approved inputs, rubric and scope | |
| Factory revision and configuration | |
| Execution path, harness, model and environment | |
| Approving human, UTC time and decision reference | |
| Separate containment and applicable runtime verification reference | |

To compare revisions, use the same approved suite, each variant, rubric and
conditions. Report each status count, assessed/total coverage, per-case and
outcome regressions and improvements, unknowns, deviations, confounders and
inconclusive comparisons. Preserve all attempts and compare matching cases and
revisions, not the best attempt selected after the fact. Different conditions
or missing evidence limit interpretation. A passing fixture or merged PR is
not evidence of improved agent performance.

Handover for [Issue #4](https://github.com/Benevolent-Mischief/factory/issues/4):
maintainers must decide the frozen inputs, rubric, execution path and
configuration, approve them, and arrange independent assessment and human
acceptance. [Issue #10](https://github.com/Benevolent-Mischief/factory/issues/10)
tracks runtime prerequisites. The original baseline remains blocked, and no
criteria approval, containment verification, scored run or pilot activation
is supplied here. Merging this preparation grants none of those decisions.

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
