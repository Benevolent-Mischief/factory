# frozen_string_literal: true

require "pathname"
require "yaml"

ROOT = Pathname.new(ARGV.fetch(0, ".")).expand_path
ERRORS = []

def require_file(path)
  full_path = ROOT.join(path)
  ERRORS << "Missing required file: #{path}" unless full_path.file?
end

def require_content(path, patterns)
  full_path = ROOT.join(path)
  return unless full_path.file?

  content = full_path.read
  patterns.each do |description, pattern|
    ERRORS << "#{path}: missing #{description}" unless content.match?(pattern)
  end
end

def permission_blocks(value, blocks = [])
  case value
  when Hash
    value.each do |key, nested_value|
      blocks << nested_value if key == "permissions"
      permission_blocks(nested_value, blocks)
    end
  when Array
    value.each { |nested_value| permission_blocks(nested_value, blocks) }
  end
  blocks
end

def grants_write?(permissions)
  return permissions.casecmp("write-all").zero? if permissions.is_a?(String)
  return false unless permissions.is_a?(Hash)

  permissions.values.any? { |level| level.to_s.casecmp("write").zero? }
end

role_fields = [
  "Purpose",
  "Inputs",
  "Outputs",
  "Permissions",
  "Constraints",
  "Escalation conditions",
  "Completion criteria"
]
roles = %w[
  product-analyst
  ux-designer
  software-architect
  engineering-agent
  quality-engineer
  security-engineer
  code-reviewer
]

roles.each do |role|
  path = "profiles/#{role}.md"
  require_file(path)
  require_content(path, role_fields.map { |field| [field, /^## #{Regexp.escape(field)}\s*$/] })
end

proposed_agents = %w[
  product-analyst
  ux-designer
  software-architect
  engineering-agent
  quality-engineer
  security-engineer
  code-reviewer
]
proposal_fields = ["Purpose", "Inputs", "Outputs", "Handoffs", "Constraints", "Escalation conditions", "Provenance"]

proposed_agents.each do |agent|
  path = "proposals/copilot-agents/#{agent}.agent.md"
  require_file(path)
  next unless ROOT.join(path).file?

  content = ROOT.join(path).read
  proposal_fields.each do |field|
    ERRORS << "#{path}: missing #{field}" unless content.match?(/^## #{Regexp.escape(field)}\s*$/)
  end
  frontmatter = content.match(/\A---\n(.*?)\n---\n/m)
  unless frontmatter
    ERRORS << "#{path}: missing native agent frontmatter"
    next
  end

  begin
    metadata = YAML.safe_load(frontmatter[1], permitted_classes: [], aliases: false)
    unless metadata.is_a?(Hash) && metadata["name"].is_a?(String) &&
           metadata["description"].is_a?(String) && metadata["tools"] == []
      ERRORS << "#{path}: requires name, description, and an explicit empty tools allowlist"
    end
  rescue Psych::Exception => error
    ERRORS << "#{path}: invalid frontmatter YAML (#{error.class})"
  end
end

%w[
  README.md AGENTS.md CONTRIBUTING.md SECURITY.md LICENSE
  docs/architecture.md docs/operating-model.md docs/engineering-standards.md
  docs/governance.md docs/onboarding.md docs/roadmap.md docs/awesome-copilot-adoption.md
  docs/public-factory-pilot.md
  docs/evaluations.md docs/evaluation-scenarios.md
  evaluations/evaluation-record-template.json evaluations/e17-role-input.txt evaluations/e17_comparison.rb evaluations/validate_record.rb
  docs/adr/0001-human-coordinated-github-workflow.md
  docs/adr/0002-least-privilege-validation.md
  docs/adr/0003-hybrid-team-execution.md
  docs/adr/0004-github-native-execution.md
  docs/adr/0005-risk-based-runtime-security.md
  .github/skills/issue-refinement/SKILL.md .github/skills/pr-evidence/SKILL.md
  .github/skills/harness-engineering/SKILL.md .github/skills/github-actions-hardening/SKILL.md
  proposals/LICENSE-AWESOME-COPILOT.txt
  .github/ISSUE_TEMPLATE/config.yml
  .github/ISSUE_TEMPLATE/foundation-change.yml
  .github/ISSUE_TEMPLATE/bug-report.yml
  .github/PULL_REQUEST_TEMPLATE.md
  .github/PULL_REQUEST_TEMPLATE/evidence.md
  tests/test_foundation_validation.rb tests/test_evaluation_records.rb
  .github/workflows/validate.yml
].each { |path| require_file(path) }

require_content("README.md", [
  ["product-agnostic scope", /product-agnostic/i],
  ["SpeakerOps boundary", /SpeakerOps/i],
  ["local validation commands", /ruby tests\/test_foundation_validation\.rb/]
])

require_content("AGENTS.md", [
  ["user-facing collaboration gate", /Product Analyst, UX Designer, and Software Architect must collaborate/i],
  ["actual-interface UX review", /UX Designer must review the actual implemented interface/i],
  ["human approval boundary", /human maintainer must approve and merge/i]
])

require_content("docs/governance.md", [
  ["both-maintainer agreement", /both maintainers/i],
  ["approval under protection rules", /existing protection rules/i]
])

require_content(".github/workflows/validate.yml", [
  ["pull_request trigger", /^\s+pull_request:\s*$/],
  ["main push trigger", /^\s+push:\s*\n\s+branches:\s*\[main\]/]
])
workflow_path = ROOT.join(".github/workflows/validate.yml")
if workflow_path.file?
  workflow = workflow_path.read
  ERRORS << ".github/workflows/validate.yml: must not use pull_request_target" if workflow.match?(/pull_request_target/)
  begin
    workflow_document = YAML.safe_load(workflow, permitted_classes: [], aliases: false)
    pending = [workflow_document]
    secret_context = false
    until pending.empty?
      value = pending.pop
      case value
      when Hash
        pending.concat(value.keys).concat(value.values)
      when Array
        pending.concat(value)
      when String
        expressions = value.scan(/\$\{\{((?:'(?:''|[^'])*+'|[^'])*?)\}\}/m)
        context_reference = expressions.any? do |expression|
          expression.first.gsub(/'(?:''|[^'])*+'/, "").match?(/(?<![.\w-])secrets\b/i)
        end
        secret_context ||= context_reference
      end
    end
    ERRORS << ".github/workflows/validate.yml: must not reference secrets" if secret_context
    permissions = workflow_document["permissions"] if workflow_document.is_a?(Hash)
    unless permissions.is_a?(Hash) && permissions["contents"] == "read" &&
           permissions.values.all? { |level| %w[read none].include?(level) }
      ERRORS << ".github/workflows/validate.yml: workflow permissions must explicitly grant read-only contents access"
    end
    if permission_blocks(workflow_document).any? { |permissions| grants_write?(permissions) }
      ERRORS << ".github/workflows/validate.yml: permissions must not grant write access"
    end
    jobs = workflow_document["jobs"] if workflow_document.is_a?(Hash)
    action_refs = []
    if jobs.is_a?(Hash)
      jobs.each_value do |job|
        next unless job.is_a?(Hash)

        action_refs << job["uses"] if job.key?("uses")
        if job["steps"].is_a?(Array)
          job["steps"].each do |step|
            action_refs << step["uses"] if step.is_a?(Hash) && step.key?("uses")
          end
        end
      end
    end
    action_refs.each do |reference|
      unless reference.is_a?(String) && reference.match?(/@(?:[0-9a-f]{40})\z/)
        ERRORS << "Action is not pinned to a full commit SHA: #{reference}"
      end
    end
    ERRORS << ".github/workflows/validate.yml: expected at least one pinned external Action" if action_refs.empty?
    if jobs.is_a?(Hash) && jobs.values.any? { |job| job.is_a?(Hash) && job.key?("secrets") }
      ERRORS << ".github/workflows/validate.yml: must not pass job secrets"
    end
  rescue Psych::Exception => error
    ERRORS << ".github/workflows/validate.yml: invalid YAML (#{error.class})"
  end
end

if ERRORS.empty?
  puts "Foundation structure is valid."
  exit 0
end

warn ERRORS.map { |error| "- #{error}" }
exit 1
