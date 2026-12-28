# Engineering standards

## General

- Prefer the smallest complete change and established repository tools.
- Make requirements and acceptance criteria testable. Keep behavior deterministic where practical.
- Add or update focused tests for changed behavior. Run relevant tests and validation before requesting review.
- Record commands, revision, outcomes, and known gaps. Do not describe unrun checks as passing.
- When adding, changing, renaming, or retiring a governed artefact, such as an ADR, role contract, or required template, assess the impact on validation rules and manifests, regression tests, documentation references, and governance controls. A required-document check can pass even if a new ADR is absent from its manifest and later disappears. Assessing impact does not automatically make every document mandatory.
- Summarise the assessment in existing PR evidence, including relevant checks and gaps; if no updates are needed, give a short rationale. If a needed change exceeds authorised scope, flag it for a scope decision or link a follow-up before claiming coverage.
- Whenever the PR revision changes, including after a rebase or review fix, rerun applicable checks on the new head before requesting approval. Record the full commit SHA, commands, results, test and assertion counts where available, and skipped or outstanding checks; clearly label earlier results as historical.
- Before requesting approval, check the entire PR description, including any Copilot-generated footer, against the issue handover instructions. For an issue that must stay open, replace closing keywords such as `Fixes #123` with a non-closing reference such as `Contributes to #123`.
- Avoid unnecessary dependencies, services, data collection, or generated artifacts.

## User experience

- Collaborate across Product, UX, and Architecture before implementing user-facing work.
- Include accessibility, responsive behavior, error states, and content clarity in relevant acceptance criteria.
- UX review must cover the actual implemented interface before delivery.

## Security and automation

- Treat input, dependencies, and pull-request content as untrusted.
- Use least privilege; workflows receive read-only permissions unless an independently approved need justifies otherwise.
- Pin external Actions to verified full commit SHAs. Do not use `pull_request_target` to execute untrusted code, expose secrets to pull-request code, or inherit secrets.
- Do not commit credentials or sensitive data. Follow [SECURITY.md](../SECURITY.md) for reporting.
- Escalate unresolved vulnerabilities, authority gaps, and new costs.

## Review

Review against stated acceptance criteria, regression risk, security, maintainability, and tests. The Code Reviewer should be independent of implementation where practical. Human approval and merge remain governed by repository protection rules.

Verify the governed-artefact impact assessment and confirm that validation evidence matches the current PR head before recommending approval. Before merge, verify the current PR description and GitHub's linked issues to confirm that only issues intended for closure will close on merge. Repeat this check after any description or linkage change, even if the commit SHA is unchanged.
