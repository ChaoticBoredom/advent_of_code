require_relative "../../aoc_input"

input = get_input(2025, 3).split("\n")

def get_max_joltage(bank, digits)
  bank = bank.split("").map(&:to_i)

  max_val = []
  max_val_ind = 0
  (0...digits).to_a.each do |i|
    max_val << bank.slice(max_val_ind..(-digits + i)).max
    max_val_ind = bank.slice(max_val_ind..).find_index(max_val.last) + max_val_ind + 1
  end
  max_val.join.to_i
end

puts input.map { |b| get_max_joltage(b, 2) }.sum
puts input.map { |b| get_max_joltage(b, 12) }.sum
