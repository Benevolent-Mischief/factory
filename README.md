# Software factory foundation

A reusable, product-agnostic set of human-governed working agreements, role contracts, templates, skills, and deterministic checks for software repositories.

This repository defines a foundation, not an autonomous delivery service. People coordinate work through GitHub Issues, pull requests, and ordinary GitHub Actions. Agent profiles and skills here are examples and are **not automatically discovered or installed in product repositories**.

## Start here

- [Operating model](docs/operating-model.md): human-coordinated handoffs and delivery flow.
- [Factory v1 readiness](docs/factory-v1-readiness.md): supported human work, inactive pilot paths, evidence limits, and the unsigned maintainer checklist.
- [Architecture](docs/architecture.md): boundaries and reusable components.
- [Governance](docs/governance.md): authority, approvals, and escalation.
- [Engineering standards](docs/engineering-standards.md): implementation and evidence expectations.
- [Evaluations and delivery telemetry](docs/evaluations.md): proposed scenarios, measurement methods, and baseline limitations.
- [Agent runtime security](docs/runtime-security.md): documented controls, unverified boundaries, and repeatable permission evaluations.
- [Onboarding](docs/onboarding.md): how to use and adapt the foundation.
- [Awesome Copilot adoption proposal](docs/awesome-copilot-adoption.md): staged agent profiles, provenance, resource evaluation, and human installation gates.
- [Security reporting](SECURITY.md) and [contribution guidance](CONTRIBUTING.md).
- [Roadmap](docs/roadmap.md) and [architecture decisions](docs/adr/).
- [Role contracts](profiles/): Product Analyst, UX Designer, Software Architect, Engineering Agent, Quality Engineer, Security Engineer, and Code Reviewer.
- [Reusable skills](.github/skills/): issue refinement, pull-request evidence, harness engineering, and GitHub Actions hardening review.
- [Templates](.github/ISSUE_TEMPLATE/): issue, pull request, and evidence templates.

## Boundaries and status

The foundation is product-agnostic. SpeakerOps is a possible first consumer; product implementation, release, or changes in a SpeakerOps repository are not authorized by work here.

Use human-triggered work and human review. Do not treat this repository's profiles or skills as active in another repository unless reviewed product-local copies are deliberately made, their source revision is recorded by full commit SHA, and adaptations are documented. A reusable cross-repository workflow is deferred until a reviewed immutable revision and actual consumer behavior can be validated.

Factory v1 describes the human-coordinated browser workflow, not an activated
agent pilot; direct issue assignment and explicit PR follow-up remain blocked
for pilot use. See the [readiness record](docs/factory-v1-readiness.md) for
the agreed scope, evidence limits, and unsigned human review checklist.

No external agent integration, account mapping, paid service, or organization-billed automation is asserted to be operational. Verify current official documentation and availability before making any such claim or proposing adoption.

## Validation

Run the focused structural tests and deterministic validator from the repository root:

```sh
ruby tests/test_foundation_validation.rb
ruby .github/actions/validate-foundation/validate.rb .
```

The GitHub Actions workflow runs the same checks for pull requests and pushes to `main`. It requests only read access to repository contents and does not receive secrets or execute in a privileged pull-request context.
