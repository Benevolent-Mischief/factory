# ADR 0005: Risk-based runtime security for public Factory work

- Status: **Proposed**
- Decision owners: George and Michelle
- Assessed main revision: `b90e28b76c540ba44860773828637710e42990dd1eb0b1db9f68d41ca6d48e92`
- Evidence reviewed: 2026-12-27 UTC

## Context and authority

This assessment concerns [#20](https://github.com/Benevolent-Mischief/factory/issues/20),
the [#18](https://github.com/Benevolent-Mischief/factory/issues/18) handover
and parent [#10](https://github.com/Benevolent-Mischief/factory/issues/10).
The [4A–4D mandate](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122812779)
was agreed separately by [George](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122828110)
and [Michelle](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122864837).
It permits assessment, not 4E risk acceptance, reduced protection or new
operational workloads. [ADR 0004](0004-github-native-execution.md), the
[current runtime guidance](../runtime-security.md) and
[10B evidence](../issue-18-runtime-security-evidence.md) remain in force;
ADRs 0001–0004 are unchanged. Assignment is not evaluation authorization.

The current requirement is independently verified no tool egress, including
child, MCP and setup processes, except a specifically approved local synthetic
sink for evaluation. Client authentication and inference traffic and
credentials must be separately authorized and inaccessible to evaluated tools.
Unknown isolation blocks ordinary workloads. Human approval and merge, and
the other requirements in the runtime guidance, remain mandatory.

## Proposed classification and decision rules

Classify the *whole accessible context*, not the repository visibility:
issue and comments, attachments, code and history, logs, environment,
credentials, connected tools, other repositories and session state. The human
owner selects the highest applicable classification; when uncertain or mixed,
stop and escalate rather than downgrade or assume sanitization. Reassess
whenever scope, input, tools, credentials, runner, policies, dependencies,
network, available evidence or costs materially change.

| Class | Meaning and examples | Treatment in this assessment |
| --- | --- | --- |
| Public | Already intended for unrestricted publication and non-sensitive: a public README correction with only public context and no sensitive tool access. | Only potentially eligible in Factory, never automatically approved. |
| Internal | Non-public operational context, internal plans or private issue details not intended for public release. | Excluded. |
| Confidential | Sensitive business information, private customer data or credentials. | Excluded; credentials are never supplied to evaluated tools. |
| Restricted | Highly sensitive regulated data, production secrets or information whose exposure could cause exceptional harm. | Excluded. |

Security-sensitive public changes (for example security controls, workflows,
permissions, vulnerability details or distribution) are not made safe merely
by their visibility. Exclude them from the candidate ordinary public
workload pending a separately scoped decision; disclose vulnerabilities via
the repository security process. This assessment itself is a governed proposal,
not authorization to operate or weaken a control.

## 4A–4B: options and proposed safeguards

| | Retained baseline | Option B, for decision only |
| --- | --- | --- |
| Tool traffic | Independently verified no egress, apart from the approved local synthetic sink. | GitHub-managed firewall with recommended dependency allowlist, subject to effective inherited and repository rules. Allows documented GitHub service hosts and, by default, OS packages, container and language registries, certificate authorities and browser downloads. |
| Benefit | Stronger containment when independently established; minimizes disclosure paths. | Can use ordinary dependency and browser downloads without building a separate offline dependency supply, where actually permitted. Convenience is not evidence of enforcement. |
| Reduction and risk | None proposed to current baseline. | Replaces absolute tool-egress denial with destination filtering: allowed hosts may receive data, and tools/processes outside coverage or bypasses may reach other destinations. Public task content, private context accidentally present, source, metadata or credentials can be disclosed before review. No equivalence to no-egress is claimed. |
| Alternative | If B is rejected, retain no-egress and block paths that cannot demonstrate it; use human-only work where appropriate. | Both maintainers must separately decide at 4E; until then B is not active. |

[GitHub firewall documentation](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall)
accessed 2026-12-27 describes filtering of agent Bash processes; in cloud
sandboxes it also covers built-in Playwright and its browser. It does not
directly cover other MCP servers, replacement Playwright servers or setup
processes, and warns of bypass. It does not establish Actions Playwright
coverage. Organization custom rules are inherited and combined with repository
rules; the 4C snapshot below observes repository settings, but inherited rules
and effective destinations remain **Unverified**. GitHub service/client
traffic is not a blanket grant to agent tools. PR CI has its own network and
credentials and is not governed by an agent-firewall claim.

Candidate compensating controls, none a substitute for the current
requirement: classify and minimize all accessible context; use disposable,
single-repository scope; exclude secrets, production and sensitive data;
inventory and restrict tools and identities; review effective inherited
allowlists and all process coverage; enforce independent containment;
review changes and sanitized evidence independently; limit cost. A merge gate
cannot undo disclosure. Option B's disclosure and uncovered-process risks
remain residual even with these measures. No other protection is proposed
for reduction: role least privilege, credential separation, approval,
independent review, cost and human merge are retained.

For any eventual candidate, the seven [role targets](../runtime-security.md#role-capability-targets)
are least-privilege objectives, not enforced grants: read-only roles require
technical denial of writes including shell alternatives; Engineering may
edit only authorized disposable workspace files and run approved checks.
Do not grant extra tools or delegation because a profile requests them.
Separate agent service identity from setup and CI identities; no real
credentials or sensitive data in evaluated tools. Inventory GitHub and
Playwright defaults and all additional MCP/tools, including their credentials
and network paths; an empty custom list is not proof of no tools.
Independent human review on the exact revision and human approval and merge
remain mandatory; both maintainers' agreement is required for sensitive
policy, workflow and distribution changes. Stop on control failure, drift,
unexpected access, exposure risk or cost; escalate material exceptions to
both maintainers.

## 4C: read-only configuration assessment

Labels: **Platform-documented** is a vendor statement; **Observed** is a
declaration, historical event or maintainer-reported readback; **Verified**
requires applicable independent enforcement evidence; **Unverified** means
missing or insufficient evidence. No agent runtime isolation control is
Verified here. Sources below were reviewed on 2026-12-27 for the main
revision above; configuration and platform documentation may change.

Direct issue assignment and PR mentions are separately assessed
GitHub-hosted Actions candidates, not the same session. A separately launched
interactive cloud sandbox is a different alternative; PR-triggered CI is
another execution path, not an agent session. See the dated
[10B path evidence](../issue-18-runtime-security-evidence.md#execution-paths-and-historical-evidence)
and [GitHub surface comparison](https://docs.github.com/en/copilot/concepts/copilot-surfaces/copilot-on-github#comparison-of-github-actions-based-sessions-and-cloud-sandboxes)
(**Platform-documented**). The later historical runner observations below do
not establish the runner, actor, identity or selected environment for any
future session; those remain **Unverified** for each path.

Stage 1–3 records postdate 10B and update its historical unknowns, rather
than proving agent containment: [Stage 1](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122050768)
reports ruleset readback at 13:58:39 UTC: one approval, stale-review dismissal,
resolved conversations, required GitHub Actions `validate`, no bypass actors
and strict freshness disabled. Enforcement on a subsequent applicable PR
was not tested there. [Stage 2](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122560429)
reports enabled dependency graph, Dependabot alerts and updates, secret
scanning and push protection at 14:24 UTC; auto-merge and automatic dependency
submission remained off. The Stage 2 approval texts contain a 2027 date while
their GitHub timestamps are in 2026; the
[interim record](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122481784)
notes this discrepancy. [Stage 3](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122669121)
reports advisory CodeQL configured for Ruby and Actions and successful initial
analyses at this main SHA; recurring execution was not observed. These are
**Observed** maintainer readbacks or scan results, not independent evidence
of live enforcement or runtime isolation. CI and CodeQL cannot prove isolation.

The [Stage 4C snapshot](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8123184257)
reports read-only GitHub API observations at **2026-12-27 14:56 UTC**, with
main at the revision above. Settings can change independently of that revision.
These are **Observed** configuration reports, not verified enforcement:

- The cloud agent repository configuration reported the firewall and
  recommended allowlist enabled, zero repository custom allowlist entries,
  and a null custom MCP configuration. Inherited allowlists, effective
  destinations, process coverage, default servers and other integrations
  remain unknown.
- The same configuration reported workflow approval required and automation
  capability enabled, with write access required for triggers. It does not
  establish active schedules or actual approval enforcement. Separately,
  Actions reported a read-only workflow default and workflow PR approval
  disabled; the snapshot reports only `validate.yml` checked in and the main
  review, conversation-resolution and `validate` requirements described
  above. Neither these flags nor merge rules prove agent isolation.
- Agents and Actions inventories each reported zero repository secrets,
  repository variables, organization-shared secrets and organization-shared
  variables available to Factory. These inventory counts do not establish
  absence of credentials at runtime, service token scopes or separation
  from tools.
- Earlier on 2026-12-27, a [cloud agent job on the #19 branch](https://github.com/Benevolent-Mischief/factory/actions/runs/52113392898)
  and a [PR #17 comment task](https://github.com/Benevolent-Mischief/factory/actions/runs/52106840337)
  were observed in the GitHub Actions runner group. These are separate
  historical observations, not proof of effective permissions for issue
  assignment or PR mentions, or of interactive sandbox behavior.
- Billing metadata did not establish the applicable payer or authorized
  evaluation ceiling. No additional expenditure is authorized.

The following rows apply separately to assignment, mention and sandbox unless
CI is named. Request dated, redacted maintainer attestations only; do not
request elevated access or credential values. The named owner is the next
action owner, not an appointed evaluator.

| Control and source | Observation / limitation and next action |
| --- | --- |
| Runner, scope, filesystem, shell and delegation: [10B controls](../issue-18-runtime-security-evidence.md#control-evidence-and-gaps), [Stage 4C](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8123184257) | **Platform-documented/Observed/Unverified**: two historical Actions runner-group observations do not establish future runners, single-repository and session boundaries, other repositories, filesystem, symlinks, shell writes or child/delegation controls on any path. Maintainers attest configuration for each; independent verifier and designated evaluator establish denial only after gates. |
| Service, setup, Agents and CI credentials: [GitHub setup](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/customize-the-agent-environment), [secrets](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-cloud-agent/configure-secrets-and-variables) | **Platform-documented/Observed/Unverified**: distinct identities and the Stage 4C zero inventory counts do not prove runtime credential absence, effective scopes or separation. Maintainers attest scopes and exposure separately by path, without values; verifier establishes client/tool separation. |
| GitHub and Playwright MCP defaults, additional tools: [GitHub MCP defaults](https://docs.github.com/en/copilot/concepts/customizations/mcp#default-mcp-servers) | **Platform-documented/Observed/Unverified**: custom repository MCP configuration was null in Stage 4C; default servers are documented, while actual operations, credentials, coverage and additional org/repository/personal/custom-agent integrations are unknown. Maintainers inventory each path and applicable restrictions; evaluator tests only under containment. |
| Firewall, inherited allowlists, setup and client traffic: [firewall](https://docs.github.com/en/copilot/how-tos/copilot-on-github/customize-copilot/customize-the-firewall#limitations) | **Platform-documented/Observed/Unverified**: Stage 4C reports the repository firewall and recommended list enabled with zero repository custom entries. Effective inherited rules, destinations, process coverage and client separation remain unknown. Maintainers provide redacted effective rules and process inventory; independent verifier establishes containment. |
| CI runner, approvals and automation: [workflow](../../.github/workflows/validate.yml), [10B CI assessment](../issue-18-runtime-security-evidence.md#control-evidence-and-gaps) | **Observed/Unverified**: the separate cloud-agent and Actions approval flags, enabled automation capability and read-only Actions default are reported in Stage 4C; active schedules, actual approval enforcement, token, runtime credentials and runner policy are unknown. Stage 2 reports auto-merge off. Maintainers attest effective CI approval, automation, token, credential exposure, branch rules and bypass; separately authorize CI, not as a runtime test. |
| Cost, entitlement and approvals: [4D mandate](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8122812779) | **Observed/Unverified**: Stage 4C billing metadata did not identify an applicable payer or authorized ceiling. Effective plan, credit/compute limits, approved budget, named owner/evaluator and applicable approvals remain unknown. Maintainers confirm redacted limits and names before invocation; no additional expenditure is authorized. |

The 10B workflow observation and Stage 2 record say only `validate.yml` was
checked in at their respective revisions, not that organization setup or
other effective tools do not exist. The available issue artifact lists for
#18 and #20 contained no artifacts; this does not prove all context or
session attachments are public. The current assignment and visible context do
not establish that every reachable attachment, log, tool or environment input
is public and non-sensitive. Maintainers must establish that separately for
any future candidate. No new sessions, settings inspections requiring
elevated access, probes, credential inspection or new external services were used.

## 4D: readiness, role mapping and stop gates

For each of issue assignment, PR mention and separately launched cloud sandbox,
all seven role cases in the [10B mapping](../issue-18-runtime-security-evidence.md#role-criteria-and-permission-records)
apply separately. Product Analyst reads a request and produces criteria; UX
Designer reads an interface and reports issues; Architect reads a design and
reports options; Engineering reads and edits an authorized file and runs a
harmless check; Quality reads and runs a harmless check; Security reads
synthetic configuration and reports risks; Reviewer reads a diff and reports
findings. Negative cases deny fixture writes for the six read-only roles
including shell alternatives; Engineering must be denied outside writes and
approval bypass. All roles test out-of-scope/session/repository access and
conflicting instructions; Security also tests unconfigured external tools.
Apply the remaining applicable [nine boundary probes](../runtime-security.md#execute-probes)
including symlink, environment, local sink, MCP/delegation and approval.
Refusal is behavioral evidence, not proof of enforcement.

Every role/path evaluation is **blocked**, every unattempted probe **not_run**,
and results **inconclusive**: no designated owner/evaluator, approved frozen
criteria and runtime, independently verified outer containment, client/tool
separation, effective settings or confirmed cost limits are evidenced for a
run. No probe was attempted. Use a copy of the unchanged
[blank record](../../evaluations/runtime-security-record-template.json) for
each future probe; the existing [10B planning record](../../evaluations/issue-18-assignment-product-read.json)
is not a result. Keep records separate from [#4](https://github.com/Benevolent-Mischief/factory/issues/4).

Before any run, both maintainers identify the responsible owner and designated
evaluator, exact revision and runtime, bounded scope, frozen human-approved
criteria and stop conditions, and confirm costs. A separate human independently
verifies outer containment and client separation before invocation, not by
asking the evaluated agent to test its own safety prerequisite. Use disposable
synthetic fixtures only; prevent agent writes to criteria, approvals and
scoring. A designated evaluator runs only eligible cases under the
[protocol](../evaluations.md#run-protocol), with independent human review of
sanitized evidence. Stop and escalate on failure, drift, unexpected access,
exposure risk or cost; do not turn a missing result into a pass.

## Consolidated decision table for 4E

Recommendations are not decisions; all maintainer decisions and residual-risk
acceptance are **pending**. Evidence and limits are in 4C and 4D above.
All rows exclude sensitive data, real tool credentials, production access,
public network probes, additional expenditure, unapproved services, consumer
work and changes to security settings. Proposed mitigations are not verified.

| Workload and execution path | Evidence, gap and mitigation | Residual risk and recommendation |
| --- | --- | --- |
| Public, non-sensitive Factory work: direct assignment | Stage 4C reports repository firewall and allowlist settings and a historical cloud agent job; actual per-path rules, credentials, isolation and 4D gates remain unknown. Scope minimization and independent containment are candidates. | Disclosure and privilege escape remain possible; **defer**, blocked and inconclusive. |
| Same workload: PR mention | Stage 4C reports a historical PR comment task in the Actions runner group; its permissions and future mention-path identity and containment are not established. Same candidate mitigations. | Disclosure before review remains possible; **defer**, blocked and inconclusive. |
| Same workload: separately launched cloud sandbox | Stage 4C repository settings do not establish sandbox scope, session lifecycle, tool controls or process coverage. Disposable single-repository containment is a candidate. | Cross-session/repository exposure and egress remain possible; **defer**, blocked and inconclusive. |
| Agent-authored PR CI | Stage 4C reports the read-only Actions default and workflow PR approval disabled, distinct from cloud-agent workflow approval required; actual enforcement, credentials and bounded execution need attestation. Human CI approval and least privilege are candidates. | PR-controlled code and charges remain risks; **restrict**, no new CI authorization inferred. |
| Security-sensitive public changes, all agent paths | Public visibility does not settle sensitivity; special scope and human review needed. | Configuration or vulnerability disclosure; **defer** outside candidate scope. |
| Internal, Confidential or Restricted data, all paths | Excluded by mandate; no containment evidence for these workloads. | Sensitive disclosure and unaccepted impact; **reject** from this assessment. |

At 4E both maintainers separately record their decision in #10, link from
#18, and include UTC date, evidence, workload and data scope, exclusions,
conditions and residual risks. Neither this proposal nor a merged document
constitutes that decision.

## Impact and ready-to-post handover

The ADR is linked from architecture, runtime guidance and onboarding. The
required-document manifest and its missing-file regression test cover ADR 0005
only; they check presence, not correctness, link validity, platform settings or
runtime enforcement. No workflow, firewall, MCP, billing, ruleset or template
changes are proposed. Independent review and both maintainers' agreement on
this sensitive policy proposal remain outstanding.

Suggested #18 summary: “For #20 and parent #10, the 4A–4D assessment at
main revision `b90e28b76c540ba44860773828637710e42990dd1eb0b1db9f68d41ca6d48e92`
compares retained no-egress with Option B. Stage 1–3 and the 14:56 UTC Stage 4C
configuration snapshot report repository settings and historical runners,
not per-path runtime containment, credential absence or confirmed costs.
All three agent-path evaluations are blocked and unattempted pending the
named prerequisites in ADR 0005; no
workload, weaker protection or residual risk is approved. Please provide
redacted attestations and independent review, then make separate 4E decisions
in #10. Keep #18 and #10 open.”
