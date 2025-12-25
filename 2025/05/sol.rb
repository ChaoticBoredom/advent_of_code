require_relative "../../aoc_input"

ranges, available = get_input(2025, 5).split("\n\n")

ranges = ranges.split("\n").map { |r| r.split("-").map(&:to_i) }.map { |r| r.first..r.last }
available = available.split("\n").map(&:to_i)

def get_fresh_count(ranges, available)
  fresh = 0
  available.each do |id|
    ranges.each do |range|
      if range.include?(id)
        fresh += 1
        break
      end
    end
  end

  fresh
end

def collapse_ranges(ranges)
  collapsed_ranges = []

  ranges.sort_by { |x| [x.first, x.last] }.each_slice(2) do |x, y|
    if y.nil?
      collapsed_ranges << x
      break
    end
    if x.cover?(y.first) || y.cover?(x.first)
      collapsed_ranges << ([x.first, y.first].min..[x.last, y.last].max)
    else
      collapsed_ranges << x
      collapsed_ranges << y
    end
  end
  collapsed_ranges
end

def any_overlaps?(ranges)
  ranges.sort_by { |x| [x.first, x.last] }.each_cons(2) do |x, y|
    return true if x.cover?(y.first) || y.cover?(x.first)
  end
  false
end

def get_total_fresh(ranges)
  r = []
  while any_overlaps?(ranges)
    offset_range = ranges.shift if r.count == ranges.count
    r = ranges.dup
    ranges = collapse_ranges(ranges)

    ranges << offset_range unless offset_range.nil?
    ranges.uniq!
  end
  ranges.sum(&:size)
end

puts get_fresh_count(ranges, available)
puts get_total_fresh(ranges)
