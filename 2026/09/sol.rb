require_relative "../../aoc_input"

input = get_input(2026, 9)

CARDINALS = [[0, 1], [0, -1], [1, 0], [-1, 0]].freeze

PIPE_EDGES = {
  "|" => [[0, -1], [0, 1]],
  "-" => [[-1, 0], [1, 0]],
  "L" => [[0, -1], [1, 0]],
  "J" => [[0, -1], [-1, 0]],
  "7" => [[0, 1], [-1, 0]],
  "F" => [[0, 1], [1, 0]],
}.freeze

PRINT_TIMES = {
  "|" => 2,
  "-" => 3,
  "F" => 5,
  "7" => 7,
  "L" => 11,
  "J" => 13,
}.freeze

def parse_input(input)
  board = {}

  input.split("\n").each_with_index do |line, y|
    line.chars.each_with_index do |char, x|
      board[[x, y]] = char
    end
  end

  board
end

def collect_edges(board, cells)
  inc_edges = Hash.new { |h, k| h[k] = [] }
  edges = {}

  cells.each do |(x, y)|
    [[1, 0], [0, 1]].each do |(dx, dy)|
      nb = [x + dx, y + dy]
      next unless board.key?(nb) && board[nb] != "#"

      edge = [[x, y], nb].sort
      edges[edge] = nil
      inc_edges[[x, y]] << edge
      inc_edges[nb] << edge
    end
  end

  [inc_edges, edges]
end

def build_graph(board)
  cells = board.reject { |_, v| v == "#" }.keys

  inc_edges, edges = collect_edges(board, cells)

  cells.each do |(x, y)|
    char = board[[x, y]]
    next if char == "."

    CARDINALS.each do |(dx, dy)|
      edge = [[x, y], [x + dx, y + dy]].sort
      edges[edge] = PIPE_EDGES[char].include?([dx, dy]) if edges.key?(edge)
    end
  end

  [cells, inc_edges, edges]
end

def fill_forced_edges(cells, inc_edges, edges)
  changed = false

  cells.each do |cell|
    inc = inc_edges[cell]
    on  = inc.count { |e| edges[e] == true }
    und = inc.select { |e| edges[e].nil? }
    return :invalid if on > 2 || on + und.size < 2

    if on == 2 && !und.empty?
      und.each { |e| edges[e] = false }
      changed = true
    elsif on + und.size == 2 && !und.empty?
      und.each { |e| edges[e] = true }
      changed = true
    end
  end

  changed
end

def forbid_cycles(cells, edges)
  parent = cells.each_with_object({}) { |c, h| h[c] = c }
  find = ->(c) { parent[c] == c ? c : parent[c] = find.call(parent[c]) }
  on_edges = edges.select { |_, v| v == true }.keys

  on_edges.each do |(a, b)|
    ra = find.call(a)
    rb = find.call(b)

    return (on_edges.size == cells.size ? :solved : :invalid) if ra == rb

    parent[rb] = ra
  end

  return false if on_edges.size + 1 >= cells.size

  changed = false
  edges.each do |(a, b), val|
    next unless val.nil? && find.call(a) == find.call(b)

    edges[[a, b]] = false
    changed = true
  end

  changed
end

def search_loop(cells, inc_edges, edges)
  st = edges.dup

  loop do
    deg_res = fill_forced_edges(cells, inc_edges, st)
    return nil if deg_res == :invalid

    cyc_res = forbid_cycles(cells, st)
    return st if cyc_res == :solved
    return nil if cyc_res == :invalid

    break unless deg_res || cyc_res
  end

  pick_cell = cells.find { |c| inc_edges[c].count { |e| st[e] == true } == 1 && inc_edges[c].any? { |e| st[e].nil? } }
  pick = pick_cell ? inc_edges[pick_cell].find { |e| st[e].nil? } : st.key(nil)
  return nil unless pick

  search_loop(cells, inc_edges, st.merge(pick => true)) ||
    search_loop(cells, inc_edges, st.merge(pick => false))
end

def edges_to_board(board, edges)
  board.each_with_object({}) do |(coord, char), out|
    if char == "#"
      out[coord] = "#"
    else
      dirs = CARDINALS.select { |(dx, dy)| edges[[coord, [coord[0] + dx, coord[1] + dy]].sort] == true }
      out[coord] = PIPE_EDGES.key(dirs) || PIPE_EDGES.key(dirs.reverse) || "."
    end
  end
end

def print_time(board)
  board.sum do |(x, y), v|
    if PRINT_TIMES.key?(v)
      (1 + y + 1000 * x) * PRINT_TIMES[v]
    else
      0
    end
  end
end

def print_board(board)
  max_x = board.keys.map(&:first).max
  max_y = board.keys.map(&:last).max
  (0..max_y).each do |y|
    puts (0..max_x).map { |x| board[[x, y]] }.join
  end
end

board = parse_input(input)
cells, inc_edges, edges = build_graph(board)

board_pt1 = edges.dup
loop { break unless fill_forced_edges(cells, inc_edges, board_pt1) == true }
puts print_time(edges_to_board(board, board_pt1))

board_pt2 = search_loop(cells, inc_edges, edges)
puts print_time(edges_to_board(board, board_pt2))
