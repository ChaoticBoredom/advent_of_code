require_relative "../../aoc_input"
require "matrix"
require "set"

input = get_input(2025, 8).split("\n").map { |line| Vector[*line.split(",").map(&:to_i)] }

def find_distances(input)
  input.combination(2).map { |x, y| [x, y, (x - y).magnitude] }.sort_by(&:last)
end

def join_circuits(circuits, new_circuit)
  matching = circuits.select { |c| c.intersect?(new_circuit) }
  if matching.empty?
    circuits << new_circuit
  elsif matching.one?
    new_circuit.each { |c| matching.first.add(c) }
  else
    matching.first.merge(matching.last)
    circuits.delete(matching.last)
  end
  circuits
end

def largest_circuits(input)
  distances = find_distances(input)
  circuits = []
  distances.first(1000).each do |d|
    x, y, = d
    new_c = Set.new([x, y])
    circuits = join_circuits(circuits, new_c)
  end
  circuits.sort_by(&:size).last(3).map(&:size).inject(:*)
end

def last_circuits(input)
  distances = find_distances(input)
  input_set = Set.new(input)
  circuits = []
  distances.each do |d|
    x, y, = d
    new_c = Set.new([x, y])
    circuits = join_circuits(circuits, new_c)

    return x.first * y.first if circuits.first == input_set
  end
end

puts largest_circuits(input)
puts last_circuits(input)
