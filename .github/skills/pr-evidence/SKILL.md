---
name: pr-evidence
description: Record revision-specific pull request checks, reviews, approvals, and outstanding gaps.
---

# Skill: Pull-request evidence

## Purpose

Make review evidence reproducible and explicit about what is and is not known.

## Steps

1. Record the exact commit SHA being reviewed.
2. List each relevant command or check, its actual result, and whether it ran locally or on GitHub.
3. Link review and interface evidence; for user-facing work, verify Product/UX/Architecture collaboration predates implementation and UX reviewed the actual interface before delivery.
4. State known limitations, failures, unavailable checks, missing approvals, and unresolved risks plainly.
5. Request independent review. Do not describe local tests as CI, checks as approval, or a proposed change as merged.
6. Ensure both maintainers' agreement is recorded before merge for sensitive policy, workflow, or distribution changes.

## Output

A revision-specific evidence record attached to the PR. It supports human review but does not grant approval or merge authority.
