# frozen_string_literal: true

require "minitest/autorun"
require "fileutils"
require "json"
require "open3"
require "tmpdir"
require "yaml"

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
    paths = %w[README.md AGENTS.md CONTRIBUTING.md SECURITY.md LICENSE docs profiles proposals tests]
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
