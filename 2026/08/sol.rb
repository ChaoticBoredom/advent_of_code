require_relative "../../aoc_input"

input = get_input(2026, 8)

PART_TWO = 100_000_000_000_000

seed = input.match(/Seed: (\w+)/)[1]
start = input.match(/Password start: (\d+)/)[1].to_i
length = input.match(/Password length: (\d+)/)[1].to_i

def length_calc(seed_len, index)
  lengths = [seed_len]
  step = 1
  while lengths.last <= index
    prev_len = lengths.last

    added = [[prev_len - (step - 1), 0].max, step].min
    lengths << prev_len + added
    step += 1
  end
  lengths
end

def char_at(index, seed, lengths)
  while index >= seed.length
    step = lengths.bsearch_index { |len| len > index }
    prev_len = lengths[step - 1]
    added = lengths[step] - prev_len

    offset = index - prev_len
    index = (step - 1) + (added - 1 - offset)
  end
  seed[index]
end

def solve(seed, start, length)
  max_index = (start - 1) + length - 1
  lengths = length_calc(seed.length, max_index)

  (0...length).map { |i| char_at((start - 1) + i, seed, lengths) }.join
end

puts solve(seed, start, length)
puts solve(seed, start + PART_TWO, length)
