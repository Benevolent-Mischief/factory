# ADR 0002: Least-privilege validation

- Status: Accepted
- Decision owners: repository maintainers

## Context

Foundation checks need to run on proposed changes without granting untrusted pull-request code authority or access to secrets.

## Decision

Use a bounded validation workflow for pull requests and pushes to `main`, with read-only `contents` permission, a verified full-SHA pin for the external checkout Action, no secrets, and no privileged pull-request trigger. Validation is deterministic and uses Ruby available on the runner; it adds no project dependency.

## Consequences

The workflow validates structure and tests but does not deploy, release, or prove human review. Workflow changes are sensitive and require both maintainers' agreement recorded in the PR before merge. Any broader permission needs separate justification and approval.
