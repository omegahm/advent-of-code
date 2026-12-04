require_relative "../advent_of_code"

input = <<~INPUT.strip
rgbrgbrgbr
?rv
o??v???y
??bg?v??
??b?????
???
INPUT

def shortest_prefix(str)
  (1..str.size).each do |prefix_size|
    prefix = [nil] * prefix_size

    all_matched = str.each_char.with_index.all? do |char, idx|
      next true if char == "?"

      prefix[idx % prefix_size] ||= char
      prefix[idx % prefix_size] == char
    end

    return prefix.map { _1 || "r" }.join if all_matched
  end
end

COLORS = { "r" => 196, "o" => 208, "y" => 226, "g" => 46, "b" => 33, "v" => 129 }.freeze

def dot(char, known: true)
  "\e[38;5;#{COLORS.fetch(char)}m#{known ? "●" : "#{DIM}○"}#{RESET}"
end

def visualise(line, prefix)
  filled = line.each_char.with_index.map { |c, i| c == "?" ? dot(prefix[i % prefix.size], known: false) : dot(c) }
  puts "  #{line.ljust(8)}  #{filled.join(" ").then { _1 + "  " * (8 - line.size) }}  #{DIM}→#{RESET} #{prefix.each_char.map { dot(_1) }.join(" ")}"
end

def christmas_tree(pattern)
  star, *rest = pattern.chars
  rows = []
  rows << rest.shift(2 * rows.size + 1) until rest.empty?
  height = rows.size
  puts "  #{" " * (height - 1)}\e[38;5;#{COLORS.fetch(star)}m#{BOLD}★#{RESET}"
  rows.each_with_index do |row, i|
    puts "  #{" " * (height - i - 1)}#{row.map { dot(_1) }.join}"
  end
  2.times { puts "  #{" " * (height - 2)}\e[38;5;94m███#{RESET}" }
end

if ARGV.include?("--vis")
  @input.split("\n").first(15).each { |line| visualise(line, shortest_prefix(line)) }
  puts
  christmas_tree(shortest_prefix(@input.split("\n").join))
  puts

  @time = [Time.now] # reset timer for print_part1 output
end

print_part1 @input.split("\n").sum { |line| shortest_prefix(line).size }
print_part2 shortest_prefix(@input.split("\n").join).size
