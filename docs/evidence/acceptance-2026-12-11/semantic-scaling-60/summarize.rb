work, evidence = ARGV
def fmt(value)
  format('%.3f', value)
end
def tsv(path, header, rows)
  File.write(path, ([header.split] + rows).map { |row| row.join("\t") }.join("\n") + "\n")
end
metrics = %w[pass_1 pass_2 pass_3 pass_4 pass_5 pass_6 pass_7 pass_8 pass_9 semantic_observed frontend_reported lower_reported wall cpu peak_rss_mib]
stats = %w[ast_nodes nll_nodes hash_bytes map_probes rehash_nodes overlap_checks release_steps loop_rounds loop_state_ops]
phases = []
medians = []
borrow = []
%w[groups control-flat control-scoped control-reused].each do |mode|
  [600, 1200, 2400].each do |size|
    group = (1..3).map do |i|
      file = "#{work}/#{mode}-#{size}-#{i}"
      log = File.read("#{file}.log")
      m = log.match(/^Phase timings \(ms\): (.*)$/) or raise "missing phase timing: #{file}"
      times = m[1].scan(/(\w+)=(\d+)/).to_h.transform_values(&:to_f)
      measure = File.read("#{file}.measure")
      proc = measure.scan(/(\w+)=([\d.]+)/).to_h.transform_values(&:to_f)
      raise "nonzero exit: #{file}" unless proc.fetch('exit').zero?
      timestamps = File.readlines("#{file}.stamps.tsv").map { |line| line.split.last.to_i }
      raise "missing marker: #{file}" unless timestamps.size == 11 && timestamps.sort == timestamps
      intervals = timestamps.drop(1).each_cons(2).map { |a, b| (b - a) / 1e6 }
      compare = (timestamps.last - timestamps.first) / 1e6
      raise "driver vs pipe greater than 4 ms: #{file}" if (compare - times.fetch('semantic')).abs > 4
      values = intervals + [compare, times.fetch('semantic'), times.fetch('lower'), proc.fetch('wall_s') * 1e3,
        (proc.fetch('user_s') + proc.fetch('sys_s')) * 1e3, proc.fetch('peak_rss_bytes') / 1048576]
      phases << [mode, size, i] + values.map { |d| fmt(d) }
      if mode != 'groups'
        stats_line = measure.lines.find { |line| line.start_with?('VIRC_PASS8_STATS ') } or raise 'no borrow stats'
        counts = stats_line.scan(/(\w+)=(\d+)/).to_h
        borrow << [mode, size, i] + stats.map { |key| counts.fetch(key) }
      end
      values
    end
    medians << [mode, size] + group.transpose.map { |set| fmt(set.sort[1]) }
  end
end
tsv("#{evidence}/phase-samples.tsv", 'mode size sample ' + metrics.join(' '), phases)
tsv("#{evidence}/phase-medians.tsv", 'mode size ' + metrics.join(' '), medians)
tsv("#{evidence}/borrow-stats.tsv", 'mode size sample ' + stats.join(' '), borrow)
counts = [600, 1200, 2400].map do |n|
  flat_success = n * (n + 1) / 2
  scoped_success = (0...n).sum { |i| (i % 32) + 1 }
  unique_cfa = n * (n - 1) / 2
  reused_cfa = (0...n).sum { |i| i < 32 ? i : (i % 32) + 1 }
  [n, flat_success, scoped_success, unique_cfa, reused_cfa]
end
tsv("#{evidence}/modeled-name-checks.tsv", 'size flat_temp_use_candidates scoped_temp_use_candidates distinct_cfa_temp_candidates reused_cfa_temp_candidates', counts)
