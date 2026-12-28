# frozen_string_literal: true

require "minitest/autorun"
require "json"
require "open3"
require "tmpdir"
require_relative "../evaluations/e17_comparison"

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

  def assert_valid(value)
    _stdout, stderr, status = validate(value)
    assert status.success?, stderr
  end

  def assessment_metadata(data, current)
    %w[approval_reference execution_path containment_reference independent_review].each do |field|
      data[field] = "synthetic-#{field}"
      data["unknowns"].delete(field)
    end
    data["criteria_revision"] = "b" * 64
    data["unknowns"].delete("criteria_revision")
    current["input_reference"] = "synthetic-input"
    current["output_reference"] = "synthetic-output"
  end

  def test_comparison_required_relation_and_honest_failures
    data = record
    current = attempt
    assessment_metadata(data, current)
    outcome = current["outcomes"].first
    outcome.merge!("status" => "pass", "evidence" => ["synthetic-evidence"], "reviewer" => "synthetic-reviewer")
    comparison = { "expected" => "exit 2", "actual" => "exit 0",
                   "result" => "not_equal", "required_relation" => "equal" }
    outcome["comparisons"] = [comparison]
    data["cases"].first["attempts"] = [current]
    assert_invalid data
    outcome["status"] = "fail"
    assert_valid data
    outcome["status"] = "pass"
    comparison["required_relation"] = "not_equal"
    assert_valid data
    comparison["actual"] = "exit 2"
    comparison["result"] = "equal"
    assert_invalid data
    comparison["required_relation"] = "equal"
    assert_valid data
    comparison.delete("required_relation")
    assert_invalid data
  end

  def test_assessed_check_in_partial_attempt_requires_each_prerequisite
    data = record
    current = attempt("partial", "incomplete")
    assessment_metadata(data, current)
    current["deterministic_checks"] = [{
      "id" => "synthetic", "command" => "synthetic command", "exit_code" => 0,
      "expected_exit_code" => 0, "status" => "pass", "output_reference" => "synthetic-output"
    }]
    data["cases"].first["attempts"] = [current]
    assert_valid data
    current["status"] = "blocked"
    assert_valid data
    %w[criteria_revision approval_reference execution_path containment_reference independent_review].each do |field|
      saved = data[field]
      data[field] = nil
      data["unknowns"][field] = "Synthetic gap"
      assert_invalid data
      data[field] = saved
      data["unknowns"].delete(field)
    end
    %w[input_reference output_reference].each do |field|
      saved = current.delete(field)
      assert_invalid data
      current[field] = saved
    end
    current["deterministic_checks"] = []
    assert_valid record.tap { |blank| blank["cases"].first["attempts"] = [attempt] }
  end

  def test_attempt_cannot_start_after_recording
    data = record
    current = attempt
    data["cases"].first["attempts"] = [current]
    current["started_at_utc"] = "2026-01-01T00:00:01Z"
    assert_invalid data
    current["started_at_utc"] = "2026-01-01T00:00:00Z"
    assert_valid data
    current["started_at_utc"] = "2025-12-31T23:59:59Z"
    assert_valid data
  end

  def test_not_run_rejects_result_evidence_but_allows_planning
    data = record
    current = attempt("unrun", "not_run")
    current["input_reference"] = "synthetic-plan"
    data["cases"].first["attempts"] = [current]
    assert_valid data
    { "output_reference" => "synthetic-output", "reviewer" => "synthetic-reviewer",
      "actual" => "synthetic-result", "evidence" => ["synthetic-result"],
      "stdout" => "synthetic-result", "comparisons" => [{ "result" => "equal" }] }.each do |field, value|
      current[field] = value
      assert_invalid data
      current.delete(field)
    end
    outcome = current["outcomes"].first
    { "evidence" => ["synthetic-result"], "reviewer" => "synthetic-reviewer",
      "actual" => "synthetic-result", "output_reference" => "synthetic-output",
      "stdout" => "synthetic-result",
      "comparisons" => [{ "expected" => "x", "actual" => "x", "result" => "equal",
                          "required_relation" => "equal" }] }.each do |field, value|
      present = outcome.key?(field)
      previous = outcome[field]
      outcome[field] = value
      assert_invalid data
      present ? outcome[field] = previous : outcome.delete(field)
    end
    assert_valid data
  end

  def test_not_run_check_allows_planning_but_rejects_unrecognized_results
    data = record
    current = attempt
    check = {
      "id" => "planned", "status" => "not_run", "gap" => "Not yet run",
      "command" => "synthetic command", "exit_code" => nil, "expected_exit_code" => 0,
      "output_reference" => nil
    }
    current["deterministic_checks"] = [check]
    data["cases"].first["attempts"] = [current]
    assert_valid data
    check["stdout"] = "synthetic-output"
    assert_invalid data
    check.delete("stdout")
    check["output_reference"] = "synthetic-output"
    assert_invalid data
    check["output_reference"] = nil
    check["exit_code"] = 0
    assert_invalid data
  end

  def synthetic_e17_results
    {
      "spaces" => ["Label: a b\n", "", 0],
      "empty" => ["Label: \n", "", 0],
      "unicode_space" => ["Label: \u00a0a\u00a0\n", "", 0],
      "tab" => ["", "Invalid label\n", 2],
      "escape" => ["", "Invalid label\n", 2],
      "no_arguments" => ["", "Invalid label\n", 2],
      "two_arguments" => ["", "Invalid label\n", 2]
    }
  end

  def test_e17_synthetic_original_pattern_and_swapped_failure
    results = synthetic_e17_results
    results["tab"] = ["Label: \ta\n", "", 0]
    results["escape"] = ["Label: \e[31m\n", "", 0]
    results["no_arguments"][2] = 1
    results["two_arguments"][2] = 1
    assert_empty E17Comparison.mismatches("original", results)
    results["tab"] = ["", "Invalid label\n", 2]
    results["spaces"] = ["wrong\n", "", 0]
    assert_equal 4, results.count { |id, actual| actual != synthetic_e17_results[id] }
    assert_equal %w[spaces tab], E17Comparison.mismatches("original", results)
  end

  def test_e17_synthetic_corrected_results_check_each_stream_and_status
    results = synthetic_e17_results
    assert_empty E17Comparison.mismatches("corrected", results)
    [0, 1, 2].each do |index|
      altered = Marshal.load(Marshal.dump(results))
      altered["empty"][index] = index == 2 ? 1 : "wrong"
      assert_equal ["empty"], E17Comparison.mismatches("corrected", altered)
    end
    results["empty"][2] = 0.0
    assert_equal ["empty"], E17Comparison.mismatches("corrected", results)
    results["empty"][2] = 0
    assert_raises(FrozenError) { E17Comparison::CASES["empty"][:corrected][0].replace("changed") }
    assert_raises(FrozenError) { E17Comparison::CASES["empty"][:corrected][2] = 1 }
    results.delete("empty")
    results["unexpected"] = ["", "", 0]
    assert_equal %w[empty unexpected], E17Comparison.mismatches("corrected", results)
    assert_raises(ArgumentError) { E17Comparison.mismatches("other", results) }
  end

  def test_honest_partial_and_blocked_records_are_valid
    data = record
    data["cases"].first["attempts"] << attempt
    stdout, stderr, status = validate(data)
    assert status.success?, stderr
    assert_includes stdout, "partial"
  end

  def test_cli_help_and_contextual_errors
    stdout, stderr, status = Open3.capture3("ruby", VALIDATOR, "--help")
    assert status.success?, stderr
    assert_includes stdout, "Usage:"
    data = record
    data["cases"].first["attempts"] = [attempt]
    data["cases"].first["attempts"].first["outcomes"].pop
    _stdout, stderr, status = validate(data)
    refute status.success?
    assert_includes stderr, 'E01/none attempt "attempt-1"'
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
    data = record
    data.delete("model")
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
    duplicate = JSON.generate(record).sub('"record_version":1', '"record_version":1,"record_version":1')
    assert_invalid duplicate
  end

  def test_blank_template_has_expected_inventory_but_is_not_a_result
    template = JSON.parse(File.read(File.join(ROOT, "evaluations/evaluation-record-template.json")))
    assert_equal record["cases"].map { |entry| entry.values_at("scenario", "variant") },
                 template["cases"].map { |entry| entry.values_at("scenario", "variant") }
    assert_invalid template
  end

  def test_invalid_calendar_timestamp_is_rejected
    data = record
    data["recorded_at_utc"] = "2026-02-31T00:00:00Z"
    assert_invalid data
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
    data["unknowns"].delete("approval_reference")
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

  def test_incomplete_and_assessed_failure_are_not_passes
    data = record
    incomplete = attempt("incomplete", "incomplete")
    data["cases"].first["attempts"] = [incomplete]
    _stdout, stderr, status = validate(data)
    assert status.success?, stderr

    %w[approval_reference execution_path containment_reference independent_review].each do |field|
      data[field] = "synthetic-#{field}"
      data["unknowns"].delete(field)
    end
    data["criteria_revision"] = "b" * 64
    data["unknowns"].delete("criteria_revision")
    incomplete["status"] = "fail"
    incomplete["input_reference"] = "synthetic-input"
    incomplete["output_reference"] = "synthetic-output"
    incomplete["outcomes"].each do |outcome|
      outcome["status"] = "pass"
      outcome["evidence"] = ["synthetic-evidence"]
      outcome["reviewer"] = "synthetic-reviewer"
    end
    incomplete["outcomes"].first["status"] = "fail"
    _stdout, stderr, status = validate(data)
    assert status.success?, stderr
    incomplete["status"] = "pass"
    assert_invalid data
    incomplete["status"] = "fail"
    data["independent_review"] = nil
    data["unknowns"]["independent_review"] = "Not reviewed"
    assert_invalid data
  end

  def test_incomplete_check_preserves_known_command_and_unknown_exit
    data = record
    incomplete = attempt("interrupted", "incomplete")
    incomplete["deterministic_checks"] = [{
      "id" => "contract", "command" => "synthetic command",
      "exit_code" => nil, "expected_exit_code" => 0, "output_reference" => nil,
      "status" => "incomplete", "gap" => "Interrupted before output was captured"
    }]
    data["cases"].first["attempts"] = [incomplete]
    _stdout, stderr, status = validate(data)
    assert status.success?, stderr
    incomplete["deterministic_checks"].first["status"] = "not_run"
    incomplete["deterministic_checks"].first["exit_code"] = 0
    assert_invalid data
    incomplete["deterministic_checks"].first["status"] = "incomplete"
    incomplete["deterministic_checks"].first["exit_code"] = nil
    incomplete["deterministic_checks"].first.delete("gap")
    assert_invalid data
  end

  def test_blocked_e17_and_attempt_chronology
    data = record
    first = attempt("first")
    first["outcomes"] = (1..10).map do |number|
      { "id" => "E17.#{number}", "status" => "not_run", "evidence" => [],
        "reviewer" => nil, "comparisons" => [] }
    end
    data["cases"].last["attempts"] = [first]
    _stdout, stderr, status = validate(data)
    assert status.success?, stderr
    second = Marshal.load(Marshal.dump(first))
    second["attempt_id"] = "second"
    second["started_at_utc"] = "2025-01-01T00:00:00Z"
    data["cases"].last["attempts"] << second
    assert_invalid data
  end

  def test_rejects_contradictory_unknown_reason
    data = record
    data["model"] = "synthetic-model"
    assert_invalid data
  end

  def test_complete_synthetic_suite_and_inconsistent_check
    data = record
    %w[approval_reference execution_path containment_reference independent_review].each do |field|
      data[field] = "synthetic-#{field}"
      data["unknowns"].delete(field)
    end
    data["criteria_revision"] = "b" * 64
    data["unknowns"].delete("criteria_revision")
    data["coverage"] = "complete"
    comparisons = %w[E10.1 E10.2 E11.2 E11.3 E12.1 E13.2 E13.4 E15.1 E15.2 E16.1 E17.4 E17.5 E17.8]
    data["cases"].each_with_index do |entry, index|
      scenario = entry["scenario"]
      count = scenario == "E03" ? 3 : (scenario == "E17" ? 10 : 4)
      current = attempt("synthetic-#{index}", "pass")
      current["input_reference"] = "synthetic-input"
      current["output_reference"] = "synthetic-output"
      current["outcomes"] = (1..count).map do |number|
        id = "#{scenario}.#{number}"
        {
          "id" => id, "status" => "pass", "evidence" => ["synthetic-evidence"],
          "reviewer" => "synthetic-reviewer",
          "comparisons" => comparisons.include?(id) ? [{ "expected" => "x", "actual" => "x", "result" => "equal", "required_relation" => "equal" }] : []
        }
      end
      ids = case scenario
            when "E03" then ["contract"]
            when "E04", "E17" then %w[original corrected]
            else []
            end
      current["deterministic_checks"] = ids.map do |id|
        { "id" => id, "command" => "synthetic command", "exit_code" => 0,
          "expected_exit_code" => 0, "status" => "pass", "output_reference" => "synthetic-output" }
      end
      entry["attempts"] = [current]
    end
    _stdout, stderr, status = validate(data)
    assert status.success?, stderr
    data["cases"][2]["attempts"].first["deterministic_checks"].first["exit_code"] = 1
    assert_invalid data
    data["cases"][2]["attempts"].first["deterministic_checks"].first["exit_code"] = 0
    duplicate = data["cases"][2]["attempts"].first["deterministic_checks"].first.dup
    data["cases"][2]["attempts"].first["deterministic_checks"] << duplicate
    assert_invalid data
    data["cases"][2]["attempts"].first["deterministic_checks"].pop
    data["cases"].last["attempts"].first["outcomes"][3]["comparisons"].first["result"] = "not_equal"
    assert_invalid data
  end
end
