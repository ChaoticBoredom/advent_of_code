require_relative "../../aoc_input"

@input = get_input(2025, 11).split("\n").to_h { |k| k.split(":") }
@input = @input.each { |k, v| @input[k] = v.strip.split }
@input["out"] = []
@cache = {}

def solve_simple(start, goal)
  if start == goal
    0
  elsif @input[start].include?(goal)
    1
  else
    @input[start].map { |v| solve_simple_cached(v, goal) }.sum
  end
end

def solve_simple_cached(start, goal)
  @cache[[start, goal]] ||= solve_simple(start, goal)
end

puts solve_simple("you", "out")

fft_then_dac = ["svr", "fft", "dac", "out"].each_cons(2).map { |v1, v2| solve_simple_cached(v1, v2) }
dac_then_fft = ["svr", "dac", "fft", "out"].each_cons(2).map { |v1, v2| solve_simple_cached(v1, v2) }

puts fft_then_dac.inject(:*) + dac_then_fft.inject(:*)
