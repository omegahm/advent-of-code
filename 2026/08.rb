require_relative "../advent_of_code"

input = <<~INPUT.strip
Seed: abcde
Password start: 60
Password length: 8
INPUT

seed, start, length = @input.split("\n").map { _1.split(": ").last }
start = start.to_i
length = length.to_i

password = seed.dup
n = 1

until password.size >= start + length
  password += password[n - 1, n].reverse
  n += 1
end

print_part1 password[start - 1, length]

start += 100_000_000_000_000
n = 1

starts = [0]
sizes = [seed.size]
total = seed.size

until total >= start + length
  starts << total
  sizes << n
  total += n
  n += 1
end

def find_char(i, seed, starts, sizes)
  while i >= seed.size
    n = (starts.bsearch_index { _1 > i } || starts.size) - 1
    i = (n - 1) + (sizes[n] - 1) - (i - starts[n])
  end

  seed[i]
end

password = length.times.map { find_char(start - 1 + _1, seed, starts, sizes) }.join
print_part2 password
