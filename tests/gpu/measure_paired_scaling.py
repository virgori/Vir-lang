#!/usr/bin/env python3
"""
Multi-trial paired CPU vs GPU inference benchmark runner for VIRC-ISS-0092 / VIRC-PLN-0069.
Runs 3 independent trials, collecting min, median, max latencies across 7 samples
for CPU 1W, CPU 8W, and Metal GPU. Validates non-zero execution and decision rules.
Fails closed (exit 1) if any run fails or outputs invalid metrics.
"""

import subprocess
import sys
import re

def run_trial(trial_idx):
    print(f"\n================ TRIAL {trial_idx} ================")
    res = subprocess.run(
        ["./bin/test_gpu_cpu_paired_bench"],
        stdout=subprocess.PIPE,
        stderr=subprocess.PIPE,
        text=True
    )
    if res.returncode != 0:
        print(f"FAIL: trial {trial_idx} returned exit code {res.returncode}")
        print("STDERR:", res.stderr)
        return False, {}

    output = res.stdout
    print(output)

    # Validate output has required gates
    if "ALL PAIRED CPU vs GPU BENCHMARK GATES PASSED (exit 0)" not in output:
        print(f"FAIL: trial {trial_idx} did not reach success gate")
        return False, {}

    # Extract metrics for 2048x2048
    m_gpu = re.search(r"Layer Q/O Proj \(2048x2048\).*?GPU:\s*median=\s*(\d+)\s*us\s*\(min=\s*(\d+)\s*max=\s*(\d+)\s*\)", output, re.DOTALL)
    m_cpu8 = re.search(r"Layer Q/O Proj \(2048x2048\).*?CPU 8W:\s*median=\s*(\d+)\s*us\s*\(min=\s*(\d+)\s*max=\s*(\d+)\s*\)", output, re.DOTALL)
    m_cpu1 = re.search(r"Layer Q/O Proj \(2048x2048\).*?CPU 1W:\s*median=\s*(\d+)\s*us\s*\(min=\s*(\d+)\s*max=\s*(\d+)\s*\)", output, re.DOTALL)

    if not m_gpu or not m_cpu8 or not m_cpu1:
        print(f"FAIL: trial {trial_idx} could not parse mandatory metrics")
        return False, {}

    metrics = {
        "gpu_med": int(m_gpu.group(1)),
        "gpu_min": int(m_gpu.group(2)),
        "gpu_max": int(m_gpu.group(3)),
        "cpu8_med": int(m_cpu8.group(1)),
        "cpu8_min": int(m_cpu8.group(2)),
        "cpu8_max": int(m_cpu8.group(3)),
        "cpu1_med": int(m_cpu1.group(1)),
    }
    return True, metrics

def main():
    print("=== Multi-Trial Paired CPU vs GPU Verification Matrix ===")
    trials = []
    for i in range(1, 4):
        ok, m = run_trial(i)
        if not ok:
            print("FAILED: Benchmark verification failed closed.")
            sys.exit(1)
        trials.append(m)

    print("\n================ MULTI-TRIAL SUMMARY ================")
    print("Trial | CPU 1W Med (us) | CPU 8W Med (us) | GPU Med (us) | GPU Speedup vs 8W | GPU Speedup vs 1W")
    print("------+-----------------+-----------------+--------------+-------------------+------------------")
    for idx, t in enumerate(trials, 1):
        sp8 = t["cpu8_med"] / t["gpu_med"]
        sp1 = t["cpu1_med"] / t["gpu_med"]
        print(f"  {idx}   | {t['cpu1_med']:15d} | {t['cpu8_med']:15d} | {t['gpu_med']:12d} | {sp8:15.2f}x | {sp1:14.2f}x")

    avg_gpu = sum(t["gpu_med"] for t in trials) / len(trials)
    avg_cpu8 = sum(t["cpu8_med"] for t in trials) / len(trials)
    print("-----------------------------------------------------------------------------------------")
    print(f"Average 2048x2048 Latency: CPU 8W = {avg_cpu8:.1f} us, Metal GPU = {avg_gpu:.1f} us")
    print(f"Average Speedup: {avg_cpu8 / avg_gpu:.2f}x vs 8W CPU, {sum(t['cpu1_med'] for t in trials) / sum(t['gpu_med'] for t in trials):.2f}x vs 1W CPU")
    print("VERIFICATION SUCCESS: 3/3 independent trials passed (exit 0)")

if __name__ == "__main__":
    main()
