# Tap virc's unbuffered stdout and timestamp the existing semantic markers.
require 'open3'

out, timing, events, *command = ARGV
stamps = {}
Open3.popen3(*command) do |stdin, stdout, stderr, child|
  stdin.close
  File.open(out, 'w') do |log|
    stdout.each_line do |line|
      now = Process.clock_gettime(Process::CLOCK_MONOTONIC, :nanosecond)
      name = case line
             when /^virc: running semantic analysis/ then 'semantic_start'
             when /^virc: semantic pass (\d+)/ then "pass_#{Regexp.last_match(1)}"
             when /^virc: semantic analysis 100% complete/ then 'semantic_end'
             end
      if name
        abort "duplicate phase marker #{name}" if stamps.key?(name)
        stamps[name] = now
      end
      log.write(line)
    end
  end
  File.write(timing, stderr.read)
  status = child.value
  abort "compiler exit: #{status}" unless status.success?
end
expected = ['semantic_start'] + (1..9).map { |i| "pass_#{i}" } + ['semantic_end']
abort "missing or disordered phase markers: #{stamps.keys}" unless stamps.keys == expected
File.write(events, stamps.map { |name, ns| "#{name}\t#{ns - stamps.fetch('semantic_start')}\n" }.join)
