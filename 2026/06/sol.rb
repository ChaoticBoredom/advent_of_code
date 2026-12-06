require_relative "../../aoc_input"
require "set"

ANCHORS = { 1 => [47, 30], 2 => [29, 59], 3 => [56, 35] }.freeze

input = get_input(2026, 6).chomp

def parse_input(input)
  graph = Hash.new { |h, key| h[key] = Set.new }

  input.each_line do |line|
    k_str, ids_str = line.split("-")
    k = k_str.to_i

    ids_str.split(",").each do |id_str|
      id = id_str.to_i

      graph[k] << id
      graph[id] << k
    end
  end

  graph
end

def chart_graph(graph, start)
  distances = { start => 0 }
  queue = [[start, 0]]

  until queue.empty?
    curr, dist = queue.shift

    graph[curr].each do |adj|
      next if distances.key?(adj)

      distances[adj] = dist + 1
      queue << [adj, dist + 1]
    end
  end

  distances
end

def find_center(graph)
  dist = graph.keys.to_h { |i| [i, chart_graph(graph, i).values.max] }
  min_dist = dist.values.min

  dist.select { |_, dist| dist == min_dist }.keys
end

def candidate_coords(p1, p2, p3, r1, r2, r3)
  (-r1..r1).each_with_object([]) do |dx, matches|
    rem = r1 - dx.abs
    x = p1[0] + dx
    [-rem, rem].uniq.each do |dy|
      y = p1[1] + dy
      matches << [x, y] if (x - p2[0]).abs + (y - p2[1]).abs == r2 &&
                           (x - p3[0]).abs + (y - p3[1]).abs == r3
    end
  end
end

def find_id(graph, target)
  (id1, p1), (id2, p2), (id3, p3) = ANCHORS.to_a
  d1, d2, d3 = [id1, id2, id3].map { |id| chart_graph(graph, id) }

  cands = graph.keys.to_h do |node|
    [node, ANCHORS.key?(node) ? [ANCHORS[node]] : candidate_coords(p1, p2, p3, d1[node], d2[node], d3[node])]
  end

  while cands[target].size > 1
    solved = cands.select { |_, pts| pts.size == 1 }.transform_values(&:first)
    taken = solved.values.to_set

    cands.each do |node, pts|
      next if pts.size == 1

      pts.reject! { |pt| taken.include?(pt) }
      graph[node].each do |adj|
        next unless (adj_pt = solved[adj])

        pts.select! { |x, y| (x - adj_pt[0]).abs + (y - adj_pt[1]).abs == 1 }
      end
    end
  end

  cands[target].first
end

graph = parse_input(input)

puts find_center(graph)
puts find_id(graph, 2026).join(",")
