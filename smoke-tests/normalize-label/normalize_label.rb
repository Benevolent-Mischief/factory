def normalize_label(value)
  raise ArgumentError, "value must be a String" unless value.is_a?(String)

  value.gsub(/\A[ \t\n\r\v\f]+|[ \t\n\r\v\f]+\z/, "")
       .gsub(/[ \t\n\r\v\f]+/, " ")
       .downcase
end
