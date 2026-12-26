# Onboarding

## Using this foundation

1. Read the README, [AGENTS.md](../AGENTS.md), governance, operating model, and relevant role contracts.
2. Confirm repository scope, authority, acceptance criteria, and required human approvals.
3. Coordinate roles through an issue and PR; profiles here are contracts, not automatically installed agents.
4. For user-facing work, record Product, UX, and Architecture collaboration before implementation and UX review of the actual interface before delivery.
5. Use the issue, PR, and evidence templates. Record revision-specific outcomes and outstanding gaps.
6. Before any agent execution or adoption, follow [Agent runtime security](runtime-security.md); role contracts and tool declarations do not prove runtime isolation.

## Adopting in a product repository

Adoption is a later, deliberate, reviewed action. Copy only the needed material into the product repository after its maintainers approve. Record the source repository and full immutable commit SHA, list every local adaptation, and review those copies against local security and governance rules. Profiles and skills are not inherited automatically.

Do not claim a reusable workflow or external integration works in a consumer until its current official documentation and availability have been checked and the actual consumer behavior has been validated. A shared cross-repository workflow remains deferred.

## Reviewing proposed Copilot agents

The [Awesome Copilot adoption proposal](awesome-copilot-adoption.md) contains original no-tool agent drafts, proposed factory-specific permissions, and a human installation and smoke-test plan. Native agent installation and runtime behavior have not been verified. This PR proposes the four factory skills in a supported discovery location, but their discovery and invocation have not been verified. Neither agents nor skills are automatically inherited by a consumer.

## Local checks

Ruby is required for the foundation checks; no Ruby gems are needed:

```sh
ruby tests/test_foundation_validation.rb
ruby .github/actions/validate-foundation/validate.rb .
```

GitHub workflow status, independent review, and maintainer approval must be checked separately. Local test results do not stand in for them.
