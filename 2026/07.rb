require_relative "../advent_of_code"

input = <<~INPUT.strip
A is at 10606,13707
B is +17,-161 from A
C is -91,+60 from D
E is at 10379,13888
G is +0,-0 from H
SHOVEL is between F and C
F is at 9960,13817
D is between E and B
INPUT

require "z3"
solver = Z3::Solver.new

vars = Hash.new { |h, n| h[n] = [Z3::Real("#{n}_x"), Z3.Real("#{n}_y")] }

@input.split("\n").each do |line|
  case line
  when /(\w+) is at (-?\d+),(-?\d+)/
    solver.assert(vars[$1][0] == $2.to_i)
    solver.assert(vars[$1][1] == $3.to_i)
  when /(\w+) is ([+-]\d+),([+-]\d+) from (\w+)/
    p, q, d = vars[$1], vars[$4], [$2.to_i, $3.to_i]
    solver.assert(p[0] == q[0] + d[0])
    solver.assert(p[1] == q[1] + d[1])
  when /(\w+) is between (\w+) and (\w+)/
    p, a, b = vars[$1], vars[$2], vars[$3]
    solver.assert(2 * p[0] == a[0] + b[0])
    solver.assert(2 * p[1] == a[1] + b[1])
  end
end

fail unless solver.check == :sat

m = solver.model
shovel = vars["SHOVEL"].map { m[_1].to_s }
print_part1 shovel.join(",")

x = vars["X"].map { m[_1].to_s }
print_part2 x.join(",")
