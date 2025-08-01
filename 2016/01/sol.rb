require_relative "../../aoc_input"
require "matrix"

input = get_input(2016, 1)

dirs = {
  "N" => Vector[0, -1],
  "E" => Vector[1, 0],
  "S" => Vector[0, 1],
  "W" => Vector[-1, 0],
}

facing = "N"
loc = Vector[0, 0]
visited = [loc]
headquarters = nil

input.scan(/(R|L)(\d+)/) do |dir, count|
  increment = dirs.keys.index(facing) + (dir == "R" ? 1 : -1)
  increment = 0 if increment >= dirs.keys.size
  facing = dirs.keys[increment]
  count.to_i.times do
    loc += dirs[facing]
    if headquarters.nil?
      headquarters = loc if visited.include?(loc)
      visited << loc
    end
  end
end

puts loc.map(&:abs).sum

puts headquarters.map(&:abs).sum
