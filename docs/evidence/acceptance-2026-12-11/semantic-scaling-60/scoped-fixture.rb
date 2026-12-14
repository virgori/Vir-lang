# Split the independent let/use pairs into bounded scopes, preserving work.
source, width, variant = ARGV
width = Integer(width)
abort 'variant must be scoped or reused' unless %w[scoped reused].include?(variant)
number = 0
inside = false
File.foreach(source) do |line|
  if (match = line.match(/^    let t(\d+) = /))
    abort 'unexpected sequence' unless match[1].to_i == number
    if number % width == 0
      puts '    end' if number > 0
      puts '    if true do'
    end
    number += 1
    inside = true
  end
  if inside && line.match?(/^    let total = /)
    puts '    end'
    inside = false
  end
  if inside
    if variant == 'reused'
      line = line.gsub(/\bt(\d+)\b/) do
        binding = Regexp.last_match(1).to_i
        abort "out-of-scope reference t#{binding}" unless binding == number - 1
        "t#{binding % width}"
      end
    end
    print "    #{line}"
  else
    print line
  end
end
abort 'unterminated or empty matrix' if inside || number == 0
