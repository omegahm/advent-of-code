require_relative "../advent_of_code"

input = <<~INPUT.strip
57
57
55
57
76
78
57
45
43
78
43
76
43
78
57
45
57
76
43
43
76
INPUT

ids = @input.lines.tally.sort_by { |_, v| -v }.map { _1.first.to_i }
print_part1 ids.first(3).reduce(:*)
print_part2 ids.last(3).reduce(:*)
