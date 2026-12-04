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

print_part1 @input.split("\n").sum { |line| shortest_prefix(line).size }
print_part2 shortest_prefix(@input.split("\n").join).size
