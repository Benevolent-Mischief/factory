---
name: harness-engineering
description: Improve repository instructions and checks in response to evidenced recurring agent failures.
---

# Skill: Harness engineering

## Purpose

Turn verified, recurring agent failures into the smallest useful repository instruction, regression check, or review point.

## Steps

1. Inspect existing instructions, architecture, tests, and checks before proposing changes.
2. Record the observed failure and its evidence; separate verified facts from assumptions.
3. Prefer updating existing guidance or checks over adding parallel systems.
4. Make high-value rules enforceable with existing test and CI tools where practical.
5. Add a failure note only for a material or recurring issue, and link it to a prevention check or explicit manual review point.
6. Report files changed, checks run, unresolved risks, and how the change can be reviewed.

## Constraints

Do not introduce a custom orchestrator, paid service, dependency, workflow permission, or broad instruction copied without repository evidence. Harness improvements do not grant authority to change policy or protections.

## Output

A minimal, repository-specific improvement with reproducible evidence and known limitations.

## Provenance

Adapted from `github/awesome-copilot:skills/harness-engineering/SKILL.md` at commit `72b50b3a8e3730d0d4f715cb8202740894414f74`. The upstream MIT notice is preserved in [the adoption license](../../../proposals/LICENSE-AWESOME-COPILOT.txt).
