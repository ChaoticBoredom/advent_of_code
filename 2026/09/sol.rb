require_relative "../../aoc_input"

input = get_input(2026, 9)

DIRECTIONS = [
  [0, 1,  ["|", "F", "7"], ["|", "L", "J"]],
  [0, -1, ["|", "L", "J"], ["|", "F", "7"]],
  [1, 0,  ["-", "F", "L"], ["-", "7", "J"]],
  [-1, 0, ["-", "7", "J"], ["-", "F", "L"]],
].freeze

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

def get_candidates(required, open_spots)
  if required.size == 2
    required.inject(:&)
  elsif (required.size + open_spots.size) == 2
    (required + open_spots).inject(:&)
  else
    []
  end
end

def check_adjacent(board, x, y)
  required = []
  open_spots = []

  DIRECTIONS.each do |(dx, dy, my_pipes, neighbor_pipes)|
    neighbor = board[[x + dx, y + dy]]
    next if neighbor.nil? || neighbor == "#"

    if neighbor == "."
      open_spots << my_pipes
    elsif neighbor_pipes.include?(neighbor)
      required << my_pipes
    end
  end

  candidates = get_candidates(required, open_spots)

  candidates.one? ? candidates.first : nil
end

def solve_board(board)
  loop do
    changed = false

    board.each do |coord, char|
      next unless char == "."

      solved_pipe = check_adjacent(board, *coord)
      if solved_pipe
        board[coord] = solved_pipe
        changed = true
      end
    end

    break unless changed
  end
end

PIPE_EDGES = {
  "|" => [[0, -1], [0, 1]],
  "-" => [[-1, 0], [1, 0]],
  "L" => [[0, -1], [1, 0]],
  "J" => [[0, -1], [-1, 0]],
  "7" => [[0, 1], [-1, 0]],
  "F" => [[0, 1], [1, 0]],
}.freeze

def solve_elegant(board)
  cells = board.reject { |_, v| v == "#" }.keys
  inc_edges = Hash.new { |h, k| h[k] = [] }
  edges = {}

  cells.each do |(x, y)|
    [[1, 0], [0, 1]].each do |(dx, dy)|
      nb = [x + dx, y + dy]
      next unless board.key?(nb) && board[nb] != "#"
      e = [[x, y], nb].sort
      edges[e] = nil
      inc_edges[[x, y]] << e
      inc_edges[nb] << e
    end
  end

  # Lock edges forced by initial pipes
  cells.each do |(x, y)|
    ch = board[[x, y]]
    next if ch == "."
    req = PIPE_EDGES[ch]
    [[0, 1], [0, -1], [1, 0], [-1, 0]].each do |(dx, dy)|
      e = [[x, y], [x + dx, y + dy]].sort
      next unless edges.key?(e)
      val = req.include?([dx, dy])
      return nil if !edges[e].nil? && edges[e] != val
      edges[e] = val
    end
  end

  search = lambda do |st|
    st = st.dup
    parent = nil
    find = ->(c) { parent[c] == c ? c : parent[c] = find.call(parent[c]) }

    loop do
      changed = false

      # 1. Local degree-2 propagation
      cells.each do |c|
        inc = inc_edges[c]
        on  = inc.count { |e| st[e] == true }
        und = inc.select { |e| st[e].nil? }
        return nil if on > 2 || on + und.size < 2

        if on == 2 && !und.empty?
          und.each { |e| st[e] = false }
          changed = true
        elsif on + und.size == 2 && !und.empty?
          und.each { |e| st[e] = true }
          changed = true
        end
      end

      # 2. Union-Find: prune premature cycles AND forbid undecided edges that would close one!
      parent = cells.each_with_object({}) { |c, h| h[c] = c }
      on_edges = st.select { |_, v| v == true }.keys
      on_edges.each do |(a, b)|
        ra, rb = find.call(a), find.call(b)
        if ra == rb
          return on_edges.size == cells.size ? st : nil
        end
        parent[rb] = ra
      end

      if on_edges.size + 1 < cells.size
        st.each do |(a, b), v|
          next unless v.nil?
          if find.call(a) == find.call(b)
            st[[a, b]] = false
            changed = true
          end
        end
      end

      break unless changed
    end

    # 3. Pick an undecided edge touching a cell that already has 1 active edge
    pick_cell = cells.find { |c| inc_edges[c].count { |e| st[e] == true } == 1 && inc_edges[c].any? { |e| st[e].nil? } }
    pick = pick_cell ? inc_edges[pick_cell].find { |e| st[e].nil? } : st.key(nil)
    return nil unless pick

    search.call(st.merge(pick => true)) || search.call(st.merge(pick => false))
  end

  final_edges = search.call(edges)
  return nil unless final_edges

  board.each_with_object({}) do |(coord, ch), out|
    if ch == "#"
      out[coord] = "#"
    else
      dirs = [[0, 1], [0, -1], [1, 0], [-1, 0]].select { |(dx, dy)| final_edges[[coord, [coord[0] + dx, coord[1] + dy]].sort] == true }
      out[coord] = PIPE_EDGES.key(dirs) || PIPE_EDGES.key(dirs.reverse)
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
solve_board(board)

puts print_time(board)

board_pt2 = solve_elegant(board)

puts print_time(board_pt2)
