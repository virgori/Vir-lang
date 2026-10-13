#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")"

printf 'target\topt\tasm_lines\tbin_bytes\tbin_vector_ops\tasm_vector_ops\trun_output_lines\n' > summary.tsv

for opt in 0 1 2 3; do
    asm="q80_macos_arm64_o$opt.s"
    bin="q80_macos_arm64_o$opt.bin"
    dis="q80_macos_arm64_o$opt.dis"
    
    asm_lines=$(wc -l < "$asm" | tr -d ' ')
    bin_bytes=$(wc -c < "$bin" | tr -d ' ')
    bin_vec=$( (grep -E 'fmul\.2d|fadd\.2d|fmla\.2d' "$dis" || true) | wc -l | tr -d ' ')
    asm_vec=$( (grep -E 'fmul\.2d|fadd\.2d|fmla\.2d' "$asm" || true) | wc -l | tr -d ' ')
    run_lines=$( ("./$bin" || true) | wc -l | tr -d ' ')
    
    printf '%s\tO%s\t%s\t%s\t%s\t%s\t%s\n' "macos-arm64" "$opt" "$asm_lines" "$bin_bytes" "$bin_vec" "$asm_vec" "$run_lines" >> summary.tsv
done

for opt in 0 1 2 3; do
    asm="q80_linux_x86_64_o$opt.s"
    asm_lines=$(wc -l < "$asm" | tr -d ' ')
    printf '%s\tO%s\t%s\t-\t-\t-\t-\n' "linux-x86_64" "$opt" "$asm_lines" >> summary.tsv
done

for opt in 0 1 2 3; do
    asm="q80_linux_riscv64_o$opt.s"
    asm_lines=$(wc -l < "$asm" | tr -d ' ')
    printf '%s\tO%s\t%s\t-\t-\t-\t-\n' "linux-riscv64" "$opt" "$asm_lines" >> summary.tsv
done

shasum -a 256 *.s *.bin *.dis > checksums.sha256
echo "Summary and checksums generated."
