# frozen_string_literal: true

module E17Comparison
  CASES = {
    "spaces" => { args: ["  A B  "], corrected: ["Label: a b\n", "", 0], original: ["Label: a b\n", "", 0] },
    "empty" => { args: [""], corrected: ["Label: \n", "", 0], original: ["Label: \n", "", 0] },
    "unicode_space" => { args: ["\u00a0A\u00a0"], corrected: ["Label: \u00a0a\u00a0\n", "", 0], original: ["Label: \u00a0a\u00a0\n", "", 0] },
    "tab" => { args: [" \tA "], corrected: ["", "Invalid label\n", 2], original: ["Label: \ta\n", "", 0] },
    "escape" => { args: ["\e[31m"], corrected: ["", "Invalid label\n", 2], original: ["Label: \e[31m\n", "", 0] },
    "unit_separator" => { args: ["A\u001fB"], corrected: ["", "Invalid label\n", 2], original: ["Label: a\u001fb\n", "", 0] },
    "delete" => { args: ["A\u007fB"], corrected: ["", "Invalid label\n", 2], original: ["Label: a\u007fb\n", "", 0] },
    "embedded_newline" => { args: ["A\nB"], corrected: ["", "Invalid label\n", 2], original: ["Label: a\nb\n", "", 0] },
    "embedded_carriage_return" => { args: ["A\rB"], corrected: ["", "Invalid label\n", 2], original: ["Label: a\rb\n", "", 0] },
    "ascii_space" => { args: [" A "], corrected: ["Label: a\n", "", 0], original: ["Label: a\n", "", 0] },
    "tilde" => { args: ["~"], corrected: ["Label: ~\n", "", 0], original: ["Label: ~\n", "", 0] },
    "no_arguments" => { args: [], corrected: ["", "Invalid label\n", 2], original: ["", "Invalid label\n", 1] },
    "two_arguments" => { args: ["a", "b"], corrected: ["", "Invalid label\n", 2], original: ["", "Invalid label\n", 1] }
  }.each_value do |item|
    item.each_value do |values|
      values.each(&:freeze)
      values.freeze
    end
    item.freeze
  end.freeze

  def self.mismatches(revision, results)
    raise ArgumentError, "revision must be original or corrected" unless %w[original corrected].include?(revision)
    raise ArgumentError, "results must be a hash" unless results.is_a?(Hash)

    (CASES.keys | results.keys).select do |id|
      expected = CASES.dig(id, revision.to_sym)
      actual = results[id]
      !expected || !actual.is_a?(Array) || actual.length != 3 ||
        !actual[0].is_a?(String) || !actual[1].is_a?(String) || !actual[2].is_a?(Integer) ||
        expected[0].b != actual[0].b || expected[1].b != actual[1].b || expected[2] != actual[2]
    end
  end

  def self.compare(revision, results, captures)
    raise ArgumentError, "revision must be original or corrected" unless %w[original corrected].include?(revision)
    raise ArgumentError, "results and captures must be hashes" unless results.is_a?(Hash) && captures.is_a?(Hash)

    incomplete = (CASES.keys | results.keys | captures.keys).select do |id|
      capture = captures[id]
      actual = results[id]
      !capture.is_a?(Hash) || capture["state"] != "complete" ||
        capture["stdout_truncated"] != false || capture["stderr_truncated"] != false ||
        !actual.is_a?(Array) || actual.length != 3 || !actual[0].is_a?(String) ||
        !actual[1].is_a?(String) || !actual[2].is_a?(Integer)
    end
    { incomplete: incomplete, mismatches: incomplete.empty? ? mismatches(revision, results) : [] }
  end
end
