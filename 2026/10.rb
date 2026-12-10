require_relative "../advent_of_code"

input = <<~INPUT.strip
###################
#@#...#@....#@....#
#.#.#.#.###.#.#####
#...#.#.#.#.#.#...#
#.#####.#.#.#.#.#.#
#....S#...#S#...#S#
###################

#########################
#@..#.#@....#@..#.#@....#
#.###.#.#####.#.#.#####.#
#.....#.#...#.#.#.#.#...#
#####.#.#.###.###.#.#.###
#....S#....S#....S#....S#
#########################

#########################
#@..#...#@....#.#@......#
#.#.#.#.#.#####.#.#.#####
#.#...#.#.#.....#.#.....#
#.#######.#.###.#.#####.#
#...#...#.#...#.#.#...#.#
#.#.#.###.###.#.#.###.#.#
#.#....S#.....#S#...#..S#
#########################
INPUT

require "rb_heap"

result = @input.split("\n\n").map do |region|
  graph = {}
  dist = Hash.new(Float::INFINITY)
  starts = Set.new
  stops = Set.new
  queue = Heap.new { |a, b| a[0] < b[0] }

  map = region.split("\n").map(&:chars)
  map.each_with_index do |row, y|
    row.each_with_index do |elem, x|
      if elem == "@"
        starts << [x, y]
      elsif elem == "S"
        stops << [x, y]
      end

      if ".@S".include?(elem)
        graph[[x, y]] = []
        graph[[x, y]] << [x - 1, y] if x > 0 && ".@S".include?(row[x - 1])
        graph[[x, y]] << [x + 1, y] if x < row.size - 1 && ".@S".include?(row[x + 1])
        graph[[x, y]] << [x, y - 1] if y > 0 && ".@S".include?(map[y - 1][x])
        graph[[x, y]] << [x, y + 1] if y < map.size - 1 && ".@S".include?(map[y + 1][x])
      end
    end
  end

  starts.each do |start|
    dist[start] = 0
    queue << [0, *start]
  end

  until queue.empty?
    cost, *node = queue.pop
    next if cost > dist[node]

    graph[node].each do |(nx, ny)|
      alt = cost + 1
      neighbor = [nx, ny]

      if alt < dist[neighbor]
        dist[neighbor] = alt
        queue << [alt, *neighbor]
      end
    end
  end

  stops.sum { |x, y| dist[[x, y]] }
end.reduce(:*)

print_part1 result


routes = []

result = @input.split("\n\n").map do |region|
  graph = {}
  dist = Hash.new(Float::INFINITY)
  starts = []
  stops = Set.new
  queue = Heap.new { |a, b| a[0] < b[0] }

  to_stop = Hash.new(Float::INFINITY)
  came_from = {}

  map = region.split("\n").map(&:chars)
  map.each_with_index do |row, y|
    row.each_with_index do |elem, x|
      if elem == "@"
        starts << [x, y]
      elsif elem == "S"
        stops << [x, y]
        to_stop[[x, y]] = 0
      end

      if ".@S".include?(elem)
        graph[[x, y]] = []
        graph[[x, y]] << [x - 1, y] if x > 0 && ".@S".include?(row[x - 1])
        graph[[x, y]] << [x + 1, y] if x < row.size - 1 && ".@S".include?(row[x + 1])
        graph[[x, y]] << [x, y - 1] if y > 0 && ".@S".include?(map[y - 1][x])
        graph[[x, y]] << [x, y + 1] if y < map.size - 1 && ".@S".include?(map[y + 1][x])
      end
    end
  end

  bfs = stops.to_a

  until bfs.empty?
    x, y = bfs.shift

    graph[[x, y]].each do |nx, ny|
      next if to_stop[[nx, ny]] <= to_stop[[x, y]] + 1

      to_stop[[nx, ny]] = to_stop[[x, y]] + 1
      bfs << [nx, ny]
    end
  end

  h = ->(neighbors) { neighbors.map { to_stop[_1] }.max }
  steps = nil

  dist[starts] = 0
  queue << [h.(starts), 0, *starts]

  until queue.empty?
    _, cost, *node = queue.pop
    next if cost > dist[node]

    if node.all? { stops.include?(_1) }
      steps = cost
      route = []
      while came_from.key?(node)
        node, direction = came_from[node]
        route.unshift(direction)
      end
      routes << [map, starts, route]
      break
    end

    [[-1, 0], [1, 0], [0, -1], [0, 1]].each do |dx, dy|
      neighbors = node.map { |x, y| graph.key?([x + dx, y + dy]) ? [x + dx, y + dy] : [x, y] }.sort
      alt = cost + 1

      if alt < dist[neighbors]
        dist[neighbors] = alt
        came_from[neighbors] = [node, [dx, dy]]
        queue << [alt + h.(neighbors), alt, *neighbors]
      end
    end
  end

  steps
end.reduce(:*)

print_part2 result

BACKGROUND = [30, 30, 46].freeze
HEADER = [24, 24, 37].freeze
WALL = [69, 71, 90].freeze
STOP = [249, 226, 175].freeze
LABEL = [166, 173, 200].freeze
NAMES = { [-1, 0] => "L", [1, 0] => "R", [0, -1] => "U", [0, 1] => "D" }.freeze
FONT = {
  "0" => %w[111 101 101 101 111], "1" => %w[010 110 010 010 111], "2" => %w[111 001 111 100 111],
  "3" => %w[111 001 111 001 111], "4" => %w[101 101 111 001 001], "5" => %w[111 100 111 001 111],
  "6" => %w[111 100 111 101 111], "7" => %w[111 001 001 001 001], "8" => %w[111 101 111 101 111],
  "9" => %w[111 101 111 001 111], "U" => %w[101 101 101 101 111], "D" => %w[110 101 101 101 110],
  "L" => %w[100 100 100 100 111], "R" => %w[110 101 110 101 101], "S" => %w[111 100 111 001 111],
  "T" => %w[111 010 010 010 010], "E" => %w[111 100 110 100 111], "P" => %w[111 101 111 100 100],
  "O" => %w[111 101 101 101 111], "N" => %w[110 101 101 101 101], "/" => %w[001 001 010 100 100],
  " " => %w[000 000 000 000 000]
}.freeze

def hue_to_rgb(hue)
  sector = hue * 6
  rising = ((sector % 1) * 255).round
  falling = 255 - rising
  [[255, rising, 0], [falling, 255, 0], [0, 255, rising], [0, falling, 255], [rising, 0, 255], [255, 0, falling]][sector.floor % 6]
end

def dim(color, factor) = color.map { (_1 * factor + BACKGROUND[0] * (1 - factor)).round }

def animate(map, starts, route, path, fps: 30)
  tween = (600 / route.size).clamp(1, 6)
  cell = (800 / map[0].size).clamp(8, 24)
  scale = (cell / 4).clamp(2, 4)
  top = scale * 9
  width = map[0].size * cell
  height = map.size * cell + top
  floor = ->(x, y) { ".@S".include?(map[y][x]) }

  positions = [starts]
  route.each do |dx, dy|
    positions << positions.last.map { |x, y| floor.(x + dx, y + dy) ? [x + dx, y + dy] : [x, y] }
  end

  colors = starts.each_index.map { hue_to_rgb(_1.to_f / starts.size) }
  base = (BACKGROUND.pack("C3") * (width * height)).b
  fill = lambda do |buffer, x0, y0, w, h, color|
    row = color.pack("C3") * w
    (y0...y0 + h).each { |py| buffer[(py * width + x0) * 3, w * 3] = row }
  end
  text = lambda do |buffer, string, x, color, size = scale|
    y = (top - 5 * size) / 2
    string.each_char.with_index do |char, i|
      FONT.fetch(char).each_with_index do |bits, row|
        bits.each_char.with_index do |bit, col|
          fill.(buffer, x + (i * 4 + col) * size, y + row * size, size, size, color) if bit == "1"
        end
      end
    end
  end
  text_width = ->(string, size = scale) { (string.size * 4 - 1) * size }

  fill.(base, 0, 0, width, top, HEADER)
  map.each_with_index do |row, y|
    row.each_with_index do |tile, x|
      fill.(base, x * cell + 1, top + y * cell + 1, cell - 2, cell - 2, WALL) if tile == "#"
      next unless tile == "S"

      fill.(base, x * cell + 1, top + y * cell + 1, cell - 2, cell - 2, STOP)
      fill.(base, x * cell + 2, top + y * cell + 2, cell - 4, cell - 4, BACKGROUND)
    end
  end

  trail = cell / 3
  offset = (cell - trail) / 2
  frames = []
  render = lambda do |step, t|
    frame = base.dup
    direction = route[step]
    counter = "STEP #{[step + 1, route.size].min}/#{route.size}"
    label = direction ? NAMES.fetch(direction) : "DONE"
    big = direction ? scale + scale / 2 : scale
    text.(frame, counter, scale * 2, LABEL)
    text.(frame, label, width - scale * 2 - text_width.(label, big), STOP, big)

    positions[0..step].each do |robots|
      robots.each_with_index { |(x, y), i| fill.(frame, x * cell + offset, top + y * cell + offset, trail, trail, dim(colors[i], 0.45)) }
    end
    ease = t * t * (3 - 2 * t)
    bump = 0.25 * Math.sin(Math::PI * t)
    current = positions[step]
    following = positions[[step + 1, positions.size - 1].min]
    current.zip(following).each_with_index do |((x0, y0), (x1, y1)), i|
      dx, dy = direction && [x0, y0] == [x1, y1] ? direction.map { _1 * bump } : [(x1 - x0) * ease, (y1 - y0) * ease]
      px = ((x0 + dx) * cell).round
      py = ((y0 + dy) * cell).round
      fill.(frame, px + 1, top + py + 1, cell - 2, cell - 2, colors[i])
    end
    frame
  end

  fps.times { frames << render.(0, 0.0) }
  route.each_index do |step|
    tween.times { |f| frames << render.(step, f.to_f / tween) }
  end
  (fps * 2).times { frames << render.(route.size, 0.0) }

  filter = "split[a][b];[a]palettegen=reserve_transparent=0[p];[b][p]paletteuse=dither=none"
  IO.popen(["ffmpeg", "-y", "-loglevel", "error", "-f", "rawvideo", "-pix_fmt", "rgb24", "-s", "#{width}x#{height}",
    "-r", fps.to_s, "-i", "-", "-filter_complex", filter, path], "wb") do |ffmpeg|
    frames.each { ffmpeg.write(_1) }
  end
end

if ARGV.include?("--gif")
  routes.each_with_index do |(map, starts, route), i|
    animate(map, starts, route, "10-#{i + 1}.gif")
  end
end
