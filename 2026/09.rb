require_relative "../advent_of_code"

input = <<~INPUT.strip
...#..
......
F...F.
L..7..
......
...#..
INPUT

grid = @input.split("\n").map(&:chars)
possibilities = Hash.new { |h, p| h[p] = [] }

CONNECTIONS = { "|" => "UD", "-" => "LR", "F" => "DR", "7" => "DL", "L" => "UR", "J" => "UL" }
DIRECTIONS = { "U" => [0, -1, "D"], "D" => [0, 1, "U"], "L" => [-1, 0, "R"], "R" => [1, 0, "L"] }

def neighbor(grid, x, y)
  return "#" unless y.between?(0, grid.size - 1) && x.between?(0, grid[0].size - 1)

  grid[y][x]
end

def find_tile_possibilities(grid, x, y)
  return [] if grid[y][x] != "."

  CONNECTIONS.keys.select do |tile|
    DIRECTIONS.all? do |dir, (dx, dy, back)|
      other = neighbor(grid, x + dx, y + dy)
      next true if other == "."

      CONNECTIONS[tile].include?(dir) == CONNECTIONS.fetch(other, "").include?(back)
    end
  end
end

grid.each_with_index do |row, y|
  row.each_with_index do |cell, x|
    possibilities[[x, y]] = find_tile_possibilities(grid, x, y)
  end
end

done = false

until done
  done = true

  next_tiles = possibilities.select { |_, v| v.size == 1 }
  next_tiles.each do |next_tile|
    done = false
    x, y = next_tile[0]
    grid[y][x] = next_tile[1][0]
  end

  possibilities = Hash.new { |h, p| h[p] = [] }
  grid.each_with_index do |row, y|
    row.each_with_index do |cell, x|
      possibilities[[x, y]] = find_tile_possibilities(grid, x, y)
    end
  end
end

SCORE = { "|" => 2, "-" => 3, "F" => 5, "7" => 7, "L" => 11, "J" => 13 }

score = 0
grid.each_with_index do |row, y|
  row.each_with_index do |cell, x|
    score += SCORE.fetch(grid[y][x], 0) * (1 + y + x * 1000)
  end
end

print_part1 score

class Board
  def initialize(grid)
    @grid = grid
    @cells = []
    @edges = Hash.new { |h, k| h[k] = {} }
    @state = {}
    @ends = {}
    @on_count = 0
    @queue = []

    grid.each_with_index do |row, y|
      row.each_with_index do |tile, x|
        next if tile == "#"

        @cells << [x, y]
        DIRECTIONS.each do |dir, (dx, dy)|
          nx, ny = x + dx, y + dy
          next unless ny.between?(0, grid.size - 1) && nx.between?(0, grid[0].size - 1)
          next if grid[ny][nx] == "#"

          @edges[[x, y]][dir] = [[x, y], [nx, ny]].sort
        end
      end
    end
  end

  def solve
    @cells.each do |x, y|
      tile = @grid[y][x]
      next if tile == "."

      DIRECTIONS.each_key do |dir|
        edge = @edges[[x, y]][dir]
        wanted = CONNECTIONS[tile].include?(dir)

        assign(edge, wanted ? :on : :off) if edge
      end
    end

    @queue.concat(@cells)
    propagate
    self
  end

  def solved? = @on_count == @cells.size

  def tiles
    @cells.to_h do |cell|
      dirs = @edges[cell].select { |_, e| @state[e] == :on }.keys.sort.join
      [cell, CONNECTIONS.find { |_, c| c.chars.sort.join == dirs }&.first || "."]
    end
  end

private
  def assign(edge, value)
    current = @state[edge]
    return if current == value

    @state[edge] = value
    join(*edge) if value == :on
    @queue.concat(edge)
  end

  def join(a, b)
    end_a = @ends[a] || a
    end_b = @ends[b] || b

    if end_a == b
      @on_count += 1
      return
    end

    @on_count += 1
    @ends.delete(a)
    @ends.delete(b)
    @ends[end_a] = end_b
    @ends[end_b] = end_a

    closing = [end_a, end_b].sort
    if @on_count < @cells.size - 1 && @state[closing].nil? && @edges[end_a].value?(closing)
      assign(closing, :off)
    end
  end

  def propagate
    until @queue.empty?
      cell = @queue.pop
      edges = @edges[cell].values
      on = edges.count { @state[_1] == :on }
      unknown = edges.select { @state[_1].nil? }

      next if unknown.empty?

      if on == 2
        unknown.each { assign(_1, :off) }
      elsif on + unknown.size == 2
        unknown.each { assign(_1, :on) }
      end
    end
  end
end

grid = @input.split("\n").map(&:chars)
board = Board.new(grid).solve

print_part2 board.tiles.sum { |(x, y), tile| SCORE.fetch(tile, 0) * (1 + y + x * 1000) }
