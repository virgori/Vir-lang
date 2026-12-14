out, *command = ARGV
markers = {
  ast: 'virc: pipeline — canonical lowering AST -> Typed HIR -> MIR',
  ssa: 'virc: pipeline — SSA + MIR opts',
  lir: 'virc: pipeline — fused MIR->LIR + regalloc',
  dump: '=== LIR DUMP ==='
}
stamps = {}
in_fixture = false
blocks = 0
ops = 0
IO.popen(command, err: "#{out}.err") do |lines|
  lines.each_line do |line|
    now = Process.clock_gettime(Process::CLOCK_MONOTONIC, :nanosecond)
    markers.each do |name, prefix|
      stamps[name] = now if line.start_with?(prefix)
    end
    next unless stamps.key?(:dump)
    in_fixture = line.include?('stress_large_o0') if line.start_with?('func ')
    next unless in_fixture
    blocks += 1 if line.start_with?('  block ')
    ops += 1 if line.start_with?('    ')
  end
end
abort 'staged compiler failed' unless $?.success?
abort "missing phase marker or fixture: #{stamps}, blocks=#{blocks}" unless stamps.keys == markers.keys && blocks.positive? && ops.positive?
times = stamps.values.each_cons(2).map { |start, finish| (finish - start) / 1e6 }
File.write(out, (times.map { |ms| format('%.3f', ms) } + [blocks, ops]).join("\t") + "\n")
