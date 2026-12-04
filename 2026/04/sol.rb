require_relative "../../aoc_input"

input = get_input(2026, 4).chomp.split("\n")

def min_pattern_size(barcode)
  known_chars = barcode.chars.reject { |c| c == "?" }.uniq
  return 1 if known_chars.empty? || known_chars.one?

  (known_chars.count..barcode.length).find do |len|
    pattern = Array.new(len)

    barcode.length.times.all? do |i|
      char = barcode[i]
      next true if char == "?"

      slot = i % len
      pattern[slot] ||= char
      pattern[slot] == char
    end
  end
end

puts input.sum { |barcode| min_pattern_size(barcode) }
puts min_pattern_size(input.join)
