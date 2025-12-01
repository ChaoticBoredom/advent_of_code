require_relative "../../aoc_input"

input = get_input(2025, 1).split("\n").map { |x| dir, num = x.match(/(R|L)(\d+)/).captures; [dir, num.to_i] }

def brute_force(input, count_all)
  index = 50
  zero_counts = 0

  input.each do |dir, count|
    count.times do
      index += (dir == "R" ? 1 : -1)
      index %= 100
      zero_counts += 1 if index.zero? && count_all
    end
    zero_counts += 1 if index.zero? && !count_all
  end
  zero_counts
end

puts brute_force(input, false)
puts brute_force(input, true)
