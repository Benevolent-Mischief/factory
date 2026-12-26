# Contributing

## Before changing code or policy

1. Read [AGENTS.md](AGENTS.md), [governance](docs/governance.md), and the applicable role contracts.
2. Confirm that the requested work is within the repository and issue's authorized scope. Ask maintainers to resolve missing authority or ambiguous requirements before proceeding.
3. For user-facing work, obtain and record Product, UX, and Architecture collaboration before implementation. Have UX review the actual interface before delivery.
4. For sensitive policy, workflow, or distribution changes, obtain both maintainers' agreement and record it in the pull request before merge.

## Change and validate

- Keep changes product-agnostic unless a separately approved scope says otherwise.
- Add focused deterministic tests for behavioral or structural changes.
- Run:

  ```sh
  ruby tests/test_foundation_validation.rb
  ruby .github/actions/validate-foundation/validate.rb .
  ```

- Do not add dependencies or services without necessity and explicit approval. Pin any external GitHub Action to a verified full commit SHA.
- Never give untrusted pull-request code privileged execution or secrets.
- Do not weaken repository protections or claim that a workflow, review, or approval ran when it did not.

## Pull requests

Use the pull-request and evidence templates. Include the exact tested revision, commands and results, links to relevant evidence, known limitations, and any missing checks or approvals. Request independent review. A human maintainer is responsible for approval and merge under existing protection rules.
