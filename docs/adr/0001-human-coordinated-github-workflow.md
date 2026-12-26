# ADR 0001: Human-coordinated GitHub workflow

- Status: Accepted
- Decision owners: repository maintainers

## Context

The foundation needs reusable working agreements without creating an unreviewed automation platform or implying authority in consumer repositories.

## Decision

Coordinate role handoffs with people, GitHub Issues, pull requests, and ordinary Actions. Keep roles and skills as explicit contracts in this repository. Require human-triggered work, independent review, and human approval and merge under existing protections. Defer cross-repository reusable workflows until a reviewed immutable revision and tested consumer behavior exist.

## Consequences

Coordination is visible and reviewable but requires humans to assign roles and carry context. Consumers must deliberately copy and adapt material, recording its source full commit SHA and adaptations. No integration is considered operational without current official documentation and consumer validation.
