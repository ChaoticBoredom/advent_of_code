require_relative "../../aoc_input"

input = get_input(2026, 11).chomp.split("\n")

def solve_conditional(acc, cond)
  op, comp = cond.match(/\Aacc (<|>) (-?\d+)\z/).captures
  acc.public_send(op, comp.to_i)
end

def solve_acc(acc, line)
  case line
  when /\Aacc = acc \+ (-?\d+) if (.+)\z/
    acc += $1.to_i if solve_conditional(acc, $2)
  when /\Aacc = acc \+ (-?\d+)\z/
    acc += $1.to_i
  when /\Aacc = (-?\d+) - acc if (.+)\z/
    acc = $1.to_i - acc if solve_conditional(acc, $2)
  when /\Aacc = (-?\d+) - acc\z/
    acc = $1.to_i - acc
  end
  acc
end

def split_range(range, cond)
  op, comp_str = cond.match(/\Aacc (<|>) (-?\d+)\z/).captures
  comp = comp_str.to_i
  a = range.begin
  b = range.end

  if op == "<"
    true_r  = a <= comp - 1 ? (a..[b, comp - 1].min) : nil
    false_r = b >= comp     ? ([a, comp].max..b)     : nil
  else
    true_r  = b >= comp + 1 ? ([a, comp + 1].max..b) : nil
    false_r = a <= comp     ? (a..[b, comp].min)     : nil
  end

  [true_r, false_r]
end

def invert_range(range, mode, val)
  a = range.begin
  b = range.end
  mode == :add ? (a - val)..(b - val) : (val - b)..(val - a)
end

def reverse_range(range, line)
  mode, val_str, cond = case line
                        when /\Aacc = acc \+ (-?\d+)(?: if (.+))?\z/
                          [:add, $1, $2]
                        when /\Aacc = (-?\d+) - acc(?: if (.+))?\z/
                          [:sub, $1, $2]
                        end

  inverted = invert_range(range, mode, val_str.to_i)
  return [inverted] unless cond

  true_branch, = split_range(inverted, cond)
  _, false_branch = split_range(range, cond)
  [true_branch, false_branch].compact
end

def merge_ranges(ranges)
  ranges.sort_by(&:begin).each_with_object([]) do |r, merged|
    if merged.empty? || r.begin > merged.last.end + 1
      merged << r
    else
      merged[-1] = merged.last.begin..[merged.last.end, r.end].max
    end
  end
end

puts input.reduce(2026) { |acc, line| solve_acc(acc, line) }

ranges = input.reverse_each.reduce([2026..2026]) do |rs, line|
  merge_ranges(rs.flat_map { |r| reverse_range(r, line) })
end

puts ranges.sum(&:size)
