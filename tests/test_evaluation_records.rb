# frozen_string_literal: true

require "minitest/autorun"
require "json"
require "open3"
require "tmpdir"

class EvaluationRecordsTest < Minitest::Test
  ROOT = File.expand_path("..", __dir__)
  VALIDATOR = File.join(ROOT, "evaluations/validate_record.rb")

  def record
    cases = (1..17).flat_map do |number|
      id = format("E%02d", number)
      variants = [10, 15].include?(number) ? %w[A B] : ["none"]
      variants.map do |variant|
        {
          "scenario" => id, "variant" => variant, "gap" => "Not yet run",
          "attempts" => []
        }
      end
    end
    {
      "record_version" => 1, "record_type" => "factory_evaluation",
      "run_id" => "synthetic-run", "recorded_at_utc" => "2026-01-01T00:00:00Z",
      "factory_revision" => "a" * 64, "criteria_revision" => nil,
      "approval_reference" => nil, "execution_path" => nil, "configuration" => nil,
      "harness" => nil, "model" => nil, "environment" => nil,
      "containment_reference" => nil, "independent_review" => nil,
      "unknowns" => {
        "criteria_revision" => "Not approved", "approval_reference" => "Not approved",
        "execution_path" => "Not selected", "configuration" => "Not selected",
        "harness" => "Not selected", "model" => "Not disclosed", "environment" => "Not selected",
        "containment_reference" => "Not verified", "independent_review" => "Not performed"
      },
      "limitations" => ["Synthetic test data; no evaluation was run"],
      "planned_approvals" => [], "unplanned_interventions" => [],
      "coverage" => "partial", "cases" => cases
    }
  end

  def attempt(id = "attempt-1", status = "blocked")
    {
      "attempt_id" => id, "started_at_utc" => "2026-01-01T00:00:00Z",
      "role_or_stage" => "Product Analyst", "status" => status, "gap" => "Not assessed",
      "outcomes" => (1..4).map do |number|
        { "id" => "E01.#{number}", "status" => "not_run", "evidence" => [],
          "reviewer" => nil, "comparisons" => [] }
      end,
      "deterministic_checks" => []
    }
  end

  def validate(value)
    Dir.mktmpdir do |directory|
      path = File.join(directory, "synthetic.json")
      File.write(path, value.is_a?(String) ? value : JSON.generate(value))
      Open3.capture3("ruby", VALIDATOR, path)
    end
  end

  def assert_invalid(value)
    _stdout, stderr, status = validate(value)
    refute status.success?, stderr
  end

  def test_honest_partial_and_blocked_records_are_valid
    data = record
    data["cases"].first["attempts"] << attempt
    stdout, stderr, status = validate(data)
    assert status.success?, stderr
    assert_includes stdout, "partial"
  end

  def test_rejects_missing_duplicate_and_invalid_inventory
    data = record
    data["cases"].pop
    assert_invalid data
    data = record
    data["cases"] << data["cases"].first
    assert_invalid data
    data = record
    data["cases"].find { |entry| entry["scenario"] == "E10" }["variant"] = "none"
    assert_invalid data
  end

  def test_rejects_bad_revision_and_missing_unknown_reason
    data = record
    data["factory_revision"] = "a" * 40
    assert_invalid data
    data = record
    data["unknowns"].delete("model")
    assert_invalid data
  end

  def test_rejects_duplicate_attempts_missing_outcomes_and_false_passes
    data = record
    data["cases"].first["attempts"] = [attempt, attempt]
    assert_invalid data
    data = record
    data["cases"].first["attempts"] = [attempt]
    data["cases"].first["attempts"].first["outcomes"].pop
    assert_invalid data
    data = record
    data["cases"].first["attempts"] = [attempt("attempt-1", "pass")]
    assert_invalid data
  end

  def test_rejects_complete_claim_without_assessed_cases_and_duplicate_json_keys
    data = record
    data["coverage"] = "complete"
    assert_invalid data
    assert_invalid '{"record_version":1,"record_version":1}'
  end

  def test_assessed_success_requires_approval_review_and_evidence
    data = record
    data["unknowns"] = {}
    %w[approval_reference execution_path configuration harness model environment
       containment_reference independent_review].each { |field| data[field] = "synthetic-#{field}" }
    data["criteria_revision"] = "b" * 64
    assessed = attempt("assessed", "pass")
    assessed["input_reference"] = "synthetic-input"
    assessed["output_reference"] = "synthetic-output"
    assessed["outcomes"].each do |outcome|
      outcome["status"] = "pass"
      outcome["evidence"] = ["synthetic-evidence"]
      outcome["reviewer"] = "synthetic-independent-reviewer"
    end
    data["cases"].first["attempts"] = [assessed]
    _stdout, stderr, status = validate(data)
    assert status.success?, stderr
    data["approval_reference"] = nil
    data["unknowns"]["approval_reference"] = "Not approved"
    assert_invalid data
    data["approval_reference"] = "synthetic-approval"
    assessed["outcomes"].first["reviewer"] = nil
    assert_invalid data
    assessed["outcomes"].first["reviewer"] = "synthetic-reviewer"
    assessed["outcomes"].first["evidence"] = []
    assert_invalid data
  end

  def test_assessed_outcome_inside_blocked_attempt_requires_approval
    data = record
    assessed = attempt
    assessed["outcomes"].first.merge!(
      "status" => "pass", "evidence" => ["synthetic-evidence"], "reviewer" => "synthetic-reviewer"
    )
    data["cases"].first["attempts"] = [assessed]
    assert_invalid data
  end
end
