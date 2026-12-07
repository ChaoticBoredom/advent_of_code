require_relative "../../aoc_input"

EPSILON = 1e-9

def read_line(line)
  case line
  when /^([A-Z]+) is at ([+-]?\d+),([+-]?\d+)$/
    point, x, y = Regexp.last_match[1..3]
    [{ point => 1.0 }, x.to_i, y.to_i]
  when /^([A-Z]+) is ([+-]?\d+),([+-]?\d+) from ([A-Z]+)$/
    point, x_diff, y_diff, origin = Regexp.last_match[1..4]
    [{ point => 1.0, origin => -1.0 }, x_diff.to_i, y_diff.to_i]
  when /^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$/
    point, pos1, pos2 = Regexp.last_match[1..3]
    [{ point => 2.0, pos1 => -1.0, pos2 => -1.0 }, 0.0, 0.0]
  end
end

def isolate_point(equation, target_point)
  terms, x, y = equation
  divisor = terms[target_point]

  scaled_terms = terms.transform_values { |multi| multi / divisor }
  [scaled_terms, x / divisor, y / divisor]
end

def substitute_point(equation, target_point, replacement)
  terms, x, y = equation
  return equation unless terms.key?(target_point)

  terms = terms.dup
  factor = terms.delete(target_point)
  rep_terms, rep_x, rep_y = replacement

  rep_terms.each do |point, multiplier|
    next if point == target_point

    updated = terms.fetch(point, 0.0) - (factor * multiplier)
    updated.abs < EPSILON ? terms.delete(point) : (terms[point] = updated)
  end

  [terms, x - (factor * rep_x), y - (factor * rep_y)]
end

def simplify_with_known(equation, isolated_equations)
  equation[0].keys.reduce(equation) do |current_eq, point|
    if isolated_equations.key?(point)
      substitute_point(current_eq, point, isolated_equations[point])
    else
      current_eq
    end
  end
end

def solve_coords(input)
  isolated = {}

  input.each do |line|
    equation = simplify_with_known(read_line(line), isolated)
    pivot_point = equation[0].keys.first
    next unless pivot_point

    equation = isolate_point(equation, pivot_point)

    isolated.transform_values! { |point| substitute_point(point, pivot_point, equation) }
    isolated[pivot_point] = equation
  end

  isolated.each_with_object({}) do |(point, (terms, x, y)), coords|
    coords[point] = [x.to_i, y.to_i] if terms.size == 1
  end
end

input = get_input(2026, 7).chomp.split("\n")
coords = solve_coords(input)

puts coords["SHOVEL"].join(",")
puts coords["X"].join(",")
