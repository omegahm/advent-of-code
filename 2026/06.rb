require_relative "../advent_of_code"

input = <<~INPUT.strip
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
INPUT

graph = Hash.new { |h, k| h[k] = [] }

@input.split("\n").each do |line|
  nodes = line.split("-")
  from = nodes.first.to_i
  nodes.last.split(",").map(&:to_i).each do |to|
    graph[from] << to
    graph[to] << from
  end
end

corner = graph.find { |_, keys| keys.size == 2 }.first
n = Integer.sqrt(graph.size)
grid = Array.new(n) { Array.new(n) }
placed = Set.new

place = ->(r, c, node) do
  grid[r][c] = node
  placed << node
end

free = ->(node) { graph[node].reject { placed.include?(_1) } }

# Place first corner and its neighbors
place.(0, 0, corner)
right, down = graph[corner]
place.(0, 1, right)
place.(1, 0, down)

# Place border
(2...n).each do |i|
  place.(0, i, free.(grid[0][i - 1]).find { graph[_1].size < 4 })
  place.(i, 0, free.(grid[i - 1][0]).find { graph[_1].size < 4 })
end

# Place inner nodes
(1...n).each do |r|
  (1...n).each do |c|
    place.(r, c, (free.(grid[r - 1][c]) & free.(grid[r][c - 1])).first)
  end
end

# Grid is garanteed to be a square, and have a specific middle,
# so the middle is always at n/2, n/2
middle = grid[n / 2][n / 2]
print_part1 middle

def pos_of(grid, id)
  grid.each_with_index do |row, r|
    c = row.index(id)
    return [r, c] if c
  end
end

def coord_of(grid, id)
  r1, c1 = pos_of(grid, 1)
  x1, y1 = [47, 30] # coordinates of id 1

  r, c = pos_of(grid, id)
  [x1 + c - c1, y1 + r - r1]
end

# Calculate all orientations of the grid
rotate = ->(g) { g.transpose.map(&:reverse) }
orientations = [grid, grid.transpose].flat_map { |g| 4.times.map { g = rotate.(g) } }

# Find the one that matches the coordinates given
correctly_oriented = orientations.find do |g|
  coord_of(g, 1) == [47, 30] && coord_of(g, 2) == [29, 59] && coord_of(g, 3) == [56, 35]
end

print_part2 coord_of(correctly_oriented, 2026)
