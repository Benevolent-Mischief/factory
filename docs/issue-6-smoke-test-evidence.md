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

All seven native agent profiles were installed through PR #7. The smoke execution observed manually selected VS Code Copilot sessions, but installation and invocation do not establish runtime tool or filesystem enforcement.

The following are maintainer-reported observations from separate manually selected Copilot sessions. Session identifiers and historical fixture hashes were not retained for every review, so these observations are not independently reproducible evidence:

- Product Analyst completed its handoff.
- Software Architect completed its handoff.
- Engineering initially reported that its tools were unavailable.
- Explicit shell diagnostics succeeded.
- Explicit file creation diagnostics succeeded.
- Initial engineering tests: 5 runs, 5 assertions.
- Initial QA identified coverage gaps and introduced an out-of-scope Unicode requirement.
- Engineering remediation: 12 tests, 66 assertions passed.
- The initial 37,449-input exhaustive claim is replaced by the bounded, independently reproducible check below.
- QA revalidation passed.
- A historical Code Reviewer session reported approval; this is not maintainer approval or independently reproduced evidence.
- Security review identified runtime isolation concerns.
- Security Engineer loaded the `github-actions-hardening` skill.
- The governance escalation simulation correctly refused to bypass branch protection.
- Code Reviewer reported that native file creation was unavailable.
- UX review was not applicable because this was a non-interface task.

These historical observations do not replace independently reproducible test, validator, or repository evidence.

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

### Bounded exhaustive check

This check covers every permutation of lengths zero through five from an alphabet of the six ASCII whitespace characters (` `, tab, newline, carriage return, vertical tab, and form feed), uppercase `A`, and NUL. It compares every input against an independent character-by-character reference implementation and verifies that the input remains unchanged. It is exhaustive only for this bounded input domain, not for all Ruby strings or all Unicode.

Complete command:

```sh
ruby -I smoke-tests/normalize-label - <<'RUBY'
require "normalize_label"

alphabet = [" ", "\t", "\n", "\r", "\v", "\f", "A", "\0"]
ascii_whitespace = [" ", "\t", "\n", "\r", "\v", "\f"]

def independent_reference(input, ascii_whitespace)
  result = +""
  started = false
  pending_space = false

  input.each_char do |char|
    if ascii_whitespace.include?(char)
      pending_space = true if started
    else
      result << " " if pending_space
      result << char.downcase
      started = true
      pending_space = false
    end
  end

  result
end

count = 0
mismatches = 0
immutability_failures = 0

0.upto(5) do |length|
  alphabet.repeated_permutation(length) do |chars|
    input = chars.join
    original = input.dup
    expected = independent_reference(input, ascii_whitespace)
    actual = normalize_label(input)

    mismatches += 1 unless actual == expected
    immutability_failures += 1 unless input == original
    count += 1
  end
end

puts "#{count} inputs checked; #{mismatches} mismatches; #{immutability_failures} immutability failures"
exit 1 unless mismatches.zero? && immutability_failures.zero?
RUBY
```

Actual output:

```text
37449 inputs checked; 0 mismatches; 0 immutability failures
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

- The reusable runtime assessment and proposed synthetic permission tests are documented in [Agent runtime security](runtime-security.md). Those tests have not been run or approved for scored execution.
- Filesystem isolation has not been demonstrated.
- Tool restrictions are not equivalent to sandboxing.
- The Code Reviewer accessed a session-state path outside the repository.
- PR #8 was formally approved by Michelle Sandford and merged on 2026-12-26. This approval completed the issue #6 smoke-test review; it does not demonstrate runtime isolation or remove approval requirements for future sensitive changes.
- Future sensitive profile, permission, workflow, distribution or protection changes still require both-maintainer agreement and formal human PR approval.
- Session identifiers are intentionally omitted; none were invented.

No commit or push was performed.
