require_relative "../../aoc_input"
require "set"

input = get_input(2026, 5).chomp

def parse_buttons(buttons)
  buttons.map do |button|
    case button
    when /\*(\d+)/ then [:mul, Regexp.last_match(1).to_i]
    when /\/(\d+)/ then [:div, Regexp.last_match(1).to_i]
    when /(\d+)->(\d+)/ then [:swp, Regexp.last_match(1), Regexp.last_match(2)]
    when /(\d+)/ then [:add, Regexp.last_match(1)]
    when /oct/ then [:oct]
    when /bksp/ then [:drop]
    end
  end
end

def button_press(input, button)
  op, arg1, arg2 = button
  res = case op
        when :mul then input * arg1
        when :div then input / arg1
        when :swp then input.to_s.gsub(arg1, arg2).to_i
        when :add then (input.to_s + arg1).to_i
        when :oct then input.to_s(8).to_i
        when :drop then input.to_s.chop.to_i
        end
  res > 9999 ? input : res
end

def three_button_presses(buttons)
  numbers = Set.new
  options = (1..3).flat_map do |n|
    buttons.repeated_permutation(n).to_a
  end

  options.each do |a, b, c|
    num = button_press(0, a)
    num = button_press(num, b) unless b.nil?
    num = button_press(num, c) unless c.nil?
    numbers << num
  end

  numbers.sum
end

def infinite_button_presses(buttons)
  numbers = Set.new
  to_visit = [0]

  until to_visit.empty?
    current = to_visit.shift
    buttons.each do |btn|
      next_num = button_press(current, btn)

      to_visit << next_num if numbers.add?(next_num)
    end
  end

  numbers.sum
end

clean_buttons = parse_buttons(input.split(" "))
puts three_button_presses(clean_buttons)
puts infinite_button_presses(clean_buttons)
