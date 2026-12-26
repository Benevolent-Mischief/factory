# frozen_string_literal: true

require "minitest/autorun"
require_relative "normalize_label"

class NormalizeLabelTest < Minitest::Test
  ASCII_WHITESPACE = [" ", "\t", "\n", "\r", "\v", "\f"].freeze

  def test_normalizes_mixed_whitespace_and_case
    assert_equal "ready to go", normalize_label(" \tReady\r\n \vTo\f\tGo \n")
  end

  def test_normalizes_each_ascii_whitespace_character
    ASCII_WHITESPACE.each do |char|
      assert_equal "label", normalize_label("#{char}LaBeL#{char}"), "whitespace byte #{char.ord}"
      assert_equal "", normalize_label(char * 2), "whitespace byte #{char.ord}"
    end
  end

  def test_collapses_mixed_internal_ascii_whitespace
    ASCII_WHITESPACE.repeated_permutation(2) do |first, second|
      assert_equal "a b", normalize_label("A#{first}#{second}B"),
                   "whitespace bytes #{first.ord}, #{second.ord}"
    end
  end

  def test_does_not_treat_other_characters_as_whitespace
    assert_equal "\u00a0a\u2003b\u00a0", normalize_label("\u00a0A\u2003B\u00a0")
    assert_equal "\0a\0", normalize_label("\0A\0")
  end

  def test_uses_ruby_lowercase_conversion
    input = "ÉİẞΣ"
    assert_equal input.downcase, normalize_label(input)
  end

  def test_normalizes_empty_string
    assert_equal "", normalize_label("")
  end

  def test_normalizes_whitespace_only_string
    assert_equal "", normalize_label(" \t\n ")
  end

  def test_accepts_string_subclasses
    subclass = Class.new(String)
    assert_equal "ready to go", normalize_label(subclass.new(" \tReady\nTo Go\r "))
  end

  def test_does_not_mutate_input
    input = +" \tReady\nTo Go\r "
    original = input.dup

    assert_equal "ready to go", normalize_label(input)
    assert_equal original, input
  end

  def test_accepts_frozen_strings_without_mutation
    input = " \tReady\nTo Go\r ".freeze
    assert_equal "ready to go", normalize_label(input)
    assert_equal " \tReady\nTo Go\r ", input
  end

  def test_rejects_nil
    assert_raises(ArgumentError) { normalize_label(nil) }
  end

  def test_rejects_other_non_strings
    string_like = Class.new do
      def to_str
        "label"
      end
    end.new

    [42, false, :label, [], Object.new, string_like].each do |value|
      assert_raises(ArgumentError, value.class.to_s) { normalize_label(value) }
    end
  end
end
