require_relative "../../aoc_input"

input = get_input(2025, 12).split("\n\n")
regions = input.pop.split("\n")
presents = input.map { |v| v.split("\n") }.to_h { |v| [v.shift.to_i, v] }
present_sizes = presents.map { |k, v| v.join.count("#") }

def presents_too_big?(region, present_sizes)
  area, presents = region.split(": ")
  area = area.split("x").map(&:to_i).inject(:*)
  area < presents.split.map(&:to_i).map.with_index { |v, i| v * present_sizes[i] }.sum
end

puts regions.map { |r| presents_too_big?(r, present_sizes) }.count(false)
