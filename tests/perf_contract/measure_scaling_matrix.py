#!/usr/bin/env python3
"""
Measurement harness for VIRC-ISS-0097 and VIRC-PLN-0081.
Runs 3 independent trials on the compiled benchmark binary,
recording system specs, background load, per-worker (1W, 2W, 4W, 8W)
latency (min, median, max), CPU time, CPU utilization %, isolated peak RSS, and bitwise parity.
Each configuration is executed in an isolated process to guarantee unpolluted ru_maxrss.
Fails closed (exit code 1) if any required metric is missing or gate fails.
"""

import subprocess
import os
import sys
import re

def run_cmd(cmd):
    res = subprocess.run(cmd, shell=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    return res.stdout.strip(), res.stderr.strip(), res.returncode

def parse_config(prefix, output):
    # Mandatory metrics: median_ns, min_ns, max_ns, user_us, sys_us, wall_us, cpu_util_pct, rss_bytes, checksum
    pat = (
        rf"{re.escape(prefix)}:\s*median_ns=\s*(\d+)\s+min_ns=\s*(\d+)\s+max_ns=\s*(\d+)"
        r"\s+user_us=\s*(\d+)\s+sys_us=\s*(\d+)\s+wall_us=\s*(\d+)\s+cpu_util_pct=\s*(\d+)"
        r"\s+rss_bytes=\s*(\d+)\s+checksum=\s*(\d+)"
    )
    m = re.search(pat, output)
    if not m:
        return None
    
    median_ns = int(m.group(1))
    min_ns = int(m.group(2))
    max_ns = int(m.group(3))
    user_us = int(m.group(4))
    sys_us = int(m.group(5))
    wall_us = int(m.group(6))
    cpu_util = int(m.group(7))
    rss_bytes = int(m.group(8))
    checksum = int(m.group(9))

    # Strict semantic validation: all timings, wall time, utilization, RSS, and checksum must be positive/valid
    if (
        median_ns <= 0 or
        min_ns <= 0 or
        max_ns < min_ns or
        wall_us <= 0 or
        cpu_util <= 0 or
        rss_bytes <= 0 or
        checksum == 0
    ):
        return None

    return {
        "median_ms": median_ns / 1e6,
        "min_ms": min_ns / 1e6,
        "max_ms": max_ns / 1e6,
        "user_sec": user_us / 1e6,
        "sys_sec": sys_us / 1e6,
        "wall_sec": wall_us / 1e6,
        "cpu_util_pct": cpu_util,
        "rss_mb": rss_bytes / (1024 * 1024),
        "checksum": checksum
    }

def main():
    print("=== Multi-threaded GEMV Scaling Profiling Harness (VIRC-ISS-0097) ===")
    
    # 1. System Host Specs
    cpu_brand, _, _ = run_cmd("sysctl -n machdep.cpu.brand_string")
    ncpu, _, _ = run_cmd("sysctl -n hw.ncpu")
    mem_bytes, _, _ = run_cmd("sysctl -n hw.memsize")
    mem_gb = float(mem_bytes) / (1024**3) if mem_bytes.isdigit() else 0.0
    os_ver, _, _ = run_cmd("sw_vers -productVersion")
    
    print(f"Host CPU: {cpu_brand} ({ncpu} logical/physical cores)")
    print(f"Host Memory: {mem_gb:.1f} GB")
    print(f"macOS Version: {os_ver}")
    print("-" * 75)

    binary = "bin/bench_q8"
    if not os.path.exists(binary):
        print(f"Error: binary {binary} not found. Please compile it first.")
        sys.exit(1)

    trials = 3
    results = []
    has_failure = False

    for t in range(1, trials + 1):
        print(f"\n--- TRIAL {t} / {trials} ---")
        uptime, _, _ = run_cmd("uptime")
        top_cpu, _, _ = run_cmd("top -l 1 -n 0 | grep -E 'CPU usage|PhysMem'")
        print(f"Background load: {uptime}")
        print(f"System memory & CPU: {top_cpu}")
        
        # Execute each configuration in a dedicated isolated process to separate ru_maxrss
        out1, err1, rc1 = run_cmd(f"./{binary} 1")
        out2, err2, rc2 = run_cmd(f"./{binary} 2")
        out4, err4, rc4 = run_cmd(f"./{binary} 4")
        out8, err8, rc8 = run_cmd(f"./{binary} 8")
        outs, errs, rcs = run_cmd(f"./{binary} s")
        
        # Parse per-configuration metrics
        c1 = parse_config("Baseline (1 worker SIMD)", out1)
        c2 = parse_config("Parallel (2 workers)", out2)
        c4 = parse_config("Parallel (4 workers)", out4)
        c8 = parse_config("Parallel (8 workers)", out8)
        
        p2_parity = "PASS" if "PASS: 2-worker bitwise parity verified!" in out2 else "FAIL"
        p4_parity = "PASS" if "PASS: 4-worker bitwise parity verified!" in out4 else "FAIL"
        p8_parity = "PASS" if "PASS: 8-worker bitwise parity verified!" in out8 else "FAIL"
        small_parity = "PASS" if "PASS: Small shape fast-path parity verified!" in outs else "FAIL"

        missing_metrics = []
        if not c1: missing_metrics.append("1W")
        if not c2: missing_metrics.append("2W")
        if not c4: missing_metrics.append("4W")
        if not c8: missing_metrics.append("8W")

        b1_med = c1["median_ms"] if c1 else None
        p2_med = c2["median_ms"] if c2 else None
        p4_med = c4["median_ms"] if c4 else None
        p8_med = c8["median_ms"] if c8 else None

        red2 = ((b1_med - p2_med) / b1_med) * 100 if (b1_med and p2_med) else None
        red4 = ((b1_med - p4_med) / b1_med) * 100 if (b1_med and p4_med) else None
        red8 = ((b1_med - p8_med) / b1_med) * 100 if (b1_med and p8_med) else None

        latency_gate = "PASS" if (
            (red2 is not None and red2 >= 25.0) or
            (red4 is not None and red4 >= 25.0) or
            (red8 is not None and red8 >= 25.0)
        ) else "FAIL"

        all_rc_ok = (rc1 == 0 and rc2 == 0 and rc4 == 0 and rc8 == 0 and rcs == 0)

        trial_ok = (
            all_rc_ok and
            len(missing_metrics) == 0 and
            p2_parity == "PASS" and
            p4_parity == "PASS" and
            p8_parity == "PASS" and
            small_parity == "PASS" and
            latency_gate == "PASS"
        )
        if not trial_ok:
            has_failure = True

        if missing_metrics:
            print(f"ERROR: Missing or invalid mandatory metrics for configurations: {', '.join(missing_metrics)}")

        trial_data = {
            "trial": t,
            "c1": c1,
            "c2": c2,
            "c4": c4,
            "c8": c8,
            "red2_pct": red2,
            "red4_pct": red4,
            "red8_pct": red8,
            "p2_parity": p2_parity,
            "p4_parity": p4_parity,
            "p8_parity": p8_parity,
            "small_parity": small_parity,
            "latency_gate": latency_gate,
            "all_rc_ok": all_rc_ok,
            "trial_ok": trial_ok
        }
        results.append(trial_data)
        
        def fmt_lat(cfg, red):
            if not cfg: return "N/A"
            r_str = f" [{red:+5.1f}%]" if red is not None else ""
            return f"{cfg['median_ms']:.2f}ms (min {cfg['min_ms']:.2f}, max {cfg['max_ms']:.2f}){r_str}"

        print(f"1W (SIMD): {fmt_lat(c1, None)} | CPU={c1['user_sec']:.2f}s user, {c1['sys_sec']:.2f}s sys ({c1['cpu_util_pct']}%) | RSS={c1['rss_mb']:.1f}MB" if c1 else "1W: N/A")
        print(f"2W:        {fmt_lat(c2, red2)} | CPU={c2['user_sec']:.2f}s user, {c2['sys_sec']:.2f}s sys ({c2['cpu_util_pct']}%) | RSS={c2['rss_mb']:.1f}MB" if c2 else "2W: N/A")
        print(f"4W:        {fmt_lat(c4, red4)} | CPU={c4['user_sec']:.2f}s user, {c4['sys_sec']:.2f}s sys ({c4['cpu_util_pct']}%) | RSS={c4['rss_mb']:.1f}MB" if c4 else "4W: N/A")
        print(f"8W:        {fmt_lat(c8, red8)} | CPU={c8['user_sec']:.2f}s user, {c8['sys_sec']:.2f}s sys ({c8['cpu_util_pct']}%) | RSS={c8['rss_mb']:.1f}MB" if c8 else "8W: N/A")
        print(f"Parity: 2W={p2_parity}, 4W={p4_parity}, 8W={p8_parity}, Small={small_parity}")
        print(f"Gates: LatencyGate(>=25%)={latency_gate}, SubprocessRCs={'ALL_OK' if all_rc_ok else 'FAILED'} -> TrialStatus={'PASS' if trial_ok else 'FAIL'}")

    print("\n" + "="*125)
    print("DETAILED SCALING MATRIX (3 Independent Trials, Isolated Processes per Config)")
    print("="*125)
    print("Trial | 1W (min/med/max ms)    | 2W (med ms) [Red%]  | 4W (med ms) [Red%]  | 8W (med ms) [Red%]  | Parity (2/4/8) | LatGate | Isolated RSS (1/2/4/8 MB)")
    print("-" * 125)
    for r in results:
        c1, c2, c4, c8 = r["c1"], r["c2"], r["c4"], r["c8"]
        w1_str = f"{c1['min_ms']:4.1f}/{c1['median_ms']:4.1f}/{c1['max_ms']:4.1f}" if c1 else "      N/A      "
        w2_str = f"{c2['median_ms']:5.2f} [{r['red2_pct']:+5.1f}%]" if (c2 and r['red2_pct'] is not None) else "    N/A     "
        w4_str = f"{c4['median_ms']:5.2f} [{r['red4_pct']:+5.1f}%]" if (c4 and r['red4_pct'] is not None) else "    N/A     "
        w8_str = f"{c8['median_ms']:5.2f} [{r['red8_pct']:+5.1f}%]" if (c8 and r['red8_pct'] is not None) else "    N/A     "
        p_str = f"{r['p2_parity']}/{r['p4_parity']}/{r['p8_parity']}"
        rss_str = f"{c1['rss_mb']:.0f}/{c2['rss_mb']:.0f}/{c4['rss_mb']:.0f}/{c8['rss_mb']:.0f} MB" if (c1 and c2 and c4 and c8) else " N/A "
        print(f"  {r['trial']}   | {w1_str:22} | {w2_str:19} | {w4_str:19} | {w8_str:19} |    {p_str}     |  {r['latency_gate']:4}   | {rss_str}")
    print("-" * 125)

    if has_failure:
        print("\n[VERIFICATION FAILED]: One or more trials failed parity, latency gate, or lacked required metrics.")
        sys.exit(1)
    else:
        print("\n[VERIFICATION SUCCESS]: All 3 trials passed 100% bitwise parity, latency gate, and captured isolated per-worker metrics.")
        sys.exit(0)

if __name__ == "__main__":
    main()
