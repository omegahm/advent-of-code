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


result = @input.split("\n\n").map do |region|
  graph = {}
  dist = Hash.new(Float::INFINITY)
  starts = []
  stops = Set.new
  queue = Heap.new { |a, b| a[0] < b[0] }

  to_stop = Hash.new(Float::INFINITY)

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
      break
    end

    [[-1, 0], [1, 0], [0, -1], [0, 1]].each do |dx, dy|
      neighbors = node.map { |x, y| graph.key?([x + dx, y + dy]) ? [x + dx, y + dy] : [x, y] }.sort
      alt = cost + 1

      if alt < dist[neighbors]
        dist[neighbors] = alt
        queue << [alt + h.(neighbors), alt, *neighbors]
      end
    end
  end

  steps
end.reduce(:*)

print_part2 result
