require "dotenv"
require "json"
require "net/http"
require "uri"

Dotenv.load(File.join(__dir__, ".env"))

fail "Place session COOKIE in .env file" if ENV.fetch("COOKIE", "").empty?

# This will get the basename of the current directory for which this file
# is being required.
year = File.basename(Dir.getwd)
day = $0.sub(/\.rb\z/, "")

RED = "\e[31m"
WHITE = "\e[97m"
GREEN = "\e[32m"
GOLD = "\e[33m"
BOLD = "\e[1m"
DIM = "\e[2m"
RESET = "\e[0m"

def display_width(str)
  str.gsub(/\e\[[\d;]*m/, "").each_char.sum { |c| c.match?(/[\u{1F300}-\u{1FAFF}\u{2B50}\u{274C}]/) ? 2 : 1 }
end

def border(str) = "#{GREEN}#{str}#{RESET}"

def snowfall(width)
  Array.new(width) { rand < 0.2 ? %w[* · ˚ +].sample : " " }.join.then { |s| "#{DIM}#{WHITE}#{s}#{RESET}" }
end

def christmas_box(content, title: nil, inner: display_width(content) + 2)
  pad = inner - 2 - display_width(content)
  label = title ? " #{GOLD}#{BOLD}#{title}#{RESET} " : ""
  rest = inner - display_width(label) - (title ? 1 : 0)
  puts border(title ? "╭─" : "╭") + label + border("#{"─" * rest}╮")
  puts "#{border("│")} #{content}#{" " * pad} #{border("│")}"
  puts border("╰#{"─" * inner}╯")
end

puts snowfall(39)
christmas_box("🎄 #{GREEN}#{BOLD}Advent of Code #{year}#{RESET} · #{RED}#{BOLD}Day #{day}#{RESET} 🎄", inner: 37)

# Create the input directory if it doesn't exist
input_directory = File.join(Dir.getwd, "input")
Dir.mkdir(input_directory) unless Dir.exist?(input_directory)

# Fetch the input data from the Advent of Code website
unless File.exist?(File.join(input_directory, "#{day}.txt"))
  uri = URI.parse("https://adventofcode.com/#{year}/day/#{day.sub(/^0/, "")}/input")
  request = Net::HTTP::Get.new(uri)
  request["Cookie"] = "session=#{ENV["COOKIE"]}"
  request["Accept"] = "text/plain,text/html"
  request["User-Agent"] = "omegahm's script"
  response = Net::HTTP.start(uri.hostname, uri.port, use_ssl: true) do |http|
    http.request(request)
  end

  fail "Failed to fetch input data: #{response.code} #{response.message}" unless response.code.to_i == 200

  input_file_path = File.join(input_directory, "#{day}.txt")
  File.write(input_file_path, response.body)
end

# Load the input data
@input = File.read(File.join(input_directory, "#{day}.txt"))
@answers_path = File.join(input_directory, "#{day}-answers.json")
@answers = File.exist?(@answers_path) ? JSON.parse(File.read(@answers_path)) : {}
@time = [Time.now]

# Show results
def format_time(seconds)
  if seconds < 0.001
    format("%.1f µs", seconds * 1_000_000)
  elsif seconds < 1
    format("%.1f ms", seconds * 1_000)
  else
    format("%.2f s", seconds)
  end
end

def print_result(part, result)
  @time.unshift Time.now
  took = format_time(@time.first(2).reduce(:-))
  expected = @answers[part.to_s]
  wrong = !expected.nil? && result.to_s != expected

  left = "#{GREEN}#{BOLD}#{result}#{RESET}"
  if wrong
    left += "  #{RED}❌ #{expected}#{RESET}"
  elsif !expected.nil?
    left += " ⭐"
  end
  right = "#{DIM}⏱  #{took}#{RESET}"
  gap = [35 - display_width(left) - display_width(right), 2].max

  christmas_box("#{left}#{" " * gap}#{right}", title: "🎁 Part #{part}")

  if expected.nil? && $stdin.tty?
    print "Save #{result} as correct answer for part #{part}? [y/N] "
    if $stdin.gets.to_s.strip.downcase == "y"
      @answers[part.to_s] = result.to_s
      File.write(@answers_path, "#{JSON.pretty_generate(@answers)}\n")
    end
    @time.unshift Time.now
  end
end

def print_part1(result) = print_result(1, result)
def print_part2(result) = print_result(2, result)
