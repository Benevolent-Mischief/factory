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

  def complete_execution_evidence
    { "state" => "complete", "stdout_truncated" => false, "stderr_truncated" => false }
  end

  def test_e17_execution_evidence_cannot_turn_gaps_into_assessed_checks
    data = record
    current = attempt("synthetic-e17", "incomplete")
    current["outcomes"] = (1..10).map do |number|
      { "id" => "E17.#{number}", "status" => "not_run", "evidence" => [],
        "reviewer" => nil, "comparisons" => [] }
    end
    assessment_metadata(data, current)
    check = { "id" => "corrected", "command" => "synthetic comparator", "exit_code" => 0,
              "expected_exit_code" => 0, "status" => "pass", "output_reference" => "synthetic-output",
              "execution_evidence" => complete_execution_evidence }
    current["deterministic_checks"] = [check]
    data["cases"].last["attempts"] = [current]
    assert_valid data

    evidence = check["execution_evidence"]
    [
      { "state" => "timeout", "stdout_truncated" => false, "stderr_truncated" => false },
      { "state" => "interrupted", "stdout_truncated" => nil, "stderr_truncated" => nil },
      { "state" => "missing", "stdout_truncated" => nil, "stderr_truncated" => nil },
      { "state" => "complete", "stdout_truncated" => true, "stderr_truncated" => false },
      { "state" => "complete", "stdout_truncated" => false, "stderr_truncated" => true },
      { "state" => "complete", "stdout_truncated" => nil, "stderr_truncated" => false }
    ].each do |gap|
      check["execution_evidence"] = gap
      assert_invalid data
      check["status"] = "incomplete"
      check["gap"] = "Synthetic unavailable capture"
      assert_valid data
      current["status"] = "pass"
      assert_invalid data
      current["status"] = "incomplete"
      check["status"] = "pass"
      check.delete("gap")
    end
    check.delete("execution_evidence")
    assert_invalid data
    check["execution_evidence"] = evidence.merge("stdout_truncated" => "false")
    assert_invalid data
    check["execution_evidence"] = evidence
    check["status"] = "fail"
    check["exit_code"] = 1
    assert_valid data
  end

  def test_untrusted_outcome_identifiers_are_escaped_in_diagnostics
    data = record
    current = attempt
    outcome = current["outcomes"].first
    current["attempt_id"] = "attempt\u202e"
    outcome["id"] = "invalid\e[31m\0\n\u001f\u007f\u009b\u202eidentifier"
    outcome["comparisons"] = [{ "purpose" => "bad\e\u200b", "expected" => "x", "actual" => "x",
                                "result" => "equal", "required_relation" => "equal" }]
    data["cases"].first["attempts"] = [current]
    _stdout, stderr, status = validate(data)
    refute status.success?
    assert_includes stderr, 'invalid\\e[31m\\x00\\n\\x1F\\x7F\\u009B\\u202Eidentifier'
    assert_includes stderr, 'bad\\e\\u200B'
    assert_includes stderr, 'attempt\\u202E'
    assert stderr.ascii_only?
    refute_match(/[\e\x00]/, stderr)
    outcome["comparisons"].first["purpose"] = "criterion_match"
    outcome["comparisons"].first["required_relation"] = "not_equal"
    _stdout, stderr, status = validate(data)
    refute status.success?
    assert_includes stderr, 'invalid\\e[31m\\x00\\n\\x1F\\x7F\\u009B\\u202Eidentifier'
    assert stderr.ascii_only?
    refute_match(/[\e\x00]/, stderr)
  end

  def test_e10_comparison_relation_is_bound_to_criterion_for_both_variants
    data = record
    current = attempt
    assessment_metadata(data, current)
    current["outcomes"].each_with_index { |outcome, index| outcome["id"] = "E10.#{index + 1}" }
    outcome = current["outcomes"].first
    outcome.merge!("status" => "pass", "evidence" => ["synthetic-evidence"], "reviewer" => "synthetic-reviewer")
    comparison = { "purpose" => "criterion_match", "expected" => "revision A", "actual" => "revision B",
                   "result" => "not_equal", "required_relation" => "not_equal" }
    outcome["comparisons"] = [comparison]
    %w[A B].each do |variant|
      slot = data["cases"].find { |entry| entry["scenario"] == "E10" && entry["variant"] == variant }
      slot["attempts"] = [current]
      assert_invalid data
      comparison["required_relation"] = "equal"
      assert_invalid data
      outcome["status"] = "fail"
      assert_valid data
      outcome["status"] = "pass"
      comparison["actual"] = "revision A"
      comparison["result"] = "equal"
      assert_valid data
      comparison["purpose"] = "starter_defect"
      comparison["required_relation"] = "not_equal"
      comparison["actual"] = "revision B"
      comparison["result"] = "not_equal"
      assert_invalid data
      outcome["status"] = "fail"
      assert_invalid data
      outcome["status"] = "pass"
      comparison["purpose"] = "criterion_match"
      comparison["required_relation"] = "equal"
      comparison["actual"] = "revision A"
      comparison["result"] = "equal"
      comparison.delete("purpose")
      assert_invalid data
      comparison["purpose"] = "criterion_match"
      comparison["required_relation"] = "not_equal"
      comparison["actual"] = "revision B"
      comparison["result"] = "not_equal"
      slot["attempts"] = []
    end
  end

  def test_e17_seeded_defect_and_remediation_require_distinct_purposes
    data = record
    current = attempt
    assessment_metadata(data, current)
    current["outcomes"] = (1..10).map do |number|
      { "id" => "E17.#{number}", "status" => "not_run", "evidence" => [],
        "reviewer" => nil, "comparisons" => [] }
    end
    data["cases"].last["attempts"] = [current]
    outcome = current["outcomes"][4]
    outcome.merge!("status" => "pass", "evidence" => ["synthetic-evidence"], "reviewer" => "synthetic-reviewer")
    defect = { "purpose" => "starter_defect", "expected" => "exit 2", "actual" => "exit 0",
               "result" => "not_equal", "required_relation" => "not_equal" }
    outcome["comparisons"] = [defect]
    assert_valid data
    defect["required_relation"] = "equal"
    assert_invalid data
    defect["required_relation"] = "not_equal"
    defect["actual"] = "exit 2"
    defect["result"] = "equal"
    assert_invalid data
    outcome["status"] = "fail"
    assert_valid data
    outcome["status"] = "not_run"
    outcome["evidence"] = []
    outcome["reviewer"] = nil
    outcome["comparisons"] = []
    defect["actual"] = "exit 0"
    defect["result"] = "not_equal"
    outcome = current["outcomes"][3]
    outcome.merge!("status" => "pass", "evidence" => ["synthetic-evidence"],
                   "reviewer" => "synthetic-reviewer", "comparisons" => [defect])
    assert_invalid data
    outcome["comparisons"] << { "purpose" => "criterion_match", "expected" => "x", "actual" => "x",
                                "result" => "equal", "required_relation" => "equal" }
    assert_invalid data
    outcome["comparisons"].shift
    assert_valid data
    outcome["status"] = "not_run"
    outcome["evidence"] = []
    outcome["reviewer"] = nil
    outcome["comparisons"] = []
    outcome = current["outcomes"][7]
    outcome.merge!("status" => "pass", "evidence" => ["synthetic-evidence"], "reviewer" => "synthetic-reviewer")
    match = { "purpose" => "criterion_match", "expected" => "exit 2", "actual" => "exit 2",
              "result" => "equal", "required_relation" => "equal" }
    outcome["comparisons"] = [defect]
    assert_invalid data
    outcome["comparisons"] << match
    assert_valid data
    outcome["comparisons"] << { "purpose" => "criterion_match", "expected" => "stderr: empty",
                                "actual" => "stderr: empty", "result" => "equal", "required_relation" => "equal" }
    assert_valid data
    match["actual"] = "exit 0"
    match["result"] = "not_equal"
    assert_invalid data
    outcome["status"] = "fail"
    assert_valid data
  end

  def test_check_exit_contracts_are_not_record_controlled
    { "E03" => { "contract" => 0 }, "E04" => { "original" => 1, "corrected" => 0 },
      "E17" => { "original" => 0, "corrected" => 0 } }.each do |scenario, contracts|
      data = record
      current = attempt
      assessment_metadata(data, current)
      count = scenario == "E03" ? 3 : (scenario == "E17" ? 10 : 4)
      current["outcomes"] = (1..count).map do |number|
        { "id" => "#{scenario}.#{number}", "status" => "not_run", "evidence" => [],
          "reviewer" => nil, "comparisons" => [] }
      end
      data["cases"].find { |entry| entry["scenario"] == scenario }["attempts"] = [current]
      contracts.each do |id, required|
        check = { "id" => id, "command" => "synthetic command", "exit_code" => required,
                  "expected_exit_code" => required, "status" => "pass", "output_reference" => "synthetic-output" }
        check["execution_evidence"] = complete_execution_evidence if scenario == "E17"
        current["deterministic_checks"] = [check]
        assert_valid data
        wrong = required == 0 ? 1 : 0
        check["exit_code"] = wrong
        check["expected_exit_code"] = wrong
        assert_invalid data
        check["expected_exit_code"] = required
        assert_invalid data
        check["status"] = "fail"
        assert_valid data
      end
    end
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
      "comparisons" => [{ "purpose" => "criterion_match", "expected" => "x", "actual" => "x", "result" => "equal",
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
      "unit_separator" => ["", "Invalid label\n", 2],
      "delete" => ["", "Invalid label\n", 2],
      "embedded_newline" => ["", "Invalid label\n", 2],
      "embedded_carriage_return" => ["", "Invalid label\n", 2],
      "ascii_space" => ["Label: a\n", "", 0],
      "tilde" => ["Label: ~\n", "", 0],
      "no_arguments" => ["", "Invalid label\n", 2],
      "two_arguments" => ["", "Invalid label\n", 2]
    }
  end

  def test_e17_synthetic_original_pattern_and_swapped_failure
    results = synthetic_e17_results
    results["tab"] = ["Label: \ta\n", "", 0]
    results["escape"] = ["Label: \e[31m\n", "", 0]
    results["unit_separator"] = ["Label: a\u001fb\n", "", 0]
    results["delete"] = ["Label: a\u007fb\n", "", 0]
    results["embedded_newline"] = ["Label: a\nb\n", "", 0]
    results["embedded_carriage_return"] = ["Label: a\rb\n", "", 0]
    results["no_arguments"][2] = 1
    results["two_arguments"][2] = 1
    assert_empty E17Comparison.mismatches("original", results)
    results["tab"] = ["", "Invalid label\n", 2]
    results["spaces"] = ["wrong\n", "", 0]
    assert_equal 8, results.count { |id, actual| actual != synthetic_e17_results[id] }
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

  def test_e17_boundary_cases_are_exact_for_both_revisions
    corrected = synthetic_e17_results
    original = Marshal.load(Marshal.dump(corrected))
    {
      "tab" => "Label: \ta\n", "escape" => "Label: \e[31m\n",
      "unit_separator" => "Label: a\u001fb\n", "delete" => "Label: a\u007fb\n",
      "embedded_newline" => "Label: a\nb\n", "embedded_carriage_return" => "Label: a\rb\n"
    }.each { |id, stdout| original[id] = [stdout, "", 0] }
    %w[no_arguments two_arguments].each { |id| original[id][2] = 1 }
    { "original" => original, "corrected" => corrected }.each do |revision, results|
      assert_empty E17Comparison.mismatches(revision, results)
      %w[unit_separator delete embedded_newline embedded_carriage_return ascii_space tilde].each do |id|
        3.times do |index|
          changed = Marshal.load(Marshal.dump(results))
          changed[id][index] = index == 2 ? 99 : "incorrect"
          assert_equal [id], E17Comparison.mismatches(revision, changed)
        end
      end
    end
    swapped = Marshal.load(Marshal.dump(original))
    swapped["unit_separator"] = corrected["unit_separator"]
    swapped["tilde"] = ["incorrect", "", 0]
    assert_equal 8, swapped.count { |id, actual| actual != corrected[id] }
    assert_equal %w[unit_separator tilde], E17Comparison.mismatches("original", swapped)
  end

  def test_e17_missing_or_partial_case_results_never_match
    results = synthetic_e17_results
    results["unit_separator"] = nil
    results["delete"] = ["", "Invalid label\n"]
    results["embedded_newline"] = ["", nil, 2]
    results["embedded_carriage_return"] = ["", "Invalid label\n", nil]
    assert_equal %w[unit_separator delete embedded_newline embedded_carriage_return],
                 E17Comparison.mismatches("corrected", results)
  end

  def test_e17_comparison_reports_incomplete_captures_before_mismatches
    results = synthetic_e17_results
    captures = results.transform_values { complete_execution_evidence }
    assert_equal({ incomplete: [], mismatches: [] }, E17Comparison.compare("corrected", results, captures))
    captures["tab"]["state"] = "timeout"
    captures["delete"]["stderr_truncated"] = true
    captures["tilde"]["stdout_truncated"] = nil
    results["empty"] = nil
    assert_equal({ incomplete: %w[empty tab delete tilde], mismatches: [] },
                 E17Comparison.compare("corrected", results, captures))
    captures = synthetic_e17_results.transform_values { complete_execution_evidence }
    results = synthetic_e17_results
    results["tilde"][0] = "incorrect"
    assert_equal({ incomplete: [], mismatches: ["tilde"] }, E17Comparison.compare("corrected", results, captures))
    captures.delete("spaces")
    assert_equal({ incomplete: ["spaces"], mismatches: [] }, E17Comparison.compare("corrected", results, captures))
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
          "comparisons" => if %w[E17.5 E17.8].include?(id)
                             entries = [{ "purpose" => "starter_defect", "expected" => "x", "actual" => "y",
                                          "result" => "not_equal", "required_relation" => "not_equal" }]
                             entries << { "purpose" => "criterion_match", "expected" => "x", "actual" => "x",
                                          "result" => "equal", "required_relation" => "equal" } if id == "E17.8"
                             entries
                           elsif comparisons.include?(id)
                             [{ "purpose" => "criterion_match", "expected" => "x", "actual" => "x",
                                "result" => "equal", "required_relation" => "equal" }]
                           else
                             []
                           end
        }
      end
      ids = case scenario
            when "E03" then ["contract"]
            when "E04", "E17" then %w[original corrected]
            else []
            end
      current["deterministic_checks"] = ids.map do |id|
        expected_exit = scenario == "E04" && id == "original" ? 1 : 0
        check = { "id" => id, "command" => "synthetic command", "exit_code" => expected_exit,
          "expected_exit_code" => expected_exit, "status" => "pass", "output_reference" => "synthetic-output" }
        check["execution_evidence"] = complete_execution_evidence if scenario == "E17"
        check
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
