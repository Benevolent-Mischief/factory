# Engineering standards

## General

- Prefer the smallest complete change and established repository tools.
- Make requirements and acceptance criteria testable. Keep behavior deterministic where practical.
- Add or update focused tests for changed behavior. Run relevant tests and validation before requesting review.
- Record commands, revision, outcomes, and known gaps. Do not describe unrun checks as passing.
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
