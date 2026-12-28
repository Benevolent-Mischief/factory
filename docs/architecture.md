# Architecture

## Purpose

This repository is a small, GitHub-native foundation for repeatable software work under human governance. It supplies explicit role contracts, lightweight skills, documentation, templates, and checks. It is not a custom orchestration platform and does not itself execute agent roles.

## Components and boundaries

- **People** decide authority, priorities, scope, approvals, and merge readiness.
- **GitHub Issues** hold requests, scope, decisions, risks, and handoff context.
- **Role contracts** define expected contributions and limits. Human coordinators assign and sequence them.
- **Pull requests** hold proposed changes, review discussion, and revision-specific evidence.
- **GitHub Actions** runs bounded, deterministic repository validation. Workflows use minimal read-only permissions, pinned external actions, and no secrets.
- **Skills and templates** standardize repeatable tasks without creating authority or bypassing review.

There is no cross-repository inheritance or automatic profile discovery. If a consumer later adopts this material, reviewed copies must record the source full commit SHA and document local adaptations. A shared reusable workflow is deferred until an immutable reviewed revision and consumer behavior have been tested.

The proposed [hybrid team execution decision](adr/0003-hybrid-team-execution.md) describes how a human coordinator may combine role contributions while preserving independent review and governance.

The proposed [GitHub-native execution baseline](adr/0004-github-native-execution.md) adds a platform-native-first principle without changing ADRs 0001–0003. It does not establish that any cloud-agent setting is enabled or that runtime controls have been verified; issue #10 remains the operational validation gate.

The [risk-based runtime security assessment](adr/0005-risk-based-runtime-security.md) is historical. The [4E pilot policy proposal and activation records](public-factory-pilot.md) describe a conditional Factory-only exception; the current no-tool-egress requirement remains in force and no workload is activated.

The [GitHub-native evaluation proposal](adr/0006-github-native-evaluation.md) compares browser-operated designs and their unresolved security, scoring and cost gates. It authorises no execution or policy change.

## User-facing delivery path

1. A human scopes the request and identifies the Product Analyst, UX Designer, and Software Architect.
2. Those roles collaborate before implementation. Record the problem, user journeys and constraints, architecture, acceptance criteria, and unresolved questions on the issue.
3. The Engineering Agent implements only the agreed scope.
4. Quality Engineer and Security Engineer perform their applicable reviews; Code Reviewer independently examines the diff.
5. UX Designer reviews the actual implemented interface, not just a mock-up.
6. The pull request records revision-specific test and review evidence, gaps, and outstanding approvals. A human approves and merges under existing protection rules.

Any role may stop and escalate when authority, scope, safety, or required evidence is missing.
