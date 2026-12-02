require_relative "../../aoc_input"

input = get_input(2026, 2).chomp.split("")
RAW_ROUTE = ["r", "o", "y", "g", "b", "v"].freeze

def solve_part_one(input)
  current_step_count = 0
  current_stop = 0
  input.each do |next_stop|
    steps = RAW_ROUTE.index(next_stop)

    if steps < current_stop
      current_step_count += RAW_ROUTE.count - (current_stop - steps)
    elsif steps > current_stop
      current_step_count += steps - current_stop
    elsif steps == current_stop
      current_step_count += RAW_ROUTE.count
    end

    current_stop = steps
  end
  current_step_count
end

def solve_part_two(input)
  hashed_route = RAW_ROUTE.each_with_index.to_h
  hashed_route["r"] = 8
  new_input = input.sort_by { |c| -hashed_route[c] }

  solve_part_one(new_input)
end

puts solve_part_one(input)
puts solve_part_two(input)
