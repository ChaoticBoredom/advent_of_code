require_relative "../../aoc_input"
require "set"

input = get_input(2026, 3).chomp.split("\n")

def get_coordinates(input)
  coords = Set.new

  input.each_with_index do |line, j|
    indices = line.enum_for(:scan, "#").map { Regexp.last_match.begin(0) }
    indices.each { |i| coords << [i, j] }
  end

  coords
end

def find_squares(input)
  coords = get_coordinates(input)

  squares = 0
  coords.to_a.combination(2) do |(x1, y1), (x2, y2)|
    next if x1 == x2 || y1 == y2
    next unless x1 < x2 && y1 < y2
    next unless (x2 - x1) == (y2 - y1)
    next unless coords.include?([x2, y1]) && coords.include?([x1, y2])

    squares += 1
  end

  squares
end

def find_rot_squares(input)
  coords = get_coordinates(input)

  squares = 0
  coords.to_a.combination(2) do |(x1, y1), (x2, y2)|
    dx = x2 - x1
    dy = y2 - y1

    point3 = [x1 - dy, y1 + dx]
    point4 = [x2 - dy, y2 + dx]

    next unless coords.include?(point3)
    next unless coords.include?(point4)

    squares += 1
  end

  squares / 2
end

puts find_squares(input)
puts find_rot_squares(input)
