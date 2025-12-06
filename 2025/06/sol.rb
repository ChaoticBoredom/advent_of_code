require_relative "../../aoc_input"

input = get_input(2025, 6).split("\n")

def simple_solve(input)
  input.map(&:split).transpose.map do |line|
    op = line.pop
    line.map(&:to_i).inject(op)
  end
end

def correct_solve(input)
  res = input.map { |l| l.split("") }.transpose.map(&:join)
  problem = []
  result = res.map do |val|
    unless val.strip.empty?
      problem << val
      next
    end

    res = solve_problem(problem)
    problem = []
    res
  end

  result << solve_problem(problem)
end

def solve_problem(problem)
  op = problem.join.scan(/\+|\*/).first
  problem.map(&:to_i).inject(op)
end

puts simple_solve(input).sum
puts correct_solve(input).compact.sum
