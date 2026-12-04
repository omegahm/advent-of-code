require_relative "../advent_of_code"

input = <<~INPUT.strip
#.###
.##.#
##.##
.#.#.
.##.#
INPUT

map = @input.lines.map(&:strip).map(&:chars)
trees = map.flat_map.with_index do |row, y|
  row.map.with_index do |c, x|
    c == "#" ? [x, y] : nil
  end.compact
end

tree_set = trees.to_set

result1 = trees.group_by { |_, y| y }.sum do |y, row|
  row.map(&:first).combination(2).count do |x1, x2|
    d = x2 - x1
    tree_set.include?([x1, y + d]) && tree_set.include?([x2, y + d])
  end
end

print_part1 result1

result2 = trees.permutation(2).count do |(x1, y1), (x2, y2)|
  dx = x2 - x1
  dy = y2 - y1
  tree_set.include?([x1 - dy, y1 + dx]) && tree_set.include?([x2 - dy, y2 + dx])
end / 4

print_part2 result2
