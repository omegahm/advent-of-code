require_relative "../advent_of_code"

input = <<~INPUT.strip
roygbv
INPUT

WAYPOINTS = "roygbv".chars
idx = 0

@input.strip.chars.each do |c|
  idx += 1
  idx += 1 until WAYPOINTS[idx % WAYPOINTS.size] == c
end

print_part1 idx

furthest_waypoints = WAYPOINTS.each_with_object({}) do |c, hash|
  hash[c] = WAYPOINTS.rotate(-WAYPOINTS.index(c))
end

idx = 0
instr = @input.strip.chars.tally

until instr.values.all?(&:zero?)
  c = WAYPOINTS[idx % WAYPOINTS.size]
  f = furthest_waypoints[c].find { instr.fetch(_1, 0) > 0 }

  instr[f] -= 1
  idx += 6 - furthest_waypoints[c].index(f)
end

print_part2 idx
