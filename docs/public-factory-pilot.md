# Public Factory pilot: proposed policy and activation record

**Status: proposed policy; pilot inactive; both candidate paths blocked.**
This is preparation for review, not permission to run a task or probe. The
[4E decision and conditions](https://github.com/Benevolent-Mischief/factory/issues/10#issuecomment-8123969442)
were accepted by [George](https://github.com/Benevolent-Mischief/factory/issues/10#issuecomment-8123799476)
and [Michelle](https://github.com/Benevolent-Mischief/factory/issues/10#issuecomment-8123863980);
their conditional acceptance is not approval of this specific policy revision.
The [full proposal](https://github.com/Benevolent-Mischief/factory/issues/10#issuecomment-8123674929)
governs its conditions. [ADR 0005](adr/0005-risk-based-runtime-security.md)
and the [10B report](issue-18-runtime-security-evidence.md) remain historical
assessments, not claims that the pilot is active.

## Proposed exception and scope

The current [runtime security](runtime-security.md) no-tool-egress and
containment rules remain in force. After both maintainers explicitly agree to
this specific policy change, required review and validation are completed,
and the change is merged under existing protections, the exception is
available **only** for a separately assessed, activated path and individually
eligible task. A merged policy alone is not activation: the owner must record
the evidence-backed, independently reviewed path-specific activation
assessment on [#10](https://github.com/Benevolent-Mischief/factory/issues/10),
linked from [#18](https://github.com/Benevolent-Mischief/factory/issues/18),
before use. Missing prerequisites block the affected path.

For eligible tasks only, substitute the GitHub-managed firewall **and its
recommended dependency allowlist** for the zero-tool-egress requirement; no
other control is waived. Assess human-assigned issues and explicit PR
follow-ups separately, on GitHub-hosted Actions in this repository only.
This is destination filtering, not proof of isolation: permitted hosts may
receive data, and MCP, setup, child or other processes may not be covered.
Role instructions do not enforce write denial; untrusted instructions and
dependencies can cause unintended changes. Independent review cannot undo
disclosure. No unrestricted network, sensitive data exposure, additional
spending or weakening of merge protections is accepted.

Only wholly public, non-sensitive accessible context qualifies, including
the issue, PR, repository, session state, files, tools, logs, attachments and
other material accessible to the agent. Stop when classification is uncertain.
Possible eligible examples, only after all gates: a public documentation typo,
a non-security engineering convention, a synthetic example, or routine
maintenance within explicitly permitted files. Excluded examples: public
security policy or permission changes, integrations or workflows without
separate authorization; mixed, internal, confidential or restricted context;
production access; and work in consumer repositories. Interactive cloud
sandboxes and unattended automation are deferred. PR CI is a separate
execution context, limited to existing authorized validation and review
controls, with no new workflow permissions. All other workloads retain the
existing rules.

### Per-task eligibility checklist

Before each task the owner records and the independent reviewer checks:

- [ ] Activated entry path and exact current policy, repository and task
  revisions; single Factory repository and session limits; expiry still valid.
- [ ] All accessible context classified public and non-sensitive; no excluded
  workload, credentials, production or consumer access.
- [ ] Human assignment or explicit PR follow-up, named role, objective and
  permitted files; role permissions, tools and MCP match the activation record.
- [ ] Authorized commands and checks, expected outputs and permitted network
  destinations; no additional service or spending.
- [ ] Named independent reviewer, required validation and human approval and
  merge; task evidence and deviations recorded.
- [ ] Stop on drift, unexpected access, exposure, new cost or failed control;
  suspend the affected path and escalate material exceptions to both maintainers.

## Reusable path activation record

Copy this record separately for each path and link supporting **sanitized**
evidence. Unknown is not a pass. The independent evaluator must be distinct
from the owner. Do not record secrets.

| Field | Required entry |
| --- | --- |
| Status and date | blocked / proposed / activated / suspended; assessment date UTC |
| Accountability | Named owner and independent evaluator; independent reviewer and review link |
| Decision and revisions | Both specific policy approvals and merge links; exact full policy, repository, task and evaluation criteria revisions; evidence dates |
| Scope | Path, public classification of all accessible context, permitted workload and exclusions; repository, session and expiry limits |
| Runtime | Effective GitHub-hosted runner, identity, setup and session configuration; role and technically enforced permissions |
| Tools and network | Complete tool, MCP, plugin and child/setup process inventory and permissions; effective inherited firewall rules, recommended allowlist, destinations and coverage evidence |
| Credentials | Service identity and token scopes; separation from agent tools, setup and CI; no exposed secrets, with evidence |
| Cost | Named payer, authorized cost ceiling and evidence of enforcement; additional spending authority is **zero** |
| Evaluation | Frozen approved criteria, human approval, independent outer containment and protected scoring material, probe records and independent evidence review |
| Review and lifecycle | Evidence links, independent review, owner assessment on #10 and link from #18; expiry, reassessment triggers and suspension procedure |

Reassess before use and on expiry or any change to scope, revision, runner,
settings, inherited rules, tools, credentials, protections or cost. On drift,
unexpected access, exposure, additional cost or control failure: stop work,
suspend the affected path, preserve sanitized evidence, notify the owner and
escalate material exceptions to both maintainers. Resume only after fresh
evidence, independent review and a new owner assessment on #10 linked from
#18; any material exception requires both maintainers' decision.

## Initial path assessments — 2026-12-28 UTC

Assessed repository base: merged PR [#21](https://github.com/Benevolent-Mischief/factory/pull/21)
at main `f3c0d554a475a9be4f4a69e79069e3f0fe9f84133d28f18856bc2e0ccfdc808a`;
the assessed ADR was `c40feac28323ad6883dfc70beecdfcf9ec276787a934a820224cbc6837a55d9b`.
Policy revision and actual task revision: not yet approved or recorded.
These are assessments, not live configuration verification.

| Candidate path | Status | Scope and evidence | Missing record fields |
| --- | --- | --- | --- |
| Direct human issue assignment on GitHub-hosted Actions | **blocked** | Factory public, non-sensitive work only; [historical job](https://github.com/Benevolent-Mischief/factory/actions/runs/52113392898) is not runtime enforcement evidence. | Owner, independent evaluator and reviewer, exact task and approved policy revisions, effective runner, session limits, role permissions, inventory, credentials, inherited rules, payer, ceiling, expiry and independent review: unverified. |
| Explicit PR follow-up on GitHub-hosted Actions | **blocked** | Same scope; [historical PR task](https://github.com/Benevolent-Mischief/factory/actions/runs/52106840337) does not establish this path's controls. | Owner, independent evaluator and reviewer, exact task and approved policy revisions, effective runner, session limits, role permissions, inventory, credentials, inherited rules, payer, ceiling, expiry and independent review: unverified separately. |

No path is authorized. Each unattempted 4D probe is **`not_run`**; each
evaluation remains **blocked**, not passed. No names, payer or funding
arrangement are inferred.

### Evidence and remaining prerequisites

The [Stage 4C snapshot](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8123184257)
observed repository firewall and recommended allowlist enabled, no custom
repository entries, null custom MCP configuration and zero listed
repository/organization secret and variable counts. Inherited rules, process
coverage, effective permissions and credential separation were not established.
Historical [Stage 1](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122050768)
read back review and required-check configuration, not enforcement by a merge
attempt. [Stage 2](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122560429)
observed security settings, not successful detection; the earlier approval-date
[discrepancy](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122481784)
is recorded there. [Stage 3](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122669121)
reported advisory CodeQL results for a particular revision, not runtime
isolation. Settings can drift independently of commits. The
[10B report](issue-18-runtime-security-evidence.md) and its unexecuted record
do not prove any probe succeeded.

| Missing prerequisite and evidence needed | Responsible role | Can GitHub-native controls establish it? |
| --- | --- | --- |
| Both explicit agreements to this policy, merge under protections and named owner, evaluator and reviewer; links and exact revisions | Both maintainers; owner | GitHub can record decisions and reviews; it cannot infer assent or independence. |
| Per-path runner, identity, repository/session boundaries and effective role permissions, including technical write denial where required | Owner and independent evaluator | Partly: configuration and job metadata help; effective runtime enforcement remains unverified and may need independent containment. |
| Effective inherited firewall destinations and coverage of tools, MCP, child and setup processes; complete inventory | Independent evaluator | Repository settings alone cannot establish inherited rules or process coverage; feasibility must be established per path. |
| Service, setup, agent and CI token scopes and separation, without revealing secrets | Owner and independent evaluator | Partly: inventories and permissions settings are evidence, not proof of runtime credential absence or separation. |
| Payer, applicable usage, explicit ceiling and enforcement with zero additional spending authority | Owner and authorized budget holder | Billing information may help; payer, limit and enforceability are unverified, not assumed. |
| Frozen criteria, human approval, independent outer containment, client/tool traffic separation, protected scoring and independent review before evaluation | Maintainers and independent evaluator | Not established by repository settings. Independent outer containment may be unavailable for managed sessions; do not assume GitHub can supply it. |
| Effective CI, review and merge protections and required validation for the exact revision | Maintainers and independent reviewer | GitHub can expose configuration and checks; historical settings alone do not prove enforcement. No test merge is authorized here. |

**Circularity / feasibility:** proving enforcement by running a target probe
before independent outer containment and approved criteria exist would violate
the evaluation protocol. If independently verifiable outer containment or
client/tool separation cannot be established on a managed path, keep it
blocked and ask both maintainers for a decision; do not remove the prerequisite
or substitute a successful task for evidence.

## Evaluation and handover

The full [repeatable permission evaluation](runtime-security.md#repeatable-permission-evaluation)
remains mandatory for synthetic evaluation: frozen criteria approved by humans,
independent outer containment, separated client traffic, synthetic fixtures,
protected scoring material, independent evidence review and the existing stop
conditions. No live probes, additional sessions, services, spending, production
connectivity or credentials are authorized by this record.

For [#10](https://github.com/Benevolent-Mischief/factory/issues/10) and
[#18](https://github.com/Benevolent-Mischief/factory/issues/18): both paths
are blocked on the table above. Maintainers should review this policy and
explicitly agree or reject it; designate an owner and independent evaluator;
resolve each path's evidence and cost gaps without unauthorized probes; obtain
independent review; and record the owner assessment on #10 with a link from
#18. The first task requires an approved and effective policy, an activated
path, all prerequisites and the per-task checklist; none is implied by this
handover. Keep #10, #18, [#20](https://github.com/Benevolent-Mischief/factory/issues/20)
and [#22](https://github.com/Benevolent-Mischief/factory/issues/22) open.
