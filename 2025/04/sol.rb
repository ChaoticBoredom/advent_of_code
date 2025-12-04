require_relative "../../aoc_input"

ADJACENTS = [
  [0, 1],
  [0, -1],
  [1, 0],
  [-1, 0],
  [1, 1],
  [1, -1],
  [-1, 1],
  [-1, -1],
].freeze

input = get_input(2025, 4).split("\n").map { |line| line.split("") }
input_hash = {}
input.each_with_index do |line, y|
  line.each_with_index do |c, x|
    input_hash[[x, y]] = c if c == "@"
  end
end

def find_adjacent_rolls(loc_x, loc_y, input)
  adjacent_rolls = 0

  ADJACENTS.each do |x, y|
    next if (loc_y + y).negative?
    next if (loc_x + x).negative?

    adjacent_rolls += 1 if input[[x + loc_x, y + loc_y]] == "@"
  end

  adjacent_rolls
end

def roll_call(input)
  movable = 0
  input.each_key do |x, y|
    movable += 1 if find_adjacent_rolls(x, y, input) < 4
  end
  movable
end

def clean_rolls(input)
  removed = 0

  ret_input = input.dup

  input.each_key do |x, y|
    if find_adjacent_rolls(x, y, input) < 4
      ret_input.delete([x, y])
      removed += 1
    end
  end
  [removed, ret_input]
end

def total_removed(input)
  new_input = []
  removed = 0
  while new_input != input
    new_input = input.dup
    rem, input = clean_rolls(input)

    removed += rem
  end

  removed
end

puts roll_call(input_hash)
puts total_removed(input_hash)
