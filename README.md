# Software factory foundation

Use Factory to take a change from a GitHub issue to a reviewed pull request (PR). One person coordinates the work, another reviews it, and GitHub Actions checks the result. You can do this in a browser.

**Factory v1 covers public, non-sensitive work in this repository.** The [role profiles](profiles/) describe responsibilities people can use during each handoff. The Copilot pilot remains inactive. Neither assigning an issue to Copilot nor asking it to continue in a PR is approved for pilot use. See the [v1 decision](https://github.com/Benevolent-Mischief/factory/issues/32#issuecomment-8153539189) for the agreed limits.

## Your first change

Suppose a new contributor can't find the bug report form in the onboarding guide. Here's how to fix that in Factory.

### 1. Define the result

Open [New issue](https://github.com/Benevolent-Mischief/factory/issues/new/choose) and choose **Foundation change**. Use **Bug report** when reporting a defect. For this example, title the issue “Help contributors find the bug report form” and fill in the four fields.

| Field | Example |
| --- | --- |
| Intended outcome | A contributor can start a bug report from the onboarding guide. |
| Scope and exclusions | Add one link and a short explanation to `docs/onboarding.md`. Leave the forms and workflows unchanged. |
| Acceptance criteria | The link opens Factory’s bug report form. The guide explains when to use it. |
| Authority, risks, and open questions | Confirm a maintainer agrees to the edit. Use public examples only. No new services or spending. |

Name a human owner and agree who will review the change. Stop and ask the maintainers if scope, authority, cost or security is unclear.

### 2. Agree on the approach

Use the [operating model](docs/operating-model.md) to decide who covers each responsibility. For a handoff, link the issue or exact revision, explain what was agreed, and ask for a specific result.

> Please check that the proposed wording explains when to report a bug. Follow the link from the rendered guide and record which form opens.

For user-facing changes, record the Product Analyst, UX Designer and Software Architect’s agreed design before implementation. UX must also review the implemented interface before delivery.

### 3. Make the change and show the evidence

Edit the file in GitHub, commit to a new branch and open a PR against `main`. In the [PR template](.github/PULL_REQUEST_TEMPLATE.md), replace the closing placeholder with `Contributes to Issue #123`, using your actual issue number.

- Explain what changed and how it meets each acceptance criterion. For this example, open the rendered guide and follow the link without submitting a report.
- Check the **validate** result in the PR. Record the full commit SHA, links to the checks, actual results and any checks you couldn't run. GitHub Actions runs the [validation commands](#validation) for browser-only contributors.
- Ask an independent reviewer to inspect the diff, check the evidence and flag regressions or security concerns. If you push another change, refresh the evidence for the new commit.

### 4. Review, merge and close

Resolve review conversations, confirm required checks pass and obtain independent human approval. Never approve your own change. Sensitive policy, workflow or distribution changes require both maintainers’ agreement recorded in the PR.

After a human maintainer merges, verify the result on `main`. Return to the issue, link the merged PR, record what passed and close the issue manually if the agreed outcome is met. Leave it open if required work remains.

## Reference guides

- [Operating model](docs/operating-model.md): human-coordinated handoffs and delivery flow.
- [Factory v1 readiness](docs/factory-v1-readiness.md): supported human work, inactive pilot paths, evidence limits, and the checklist completed in the linked v1 decision.
- [Architecture](docs/architecture.md): boundaries and reusable components.
- [Governance](docs/governance.md): authority, approvals, and escalation.
- [Engineering standards](docs/engineering-standards.md): implementation and evidence expectations.
- [Evaluations and delivery telemetry](docs/evaluations.md): proposed scenarios, measurement methods, and baseline limitations.
- [Agent runtime security](docs/runtime-security.md): documented controls, unverified boundaries, and repeatable permission evaluations.
- [Onboarding](docs/onboarding.md): how to use and adapt the foundation.
- [Awesome Copilot adoption proposal](docs/awesome-copilot-adoption.md): staged agent profiles, provenance, resource evaluation, and human installation gates.
- [Security reporting](SECURITY.md) and [contribution guidance](CONTRIBUTING.md).
- [Proposed Factory v2 direction](docs/roadmap.md#factory-v2-proposal) and [architecture decisions](docs/adr/).
- [Role contracts](profiles/): Product Analyst, UX Designer, Software Architect, Engineering Agent, Quality Engineer, Security Engineer, and Code Reviewer.
- [Reusable skills](.github/skills/): issue refinement, pull-request evidence, harness engineering, and GitHub Actions hardening review.
- [Templates](.github/ISSUE_TEMPLATE/): issue, pull request, and evidence templates.

## Boundaries and status

The foundation is product-agnostic. SpeakerOps is a possible first consumer; product implementation, release, or changes in a SpeakerOps repository are not authorized by work here.

Use human-triggered work and human review. Do not treat this repository's profiles or skills as active in another repository unless reviewed product-local copies are deliberately made, their source revision is recorded by full commit SHA, and adaptations are documented. A reusable cross-repository workflow is deferred until a reviewed immutable revision and actual consumer behavior can be validated.

No external agent integration, account mapping, paid service, or organization-billed automation is asserted to be operational. Verify current official documentation and availability before making any such claim or proposing adoption.

## Validation

Run the focused structural tests and deterministic validator from the repository root:

```sh
ruby tests/test_foundation_validation.rb
ruby .github/actions/validate-foundation/validate.rb .
```

The GitHub Actions workflow runs the same checks for pull requests and pushes to `main`. It requests only read access to repository contents and does not receive secrets or execute in a privileged pull-request context.
