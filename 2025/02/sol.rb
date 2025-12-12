require_relative "../../aoc_input"

input = get_input(2025, 2).chomp.split(",")

def invalid_id?(id, regex)
  check = id.match(regex)
  !check.nil?
end

def solve(input, regex)
  invalid = 0
  input.each do |id_range|
    first, last = id_range.split("-")
    (first..last).each do |id|
      invalid += id.to_i if invalid_id?(id, regex)
    end
  end
  invalid
end

puts solve(input, /^(.+)\1$/)
puts solve(input, /^(.+)\1+$/)
