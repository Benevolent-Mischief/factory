---
name: github-actions-hardening
description: Review GitHub Actions workflows for security risks when assessing workflow changes or permissions.
---

# Skill: GitHub Actions hardening review

## Purpose

Review GitHub Actions workflows for trust-boundary, permission, injection, secret-handling, and supply-chain risks.

## Steps

1. Enumerate triggers and identify whether each can access secrets, write permissions, or untrusted code.
2. Trace untrusted event values into shell commands, scripts, action inputs, and workflow outputs.
3. Check top-level and job permissions, secrets exposure, checkout behavior, and untrusted code execution.
4. Check external action references for full commit-SHA pinning and identify changes that require maintainers.
5. Report exact workflow locations, evidence, impact, and safe remediation options; leave changes for an authorized implementation request.

## Constraints

Do not change workflows, grant permissions, create secrets, or run untrusted code with elevated access as part of a review. AI review complements the repository's deterministic checks and independent human oversight; it is not a security gate or approval.

## Output

A scoped findings report with command and workflow evidence, unresolved uncertainty, and explicit escalation for material risks.

## Provenance

Adapted from `github/awesome-copilot:skills/github-actions-hardening/SKILL.md` at commit `72b50b3a8e3730d0d4f715cb8202740894414f74`. The upstream MIT notice is preserved in [the adoption license](../../../proposals/LICENSE-AWESOME-COPILOT.txt).
