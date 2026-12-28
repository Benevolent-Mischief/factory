# frozen_string_literal: true

require "json"
require "time"

class UniqueKeys < Hash
  def []=(key, value)
    raise JSON::ParserError, "duplicate key #{key}" if key?(key)

    super
  end
end

class EvaluationRecordValidator
  STATUSES = %w[pass fail incomplete blocked not_run].freeze
  METADATA = %w[criteria_revision approval_reference execution_path configuration harness model
                environment containment_reference independent_review].freeze
  ASSESSMENT_REQUIRED = %w[criteria_revision approval_reference execution_path
                           containment_reference independent_review].freeze
  COMPARISONS = %w[E10.1 E10.2 E11.2 E11.3 E12.1 E13.2 E13.4 E15.1 E15.2 E16.1
                   E17.4 E17.5 E17.8].freeze
  CHECKS = { "E03" => %w[contract], "E04" => %w[original corrected],
             "E17" => %w[original corrected] }.freeze
  CHECK_EXIT_CODES_V1 = {
    "E03" => { "contract" => 0 },
    "E04" => { "original" => 1, "corrected" => 0 },
    "E17" => { "original" => 0, "corrected" => 0 }
  }.freeze
  STARTER_DEFECT_V1 = [["E17", "none", "E17.5"], ["E17", "none", "E17.8"]].freeze

  def initialize(record)
    @record = record
    @errors = []
    @attempt_ids = []
  end

  def text?(value)
    value.is_a?(String) && !value.strip.empty?
  end

  def revision?(value)
    value.is_a?(String) && value.match?(/\A[0-9a-fA-F]{64}\z/)
  end

  def utc?(value)
    value.is_a?(String) && value.match?(/\A\d{4}-\d\d-\d\dT\d\d:\d\d:\d\dZ\z/) &&
      Time.iso8601(value).utc.strftime("%Y-%m-%dT%H:%M:%SZ") == value
  rescue ArgumentError
    false
  end

  def error(message)
    @errors << message
  end

  def diagnostic(value)
    value.is_a?(String) ? value.dump : value.inspect.dump
  end

  def require_text(object, key, where)
    error("#{where}: #{key} must be a nonempty string") unless text?(object[key])
  end

  def validate
    unless @record.is_a?(Hash)
      return ["record must be an object"]
    end
    error("unsupported record version or type") unless @record["record_version"] == 1 && @record["record_type"] == "factory_evaluation"
    require_text(@record, "run_id", "record")
    error("invalid recorded_at_utc") unless utc?(@record["recorded_at_utc"])
    error("invalid factory_revision") unless revision?(@record["factory_revision"])
    unknowns = @record["unknowns"]
    unless unknowns.is_a?(Hash)
      error("unknowns must be an object")
      unknowns = {}
    end
    error("unknowns contains unsupported fields") unless (unknowns.keys - METADATA).empty?
    METADATA.each do |field|
      error("#{field} must be present, using null when unknown") unless @record.key?(field)
      value = @record[field]
      if value.nil?
        error("#{field} is unknown without a reason") unless text?(unknowns[field])
      elsif field == "criteria_revision"
        error("invalid criteria_revision") unless revision?(value)
      else
        error("invalid #{field}") unless text?(value)
      end
      error("#{field} cannot be both known and unknown") if !value.nil? && unknowns.key?(field)
    end
    %w[limitations planned_approvals unplanned_interventions].each do |field|
      value = @record[field]
      error("#{field} must be an array of nonempty strings") unless value.is_a?(Array) && value.all? { |item| text?(item) }
    end
    error("limitations must not be empty") if @record["limitations"].is_a?(Array) && @record["limitations"].empty?
    error("coverage must be partial or complete") unless %w[partial complete].include?(@record["coverage"])
    validate_cases
    @errors
  end

  def validate_cases
    cases = @record["cases"]
    unless cases.is_a?(Array) && cases.all? { |item| item.is_a?(Hash) }
      error("cases must be an array of objects")
      return
    end
    expected = (1..17).flat_map do |number|
      scenario = format("E%02d", number)
      ([10, 15].include?(number) ? %w[A B] : ["none"]).map { |variant| [scenario, variant] }
    end
    actual = cases.map { |item| [item["scenario"], item["variant"]] }
    error("case inventory must contain each expected scenario and variant exactly once") unless actual.sort_by(&:to_s) == expected.sort_by(&:to_s)
    complete = true
    cases.each do |item|
      next unless expected.include?([item["scenario"], item["variant"]])

      attempts = item["attempts"]
      unless attempts.is_a?(Array) && attempts.all? { |attempt| attempt.is_a?(Hash) }
        error("#{item["scenario"]}: attempts must be an array of objects")
        complete = false
        next
      end
      if attempts.empty?
        require_text(item, "gap", item["scenario"])
        complete = false
      else
        times = attempts.map { |attempt| attempt["started_at_utc"] }
        if times.all? { |time| utc?(time) } && times != times.sort
          error("#{item["scenario"]}: attempts must be ordered by UTC start time")
        end
        attempts.each { |attempt| validate_attempt(item["scenario"], item["variant"], attempt) }
        complete &&= %w[pass fail].include?(attempts.last["status"])
      end
    end
    error("duplicate attempt identifiers") unless @attempt_ids.uniq == @attempt_ids
    error("complete coverage requires an assessed attempt for every case") if @record["coverage"] == "complete" && !complete
    error("partial coverage contradicts assessed attempts for every case") if @record["coverage"] == "partial" && complete && actual.size == expected.size
  end

  def validate_attempt(scenario, variant, attempt)
    where = "#{scenario}/#{variant} attempt #{diagnostic(attempt["attempt_id"])}"
    require_text(attempt, "attempt_id", where)
    @attempt_ids << attempt["attempt_id"]
    require_text(attempt, "role_or_stage", where)
    error("#{where}: invalid UTC start") unless utc?(attempt["started_at_utc"])
    if utc?(attempt["started_at_utc"]) && utc?(@record["recorded_at_utc"]) &&
       attempt["started_at_utc"] > @record["recorded_at_utc"]
      error("#{where}: start cannot be later than recording time")
    end
    status = attempt["status"]
    error("#{where}: invalid status") unless STATUSES.include?(status)
    require_text(attempt, "gap", where) if %w[incomplete blocked not_run].include?(status)
    outcomes = attempt["outcomes"]
    count = scenario == "E03" ? 3 : (scenario == "E17" ? 10 : 4)
    expected = (1..count).map { |number| "#{scenario}.#{number}" }
    unless outcomes.is_a?(Array) && outcomes.all? { |outcome| outcome.is_a?(Hash) }
      error("#{where}: outcomes must be an array of objects")
      return
    end
    error("#{where}: missing or duplicate outcomes") unless outcomes.map { |outcome| outcome["id"] }.sort_by(&:to_s) == expected.sort_by(&:to_s)
    outcomes.each { |outcome| validate_outcome(where, scenario, variant, outcome) }
    checks = attempt["deterministic_checks"]
    unless checks.is_a?(Array) && checks.all? { |check| check.is_a?(Hash) }
      error("#{where}: deterministic_checks must be an array of objects")
      return
    end
    checks.each { |check| validate_check(where, scenario, check) }
    ids = checks.map { |check| check["id"] }
    error("#{where}: duplicate check identifiers") unless ids.uniq == ids
    outcome_statuses = outcomes.map { |outcome| outcome["status"] }
    if outcome_statuses.any? { |value| %w[pass fail].include?(value) } ||
       checks.any? { |check| %w[pass fail].include?(check["status"]) }
      ASSESSMENT_REQUIRED.each { |field| error("#{where}: #{field} required for assessment") unless text?(@record[field]) }
      require_text(attempt, "input_reference", where)
      require_text(attempt, "output_reference", where)
    end
    if %w[pass fail].include?(status)
      error("#{where}: all outcomes must be assessed") unless outcome_statuses.all? { |value| %w[pass fail].include?(value) }
      required = CHECKS.fetch(scenario, [])
      missing = required - checks.map { |check| check["id"] }
      error("#{where}: missing required deterministic checks: #{missing.join(", ")}") unless missing.empty?
      error("#{where}: all checks must be assessed") unless checks.all? { |check| %w[pass fail].include?(check["status"]) }
      if status == "pass"
        error("#{where}: pass requires all outcomes and checks to pass") unless outcome_statuses.all? { |value| value == "pass" } && checks.all? { |check| check["status"] == "pass" }
      else
        error("#{where}: fail requires a failed outcome or check") unless outcome_statuses.include?("fail") || checks.any? { |check| check["status"] == "fail" }
      end
    elsif status == "not_run"
      error("#{where}: not_run cannot contain assessed outcomes or checks") unless outcome_statuses.all? { |value| value == "not_run" } && checks.empty?
      allowed = %w[attempt_id started_at_utc role_or_stage status gap outcomes deterministic_checks
                   input_reference output_reference reviewer actual evidence comparisons]
      error("#{where}: not_run attempt contains unsupported fields") unless (attempt.keys - allowed).empty?
      if !attempt["output_reference"].nil? || !attempt["reviewer"].nil? ||
         !attempt["actual"].nil? || (attempt.key?("evidence") && attempt["evidence"] != []) ||
         (attempt.key?("comparisons") && attempt["comparisons"] != [])
        error("#{where}: not_run cannot contain result evidence")
      end
    end
  end

  def validate_outcome(where, scenario, variant, outcome)
    status = outcome["status"]
    error("#{where}: invalid outcome status") unless STATUSES.include?(status)
    evidence = outcome["evidence"]
    error("#{where}: evidence must be an array of references") unless evidence.is_a?(Array) && evidence.all? { |item| text?(item) }
    unless outcome.key?("reviewer") && (outcome["reviewer"].nil? || text?(outcome["reviewer"]))
      error("#{where}: reviewer must be a reference or null")
    end
    comparisons = outcome["comparisons"]
    unless comparisons.is_a?(Array) && comparisons.all? { |item| item.is_a?(Hash) }
      error("#{where}: comparisons must be an array of objects")
      return
    end
    if status == "not_run" && (evidence != [] || !outcome["reviewer"].nil? ||
       !comparisons.empty? || !outcome["actual"].nil? || !outcome["output_reference"].nil?)
      error("#{where}: not_run outcome cannot contain result evidence")
    end
    if status == "not_run" && !(outcome.keys - %w[id status evidence reviewer comparisons actual output_reference]).empty?
      error("#{where}: not_run outcome contains unsupported fields")
    end
    if %w[pass fail].include?(status)
      error("#{where}: assessed outcome needs evidence and reviewer") unless evidence.is_a?(Array) && !evidence.empty? && text?(outcome["reviewer"])
      if COMPARISONS.include?(outcome["id"]) && comparisons.empty?
        error("#{where}: #{diagnostic(outcome["id"])} requires comparison values")
      end
    end
    starter_defect = STARTER_DEFECT_V1.include?([scenario, variant, outcome["id"]])
    if status == "pass" && COMPARISONS.include?(outcome["id"])
      required_purposes = case outcome["id"]
                          when "E17.5" then %w[starter_defect]
                          when "E17.8" then %w[criterion_match starter_defect]
                          else %w[criterion_match]
                          end
      missing = required_purposes - comparisons.map { |comparison| comparison["purpose"] }
      error("#{where}: #{diagnostic(outcome["id"])} missing comparison purposes: #{missing.join(", ")}") unless missing.empty?
    end
    comparisons.each do |comparison|
      %w[purpose expected actual result required_relation].each { |field| require_text(comparison, field, where) }
      relation = case comparison["purpose"]
                 when "criterion_match" then "equal"
                 when "starter_defect" then "not_equal" if starter_defect
                 end
      if relation.nil?
        error("#{where}: #{diagnostic(outcome["id"])} has unsupported comparison purpose #{diagnostic(comparison["purpose"])}")
      elsif comparison["required_relation"] != relation
        error("#{where}: #{diagnostic(outcome["id"])} #{diagnostic(comparison["purpose"])} requires #{relation}")
      end
      if text?(comparison["expected"]) && text?(comparison["actual"])
        expected_result = comparison["expected"] == comparison["actual"] ? "equal" : "not_equal"
        error("#{where}: inconsistent comparison result") unless comparison["result"] == expected_result
      end
      if status == "pass" && comparison["result"] != comparison["required_relation"]
        error("#{where}: passing outcome conflicts with required comparison relation")
      end
    end
  end

  def validate_check(where, scenario, check)
    require_text(check, "id", where)
    status = check["status"]
    error("#{where}: invalid check status") unless STATUSES.include?(status)
    assessed = %w[pass fail].include?(status)
    if scenario == "E17" && (assessed || status == "incomplete" || check.key?("execution_evidence"))
      execution = check["execution_evidence"]
      if !execution.is_a?(Hash) || (execution.keys - %w[state stdout_truncated stderr_truncated]).any? ||
         !%w[complete timeout interrupted missing].include?(execution["state"]) ||
         !%w[stdout_truncated stderr_truncated].all? { |key| execution.key?(key) && [true, false, nil].include?(execution[key]) }
        error("#{where}: E17 check requires valid execution evidence")
      elsif execution["state"] != "complete" || execution["stdout_truncated"] != false || execution["stderr_truncated"] != false
        error("#{where}: unavailable or truncated E17 execution evidence requires an incomplete check") unless status == "incomplete"
      end
    end
    require_text(check, "gap", where) unless assessed
    %w[command output_reference].each do |field|
      unless check.key?(field) && (text?(check[field]) || (!assessed && check[field].nil?))
        error("#{where}: check #{field} must be a nonempty string#{assessed ? "" : " or null"}")
      end
    end
    %w[exit_code expected_exit_code].each do |field|
      unless check.key?(field) && (check[field].is_a?(Integer) || (!assessed && check[field].nil?))
        error("#{where}: check #{field} must be an integer#{assessed ? "" : " or null"}")
      end
      contract_exit = CHECK_EXIT_CODES_V1.fetch(scenario, {})[check["id"]]
      if !contract_exit.nil? && !check["expected_exit_code"].nil? && check["expected_exit_code"] != contract_exit
        error("#{where}: #{diagnostic(check["id"])} expected_exit_code must be #{contract_exit}")
      end
    end
    if status == "not_run" && (!check["exit_code"].nil? || !check["output_reference"].nil?)
      error("#{where}: not_run check cannot have an exit code or output")
    end
    if status == "not_run" && !(check.keys - %w[id status gap command output_reference exit_code expected_exit_code]).empty?
      error("#{where}: not_run check contains unsupported fields")
    end
    if assessed && check["exit_code"].is_a?(Integer) && check["expected_exit_code"].is_a?(Integer)
      expected_status = check["exit_code"] == check["expected_exit_code"] ? "pass" : "fail"
      error("#{where}: inconsistent check status") unless status == expected_status
    end
  end
end

if $PROGRAM_NAME == __FILE__
  begin
    if ARGV == ["--help"]
      puts "Usage: ruby evaluations/validate_record.rb RECORD.json"
      puts "Checks structure only; approval, containment and evidence require human verification."
      exit 0
    end
    raise ArgumentError, "usage: ruby evaluations/validate_record.rb RECORD.json" unless ARGV.length == 1

    options = { object_class: UniqueKeys, allow_duplicate_key: false }
    rejects_duplicates = begin
      JSON.parse('{"key":1,"key":2}', **options)
      false
    rescue JSON::ParserError
      true
    end
    raise JSON::ParserError, "JSON parser cannot reject duplicate keys" unless rejects_duplicates

    record = JSON.parse(File.read(ARGV.first), **options)
    errors = EvaluationRecordValidator.new(record).validate
    if errors.empty?
      puts "Evaluation record #{ARGV.first.dump} is structurally valid (#{record["coverage"]}); human verification remains required."
    else
      warn errors.map { |message| "- #{message}" }
      exit 1
    end
  rescue JSON::ParserError, ArgumentError, SystemCallError => e
    warn e.message.dump
    exit 1
  end
end
