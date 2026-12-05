require_relative "../advent_of_code"

input = <<~INPUT.strip
[9] [*9] [/2] [1->9] [oct] [bksp]
INPUT

def press(value, button)
  new_value =
    case button
    when /^\[(.)\]$/
      value * 10 + $1.to_i
    when /^\[\*(.)\]$/
      value * $1.to_i
    when /^\[\/(.)\]$/
      value / $1.to_i
    when /^\[(.)->(.)\]$/
      value.to_s.tr($1, $2).to_i
    when /^\[oct\]$/
      value.to_s(8).to_i
    when /^\[bksp\]$/
      value / 10
    end

  new_value >= 10_000 ? value : new_value
end

buttons = @input.split(" ").repeated_permutation(3)
result = ([0] + buttons.map do |perms|
  perms.reduce(0) { |value, button| press(value, button) }
end).uniq.sum

print_part1 result

buttons = @input.split(" ")
seen = Set.new([0])
queue = [0]

while (value = queue.shift)
  buttons.each do |button|
    new_value = press(value, button)
    queue << new_value if seen.add?(new_value)
  end
end

print_part2 seen.sum
