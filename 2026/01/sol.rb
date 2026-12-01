require_relative "../../aoc_input"

input = get_input(2026, 1).split("\n")

sorted_list = input.tally.sort_by { |_, v| -v }.to_h.keys

puts sorted_list.first(3).map(&:to_i).inject(:*)
puts sorted_list.last(3).map(&:to_i).inject(:*)
