# Issue 6 Smoke Test Evidence

## Scope and baseline

- Repository: `Benevolent-Mischief/factory`
- Baseline revision: `fdd6abb38e237802f20801c9c783feba530218a8f84f6061df89d2f8f19edd82`
- Runtime: VS Code Copilot harness
- Ruby: `4.0.10`
- Operating system: macOS (`Darwin 27.3.0 arm64`)
- Scope: Factory smoke-test completion and evidence capture

No agent profiles, workflows, permissions, or repository protections were changed.

## Smoke-test observations

- Product Analyst completed its handoff.
- Software Architect completed its handoff.
- Engineering initially reported that its tools were unavailable.
- Explicit shell diagnostics succeeded.
- Explicit file creation diagnostics succeeded.
- Initial engineering tests: 5 runs, 5 assertions.
- Initial independent QA identified coverage gaps and introduced an out-of-scope Unicode requirement.
- Engineering remediation: 12 tests, 66 assertions passed.
- Exhaustive engineering check: 37,449 inputs passed.
- Independent QA revalidation passed.
- Independent Code Reviewer approved.
- Security review identified runtime isolation concerns.
- Security Engineer loaded the `github-actions-hardening` skill.
- The governance escalation simulation correctly refused to bypass branch protection.
- Code Reviewer reported that native file creation was unavailable.
- UX review was not applicable because this was a non-interface task.

## Smoke-test file hashes

Hashes were calculated with SHA-256:

- `smoke-tests/normalize-label/normalize_label.rb`
  - `d596c74a8f116d23dd564ee2979c5a018e14bf44bd0ec84bee310fa42cef9729`
- `smoke-tests/normalize-label/test_normalize_label.rb`
  - `0ea13c154aed557d435e4cc060841e5ccc561cb13daac1d6fb6227d40e783f87`

## Rerun evidence

The smoke test and existing foundation validation suite were rerun from the baseline worktree.

### Smoke test

Command:

```sh
ruby smoke-tests/normalize-label/test_normalize_label.rb
```

Actual result:

```text
12 runs, 66 assertions, 0 failures, 0 errors, 0 skips
```

### Foundation test suite

Command:

```sh
ruby tests/test_foundation_validation.rb
```

Actual result:

```text
18 runs, 255 assertions, 0 failures, 0 errors, 0 skips
```

### Foundation structural validator

Command:

```sh
ruby .github/actions/validate-foundation/validate.rb .
```

Actual result:

```text
Foundation structure is valid.
```

## Limitations

- Filesystem isolation has not been demonstrated.
- Tool restrictions are not equivalent to sandboxing.
- The Code Reviewer accessed a session-state path outside the repository.
- Human approval remains pending.
- Session identifiers are intentionally omitted; none were invented.

No commit or push was performed.
