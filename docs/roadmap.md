# Factory roadmap

[Factory v1 was accepted](https://github.com/Benevolent-Mischief/factory/issues/32#issuecomment-8153539189) for human-governed, public, non-sensitive work in Factory. Start with the [README walkthrough](../README.md#your-first-change). The [readiness record](factory-v1-readiness.md) describes the operating limits.

## Factory v2 proposal

**Can a maintainer get a useful, independently reviewed result from one Copilot task entirely in GitHub, with no additional spending?** Start with that question before investing in automation or a full evaluation environment.

This is a draft for discussion. It grants no permission to run agents, change policy, create repositories, spend money or start consumer work. The pilot remains inactive. The [v1 security disposition](https://github.com/Benevolent-Mischief/factory/issues/18#issuecomment-8153546496) and [evaluation disposition](https://github.com/Benevolent-Mischief/factory/issues/4#issuecomment-8153548263) remain in effect.

### First decision — one requirements task

Use [E01](evaluation-scenarios.md#e01--requirements) as a paper walkthrough. A Product Analyst would turn a synthetic request into acceptance criteria. No submitted code needs to run. Map who supplies the input, what the role can access, how a reviewer receives the exact response and who accepts the result.

1. **Check feasibility first.** For direct issue assignment, identify the effective identity, tools, repository access, network boundaries, independent review and enforceable cost ceiling. Apply the [runtime requirements](runtime-security.md). The [ordinary public pilot proposal](public-factory-pilot.md) does not authorise scored evaluation.
2. **Make one decision.** If any prerequisite is missing, document the blocker and what evidence would change the decision. Stop there. If the gates are satisfied, seek separate maintainer authorisation for a single attempt with protected scoring and an independent evaluator.
3. **Measure usefulness if authorised.** Record the exact inputs and response, criterion-level results, elapsed time, review cycles, unplanned interventions and known usage. Record missing measurements as unknown. Have another authorised human accept or reject the result. Compare the effort with a human-led task where comparable evidence exists.

The first milestone ends with a documented decision to continue, revise or stop. One successful attempt would justify considering a repeat. It cannot establish general effectiveness, blind performance or technical isolation.

### Deferred work to revisit only when needed

| Question | Next step if justified |
| --- | --- |
| Can we trust role boundaries? | Independently verify permissions across the seven roles, including filesystem, shell, credentials, MCP, child processes and network access. Assess explicit PR follow-up separately from direct assignment. Keep permission tests separate from behavioural scores. |
| Can we keep attempts and scoring independent? | Assess [ADR 0006](adr/0006-github-native-evaluation.md) for disposable input-only repositories, variant separation, protected scoring, evidence retention and teardown. Check private repository protections and costs before provisioning. Account for prior exposure to public rubrics. |
| Can we safely evaluate submitted code? | Verify credential and network isolation, process-tree termination, bounded outputs and incomplete-result handling before executing submissions. Reserve E17 for when its full controls can be demonstrated. |
| Does Factory improve delivery? | Expand gradually toward the frozen E01–E17 baseline across 19 slots. Preserve blocked and incomplete results. Use [delivery measurements](evaluations.md#delivery-measurements) to compare revisions. Obtain fresh approvals before changing criteria. |
| Would unattended automation help? | Revisit interactive sandboxes and unattended execution separately only after repeated evidence of value, controls and cost. Preserve human approval and merge. |

These are options for later decisions. None reopens v1 or commits maintainers to delivering the entire list in v2.

## Later, only when separately approved

- Consider a static, synthetic-data SpeakerOps session catalogue as a pilot in its own repository. No SpeakerOps implementation is authorized here.
- Evaluate reviewed product-local copies of selected profiles or skills, each with full-SHA provenance and documented adaptations.
- Reconsider a cross-repository reusable workflow only after an immutable reviewed revision exists and consumer behavior is validated.

## Not included

- Custom orchestration platform, automated role execution, or inferred product-repository installation.
- Paid services, organization-billed automation, release, merge, or repository-settings changes.
- Claims of integration availability without verification from current official documentation.
