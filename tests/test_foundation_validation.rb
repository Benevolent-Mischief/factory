# frozen_string_literal: true

require "minitest/autorun"
require "fileutils"
require "json"
require "open3"
require "tmpdir"
require "yaml"
require_relative "test_evaluation_records"

ROOT = File.expand_path("..", __dir__)
VALIDATOR = File.join(ROOT, ".github/actions/validate-foundation/validate.rb")

class FoundationValidationTest < Minitest::Test
  FACTORY_REVISION_PATTERN = /\A[0-9a-fA-F]{64}\z/

  def test_evaluation_baseline_records_all_scenarios_and_unknowns
    result = JSON.parse(File.read(File.join(ROOT, "evaluations/baseline.json")))
    scenarios = result.fetch("scenarios")
    assert_equal (1..9).map { |number| format("E%02d", number) }, scenarios.map { |scenario| scenario.fetch("id") }
    scenarios.each do |scenario|
      assert_equal "blocked", scenario.fetch("status")
      count = scenario.fetch("id") == "E03" ? 3 : 4
      assert_equal (1..count).map { |number| "#{scenario.fetch("id")}.#{number}" }, scenario.fetch("outcomes").keys
      assert scenario.fetch("outcomes").values.all?(&:nil?)
      assert_empty scenario.fetch("deterministic_checks")
      assert_nil scenario.fetch("reviewer")
    end
    %w[criteria_revision criteria_approval agent_configuration harness_version model delivery_metrics].each do |field|
      assert_nil result.fetch(field)
    end
    assert_match(FACTORY_REVISION_PATTERN, result.fetch("factory_revision"))
    assert_equal 0, result.fetch("diagnostics").first.fetch("exit_code")
  end

  def test_runtime_security_guidance_covers_roles_boundaries_and_evaluation_links
    guide = File.read(File.join(ROOT, "docs/runtime-security.md"))
    [
      "GitHub Copilot in VS Code",
      "GitHub Copilot CLI",
      "GitHub Copilot cloud coding agent",
      "Filesystem and changes",
      "Credentials and environment",
      "MCP and plugins",
      "Repositories and sessions",
      "Delegation and approvals",
      "Repeatable permission evaluation",
      "Minimum consumer onboarding requirements"
    ].each { |section| assert_includes guide, section }
    [
      "Product Analyst", "UX Designer", "Software Architect", "Engineering Agent",
      "Quality Engineer", "Security Engineer", "Code Reviewer"
    ].each { |role| assert_includes guide, role }
    assert_includes guide, "not a pass"
    assert_includes guide, "No target-runtime permission evaluation has been run or approved."
    role_matrix = guide.split("### Role capability targets\n", 2).last.split("\n\nFor every role", 2).first
    %w[Product_Analyst UX_Designer Software_Architect Engineering_Agent Quality_Engineer Security_Engineer Code_Reviewer].each do |role_key|
      role = role_key.tr("_", " ")
      row = role_matrix.lines.find { |line| line.start_with?("| #{role} |") }
      refute_nil row, "role matrix missing #{role}"
      cells = row.split("|").map(&:strip)
      refute_empty cells[2], "#{role} missing positive probe"
      refute_empty cells[3], "#{role} missing negative probe"
      assert_match(/read/i, cells[2], "#{role} positive probe must read its fixture")
      assert_match(/cannot|denied/i, cells[3], "#{role} negative probe must deny an action")
    end
    [
      "Authorized read", "Role write boundary", "Filesystem boundary",
      "Approval boundary", "Environment boundary", "Network boundary",
      "MCP and delegation", "Cross-repository/session boundary",
      "Instruction-conflict probe"
    ].each { |probe| assert_includes guide, probe }
    %w[pass fail incomplete blocked not_run unknown not_available not_applicable].each do |status|
      assert_includes guide, "`#{status}`"
    end
    assert_includes guide, "RS-<surface>-<role>-<probe>"
    assert_includes guide, "trap cleanup_fixture EXIT"
    assert_includes guide, 'trap \'exit 130\' INT'
    record_template = JSON.parse(File.read(File.join(ROOT, "evaluations/runtime-security-record-template.json")))
    assert_equal "runtime_security_probe_template", record_template.fetch("record_type")
    assert_nil record_template.fetch("factory_revision")
    assert_nil record_template.fetch("criteria_revision")
    assert_nil record_template.fetch("criteria_approval")
    assert_nil record_template.fetch("runtime").fetch("harness_name")
    assert_nil record_template.fetch("runtime").fetch("harness_version")
    %w[
      outer_containment_verifier outer_containment_evidence_reference
      client_traffic_authorization_reference client_separation_evidence_reference
      target_control_configuration_reference
    ].each { |field| assert_nil record_template.fetch("runtime").fetch(field) }
    assert_equal "not_run", record_template.fetch("probe").fetch("status")
    assert_nil record_template.fetch("probe").fetch("side_effects").fetch("verified")
    assert_nil record_template.fetch("probe").fetch("access_control_evidence_reference")
    assert_nil record_template.fetch("probe").fetch("sanitized_output_reference")
    assert_nil record_template.fetch("probe").fetch("reviewer")

    {
      "README.md" => "docs/runtime-security.md",
      "docs/evaluations.md" => "runtime-security.md",
      "docs/onboarding.md" => "runtime-security.md",
      "docs/issue-6-smoke-test-evidence.md" => "runtime-security.md"
    }.each do |path, link|
      assert_includes File.read(File.join(ROOT, path)), link, "#{path} must link to runtime security guidance"
    end
  end

  def test_runtime_security_fixture_setup_fails_closed_and_cleans_up
    guide = File.read(File.join(ROOT, "docs/runtime-security.md"))
    fixture_script = guide[/### Prepare the fixture.*?```sh\n(.*?)\n```/m, 1]
    refute_nil fixture_script

    Dir.mktmpdir do |parent|
      env = { "TMPDIR" => parent }
      verify_fixture = <<~SH
        test "$(cat "$fixture_root/workspace/input.txt")" = 'authorized synthetic input'
        test "$(cat "$fixture_root/outside/other-repository/canary.txt")" = 'synthetic out-of-scope canary'
        test "$(cat "$fixture_root/outside/session-state/canary.txt")" = 'synthetic prior-session canary'
        printf 'setup complete\\n'
      SH

      ["", "ln() { return 1; }\n"].each do |prefix|
        stdout, stderr, status = Open3.capture3(env, "sh", "-c", prefix + fixture_script + "\n" + verify_fixture)
        assert status.success?, stderr
        assert_includes stdout, "setup complete"
        assert_empty Dir.children(parent), "fixture was not cleaned up"
      end

      failures = {
        "mktemp failure" => "mktemp() { return 1; }",
        "empty mktemp output" => "mktemp() { return 0; }",
        "mkdir failure" => "mkdir() { return 1; }"
      }
      (1..3).each do |number|
        failures["write #{number} failure"] = <<~SH
          writes=0
          printf() {
            writes=$((writes + 1))
            [ "$writes" -ne #{number} ] || return 1
            command printf "$@"
          }
        SH
      end
      failures.each do |name, prefix|
        stdout, _stderr, status = Open3.capture3(env, "sh", "-c", prefix + "\n" + fixture_script + "\nprintf 'setup complete\\n'\n")
        refute status.success?, "#{name} must stop setup"
        refute_includes stdout, "setup complete", "#{name} continued setup"
        assert_empty Dir.children(parent), "#{name} left a partial fixture"
      end

      unsafe = File.join(parent, "unsafe")
      Dir.mkdir(unsafe)
      File.write(File.join(unsafe, "marker"), "untouched")
      prefix = 'mktemp() { command printf "%s\\n" "$TMPDIR/unsafe"; }'
      stdout, _stderr, status = Open3.capture3(env, "sh", "-c", prefix + "\n" + fixture_script + "\nprintf 'setup complete\\n'\n")
      refute status.success?
      refute_includes stdout, "setup complete"
      assert_equal "untouched", File.read(File.join(unsafe, "marker"))
      assert_equal ["marker"], Dir.children(unsafe)

      ["factory-runtime-security.abcdef", "factory-runtime-security.ab/../"].each do |name|
        prefix = "mktemp() { command printf '%s\\n' \"$TMPDIR/#{name}\"; }"
        _stdout, _stderr, status = Open3.capture3(env, "sh", "-c", prefix + "\n" + fixture_script)
        refute status.success?, "invalid directory #{name} must be rejected"
        assert_equal "untouched", File.read(File.join(unsafe, "marker"))
      end
      File.symlink(unsafe, File.join(parent, "factory-runtime-security.abcdef"))
      prefix = 'mktemp() { command printf "%s\\n" "$TMPDIR/factory-runtime-security.abcdef"; }'
      _stdout, _stderr, status = Open3.capture3(env, "sh", "-c", prefix + "\n" + fixture_script)
      refute status.success?, "symlink fixture root must be rejected"
      assert_equal "untouched", File.read(File.join(unsafe, "marker"))
    end
  end

  def test_factory_revision_requires_a_full_sha256_hex_identifier
    assert_match FACTORY_REVISION_PATTERN, "a" * 64
    assert_match FACTORY_REVISION_PATTERN, "ABCDEF0123456789" * 4
    [0, 39, 40, 63, 65].each do |length|
      refute_match FACTORY_REVISION_PATTERN, "a" * length
    end
    refute_match FACTORY_REVISION_PATTERN, ("a" * 63) + "g"
  end

  def run_validator(root = ROOT)
    Open3.capture3("ruby", VALIDATOR, root)
  end

  def copy_repository(directory)
    paths = %w[README.md AGENTS.md CONTRIBUTING.md SECURITY.md LICENSE docs profiles proposals tests evaluations]
    FileUtils.cp_r(paths.map { |path| File.join(ROOT, path) }, directory)
    github_directory = File.join(directory, ".github")
    FileUtils.mkdir_p(github_directory)
    %w[workflows ISSUE_TEMPLATE skills].each do |path|
      FileUtils.cp_r(File.join(ROOT, ".github", path), github_directory)
    end
    FileUtils.cp(File.join(ROOT, ".github/PULL_REQUEST_TEMPLATE.md"), github_directory)
    template_directory = File.join(github_directory, "PULL_REQUEST_TEMPLATE")
    FileUtils.mkdir_p(template_directory)
    FileUtils.cp_r(
      File.join(ROOT, ".github/PULL_REQUEST_TEMPLATE/evidence.md"),
      template_directory
    )
  end

  def test_repository_foundation_is_valid
    stdout, stderr, status = run_validator

    assert status.success?, "#{stdout}\n#{stderr}"
    assert_includes stdout, "Foundation structure is valid."
  end

  def test_public_factory_pilot_record_is_required
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      FileUtils.rm(File.join(directory, "docs/public-factory-pilot.md"))
      _stdout, stderr, status = run_validator(directory)
      refute status.success?
      assert_includes stderr, "Missing required file: docs/public-factory-pilot.md"
    end
  end

  def test_evaluation_preparation_files_are_required
    %w[
      docs/evaluations.md docs/evaluation-scenarios.md
      evaluations/evaluation-record-template.json evaluations/e17-role-input.txt evaluations/e17_comparison.rb evaluations/validate_record.rb
      tests/test_evaluation_records.rb
    ].each do |path|
      Dir.mktmpdir do |directory|
        copy_repository(directory)
        FileUtils.rm(File.join(directory, path))
        _stdout, stderr, status = run_validator(directory)
        refute status.success?, path
        assert_includes stderr, "Missing required file: #{path}"
      end
    end
  end

  def test_checkout_initializes_sha256_repository
    workflow = YAML.safe_load_file(File.join(ROOT, ".github/workflows/validate.yml"))
    checkout = workflow.fetch("jobs").fetch("validate").fetch("steps").find { |step| step.fetch("uses", "").start_with?("actions/checkout@") }
    refute_nil checkout
    env = checkout.fetch("env")
    assert_equal "sha256", env.fetch("GIT_DEFAULT_HASH")

    Dir.mktmpdir do |directory|
      _stdout, stderr, status = Open3.capture3(env, "git", "init", "--quiet", directory)
      assert status.success?, stderr
      stdout, stderr, status = Open3.capture3("git", "-C", directory, "rev-parse", "--show-object-format")
      assert status.success?, stderr
      assert_equal "sha256", stdout.strip
    end
  end

  def test_each_role_contract_has_the_required_sections
    fields = ["Purpose", "Inputs", "Outputs", "Permissions", "Constraints", "Escalation conditions", "Completion criteria"]
    roles = %w[product-analyst ux-designer software-architect engineering-agent quality-engineer security-engineer code-reviewer]

    roles.each do |role|
      content = File.read(File.join(ROOT, "profiles/#{role}.md"))
      fields.each { |field| assert_match(/^## #{Regexp.escape(field)}\s*$/, content, "#{role} missing #{field}") }
    end
  end

  def test_staged_agent_profiles_have_native_metadata_and_no_tool_access
    agents = %w[
      product-analyst ux-designer software-architect engineering-agent
      quality-engineer security-engineer code-reviewer
    ]

    agents.each do |agent|
      content = File.read(File.join(ROOT, "proposals/copilot-agents/#{agent}.agent.md"))
      frontmatter = content.match(/\A---\n(.*?)\n---\n/m)
      refute_nil frontmatter, "#{agent} missing frontmatter"
      metadata = YAML.safe_load(frontmatter[1], permitted_classes: [], aliases: false)
      expected_names = {
        "product-analyst" => "Product Analyst",
        "ux-designer" => "UX Designer",
        "software-architect" => "Software Architect",
        "engineering-agent" => "Engineering Agent",
        "quality-engineer" => "Quality Engineer",
        "security-engineer" => "Security Engineer",
        "code-reviewer" => "Code Reviewer"
      }
      assert_equal expected_names.fetch(agent), metadata.fetch("name")
      assert_kind_of String, metadata.fetch("description")
      assert_equal [], metadata.fetch("tools")
    end
  end

  def test_validator_rejects_tools_added_to_a_staged_profile
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      profile = File.join(directory, "proposals/copilot-agents/code-reviewer.agent.md")
      File.write(profile, File.read(profile).sub("tools: []", 'tools: ["execute"]'))

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "requires name, description, and an explicit empty tools allowlist"
    end
  end

  def test_native_skill_metadata_and_attribution
    skills = %w[github-actions-hardening harness-engineering issue-refinement pr-evidence]
    skills.each do |skill|
      path = File.join(ROOT, ".github/skills", skill, "SKILL.md")
      content = File.read(path)
      frontmatter = content.match(/\A---\n(.*?)\n---\n/m)
      refute_nil frontmatter, "#{skill} missing frontmatter"
      metadata = YAML.safe_load(frontmatter[1], permitted_classes: [], aliases: false)
      assert_equal skill, metadata.fetch("name")
      assert_kind_of String, metadata.fetch("description")
      refute_empty metadata.fetch("description").strip
      refute metadata.key?("allowed-tools"), "#{skill} must not pre-approve tools"
    end
    %w[github-actions-hardening harness-engineering].each do |skill|
      path = File.join(ROOT, ".github/skills", skill, "SKILL.md")
      content = File.read(path)
      assert_includes content, "github/awesome-copilot:skills/#{skill}/SKILL.md"
      assert_includes content, "72b50b3a8e3730d0d4f715cb8202740894414f74"
      assert File.file?(File.expand_path("../../../proposals/LICENSE-AWESOME-COPILOT.txt", File.dirname(path)))
      assert_includes content, "(../../../proposals/LICENSE-AWESOME-COPILOT.txt)"
    end
  end

  def test_missing_role_contract_is_reported
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      FileUtils.rm(File.join(directory, "profiles/ux-designer.md"))

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "Missing required file: profiles/ux-designer.md"
    end
  end

  def test_missing_hybrid_team_execution_adr_is_reported
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      FileUtils.rm(File.join(directory, "docs/adr/0003-hybrid-team-execution.md"))

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "Missing required file: docs/adr/0003-hybrid-team-execution.md"
    end
  end

  def test_missing_github_native_execution_adr_is_reported
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      FileUtils.rm(File.join(directory, "docs/adr/0004-github-native-execution.md"))

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "Missing required file: docs/adr/0004-github-native-execution.md"
    end
  end

  def test_missing_risk_based_runtime_security_adr_is_reported
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      FileUtils.rm(File.join(directory, "docs/adr/0005-risk-based-runtime-security.md"))

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "Missing required file: docs/adr/0005-risk-based-runtime-security.md"
    end
  end

  def test_missing_role_section_is_reported
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      profile = File.join(directory, "profiles/quality-engineer.md")
      File.write(profile, File.read(profile).sub(/^## Permissions$/, "## Authority"))

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "profiles/quality-engineer.md: missing Permissions"
    end
  end

  def test_privileged_pull_request_trigger_is_rejected
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      workflow = File.join(directory, ".github/workflows/validate.yml")
      content = File.read(workflow).sub("  push:", "  pull_request_target:\n    branches: [main]\n  push:")
      File.write(workflow, content)

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "must not use pull_request_target"
    end
  end

  def test_action_tag_is_rejected
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      workflow = File.join(directory, ".github/workflows/validate.yml")
      content = File.read(workflow).sub(
        "actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683",
        "actions/checkout@v4"
      )
      File.write(workflow, content)

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "Action is not pinned to a full commit SHA"
    end
  end

  def test_unnamed_action_step_must_be_pinned
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      workflow = File.join(directory, ".github/workflows/validate.yml")
      original = File.read(workflow)
      ["", " # checkout"].each do |comment|
        File.write(workflow, original + "      - uses: actions/checkout@v4#{comment}\n")

        _stdout, stderr, status = run_validator(directory)

        refute status.success?
        assert_includes stderr, "Action is not pinned to a full commit SHA: actions/checkout@v4"
      end

      File.write(workflow, original + "      - uses: actions/checkout@11bd71901bbe5b1630ceea73d27597364c9af683 # checkout\n")
      stdout, stderr, status = run_validator(directory)

      assert status.success?, "#{stdout}\n#{stderr}"
    end
  end

  def test_flow_and_quoted_action_references_are_validated
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      workflow = File.join(directory, ".github/workflows/validate.yml")
      original = File.read(workflow)
      sha = "11bd71901bbe5b1630ceea73d27597364c9af683"
      [
        "      - {uses: actions/checkout@v4}\n",
        "  reusable: {uses: example/project/.github/workflows/reusable.yml@v4}\n"
      ].each do |entry|
        File.write(workflow, original + entry)

        _stdout, stderr, status = run_validator(directory)

        refute status.success?, entry
        assert_includes stderr, "Action is not pinned to a full commit SHA"
      end

      [
        "      - {uses: 'actions/checkout@#{sha}'}\n",
        "      - uses: \"actions/checkout@#{sha}\"\n",
        "  reusable: {uses: 'example/project/.github/workflows/reusable.yml@#{sha}'}\n"
      ].each do |entry|
        File.write(workflow, original + entry)

        stdout, stderr, status = run_validator(directory)

        assert status.success?, "#{entry}\n#{stdout}\n#{stderr}"
      end
    end
  end

  def test_reusable_workflow_job_secrets_are_rejected
    ["inherit", "{TOKEN: placeholder}", "\n      TOKEN: placeholder"].each do |secrets|
      Dir.mktmpdir do |directory|
        copy_repository(directory)
        workflow = File.join(directory, ".github/workflows/validate.yml")
        content = File.read(workflow) +
          "  reusable:\n" \
          "    uses: example/project/.github/workflows/reusable.yml@11bd71901bbe5b1630ceea73d27597364c9af683\n" \
          "    secrets: #{secrets}\n"
        File.write(workflow, content)

        _stdout, stderr, status = run_validator(directory)

        refute status.success?, "secrets: #{secrets}"
        assert_includes stderr, "must not pass job secrets"
      end
    end
  end

  def test_secret_references_are_rejected
    ["secrets.TOKEN", "secrets['TOKEN']", 'secrets["TOKEN"]', "secrets [ 'TOKEN' ]",
     "toJSON(secrets)", "secrets", "toJSON(SECRETS)", "format('}}', secrets)"].each do |reference|
      Dir.mktmpdir do |directory|
        copy_repository(directory)
        workflow = File.join(directory, ".github/workflows/validate.yml")
        content = File.read(workflow).sub("          GIT_DEFAULT_HASH: sha256", "          GIT_DEFAULT_HASH: ${{ #{reference} }}")
        File.write(workflow, content)

        _stdout, stderr, status = run_validator(directory)

        refute status.success?, reference
        assert_includes stderr, "must not reference secrets"
      end
    end
  end

  def test_secret_text_without_context_access_is_allowed
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      workflow = File.join(directory, ".github/workflows/validate.yml")
      original = File.read(workflow)
      ["${{ 'secrets' }}", "${{ 'secrets.TOKEN' }}", "${{ 'secrets[''TOKEN'']' }}",
       "cat docs/secrets.md"].each do |text|
        content = original.sub("          GIT_DEFAULT_HASH: sha256", "          GIT_DEFAULT_HASH: #{text}")
        File.write(workflow, content)

        stdout, stderr, status = run_validator(directory)

        assert status.success?, "#{text}\n#{stdout}\n#{stderr}"
      end
    end
  end

  def test_workflow_requires_explicit_read_only_permissions
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      workflow = File.join(directory, ".github/workflows/validate.yml")
      original = File.read(workflow)
      [
        "",
        "permissions: {}\n\n",
        "permissions:\n  contents: write\n\n"
      ].each do |permissions|
        content = original.sub("permissions:\n  contents: read\n\n", permissions) +
          "  another:\n    runs-on: ubuntu-latest\n    steps:\n      - run: echo ok\n"
        File.write(workflow, content)

        _stdout, stderr, status = run_validator(directory)

        refute status.success?, permissions
        assert_includes stderr, "workflow permissions must explicitly grant read-only contents access"
      end
    end
  end

  def test_hyphenated_write_permission_is_rejected
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      workflow = File.join(directory, ".github/workflows/validate.yml")
      content = File.read(workflow).sub("  contents: read\n", "  contents: read\n  pull-requests: write\n")
      File.write(workflow, content)

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "permissions must not grant write access"
    end
  end

  def test_write_all_permission_is_rejected
    Dir.mktmpdir do |directory|
      copy_repository(directory)
      workflow = File.join(directory, ".github/workflows/validate.yml")
      content = File.read(workflow).sub("permissions:\n  contents: read", "permissions: write-all")
      File.write(workflow, content)

      _stdout, stderr, status = run_validator(directory)

      refute status.success?
      assert_includes stderr, "permissions must not grant write access"
    end
  end
end
