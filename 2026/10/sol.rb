require_relative "../../aoc_input"
require "set"

DIRS = [
  [1, 0],
  [0, 1],
  [-1, 0],
  [0, -1],
].freeze

maps = get_input(2026, 10).chomp.split("\n\n")

def parse_input(input)
  map = {}
  robots = []
  shelters = []

  input.each_with_index do |line, y|
    line.chars.each_with_index do |char, x|
      next if char == "#"

      case char
      when "@"
        robots << [x, y]
      when "S"
        shelters << [x, y]
      end

      map[[x, y]] = char
    end
  end

  [map, robots, shelters]
end

def find_shelter_distance(map, robots, shelters)
  dist = {}
  queue = []

  shelters.each do |pos|
    dist[pos] = 0
    queue << pos
  end

  head = 0

  while head < queue.size
    x, y = queue[head]
    head += 1
    next_dist = dist[[x, y]] + 1

    DIRS.each do |dx, dy|
      next_guess = [x + dx, y + dy]
      next unless map.key?(next_guess) && !dist.key?(next_guess)

      dist[next_guess] = next_dist
      queue << next_guess
    end
  end

  robots.map { |pos| dist[pos] }
end

def min_broadcast_steps(map, robots, shelters)
  dist = {}
  bfs_q = []
  shelters.each do |pos|
    dist[pos] = 0
    bfs_q << pos
  end

  head = 0
  while head < bfs_q.size
    x, y = bfs_q[head]
    head += 1
    nd = dist[[x, y]] + 1

    DIRS.each do |dx, dy|
      nxt = [x + dx, y + dy]
      next unless map.key?(nxt) && !dist.key?(nxt)

      dist[nxt] = nd
      bfs_q << nxt
    end
  end

  start_state = robots.sort.uniq
  h0 = start_state.map { |pos| dist[pos] }.max
  return 0 if h0.zero?

  buckets = []
  buckets[h0] = [start_state]
  best_g = { start_state => 0 }
  f = h0

  while f < buckets.size
    bucket = buckets[f]
    if bucket.nil? || bucket.empty?
      f += 1
      next
    end

    state = bucket.pop
    g = best_g[state]
    next if f > g + state.map { |pos| dist[pos] }.max

    next_g = g + 1

    DIRS.each do |dx, dy|
      next_state = state.map do |x, y|
        nxt = [x + dx, y + dy]
        map.key?(nxt) ? nxt : [x, y]
      end.sort.uniq

      h = next_state.map { |pos| dist[pos] }.max
      return next_g if h.zero?

      prev_g = best_g[next_state]
      next unless prev_g.nil? || next_g < prev_g

      best_g[next_state] = next_g
      next_f = next_g + h
      (buckets[next_f] ||= []) << next_state
    end
  end

  nil
end

def solve(maps)
  distances = maps.map do |input|
    map, robots, shelters = parse_input(input.split("\n"))

    yield(map, robots, shelters)
  end

  distances.inject(:*)
end

puts solve(maps) { |m, r, s| find_shelter_distance(m, r, s).sum }
puts solve(maps) { |m, r, s| min_broadcast_steps(m, r, s) }
