require_relative "../../aoc_input"
require "matrix"

input = get_input(2025, 7).split("\n")

def get_blank_map(input)
  map_hash = {}

  input.each.with_index do |line, y|
    line.chars.each.with_index do |c, x|
      next if c == "."

      map_hash[Vector[x, y]] = c
    end
  end
  map_hash
end

def drop_tachyons(tachyons, map_hash)
  split_count = 0
  tachyons.each do |t|
    next_drop = t.dup
    next_drop[1] += 1

    map_hash[next_drop] = "|" unless map_hash.key?(next_drop)

    next unless map_hash[next_drop] == "^"

    new_tachs = [-1, 1].map { |d| next_drop + Vector[d, 0] }
    new_tachs.each { |k| map_hash[k] = "|" }
    split_count += 1
  end
  [map_hash, split_count]
end

def count_splits(map_hash, line_count)
  start = map_hash.key("S")
  map_hash[start] = "|"
  splits = 0
  new_line = 0
  while new_line <= line_count
    tachs = map_hash.select { |k, v| k[1] == new_line && v == "|" }.keys
    map_hash, sc = drop_tachyons(tachs, map_hash)

    new_line += 1
    splits += sc
  end

  splits
end

def count_timelines(map_hash, line_count, current)
  @cached_timelines[current] ||= [Vector[-1, 0], Vector[1, 0]].sum do |change|
    branch = current + change
    branch += Vector[0, 1] while branch[1] < line_count && !map_hash.key?(branch)

    if branch[1] >= line_count
      1
    else
      count_timelines(map_hash, line_count, branch)
    end
  end
end

puts count_splits(get_blank_map(input), input.count)
blank_map = get_blank_map(input)
@cached_timelines = {}
puts count_timelines(blank_map, input.count, blank_map.key("S"))
