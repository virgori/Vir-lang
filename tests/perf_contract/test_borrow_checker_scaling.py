#!/usr/bin/env python3
"""
tests/perf_contract/test_borrow_checker_scaling.py
==================================================
Pass 8 Borrow Checker Scalability Performance Contract (Phase 2).
VIRC-ISS-0028 / VIRC-PLN-0083.

Verifies that Semantic Pass 8 borrow analysis scales within O(N) / O(N log N)
for:
  1. Independent named borrows (VIRC-ISS-0026 / VIRC-RPT-0029 baseline).
  2. Projection-heavy borrows (root-owner partitioned lookups, VIRC-ISS-0028).
  3. Loop fixed-point lattice iteration with deterministic round and state counters.
"""

import argparse
import os
import re
import statistics
import subprocess
import sys
import tempfile
import time


def generate_independent_borrow_fixture(n: int) -> str:
    """Generate function with N independent owners, N named borrows, and N uses."""
    lines = [
        "entity Box:",
        "    val: int",
        "end.",
        "",
        "func inspect(b: &Box):",
        "    print(b.val)",
        "end.",
        "",
        "func main:",
    ]
    for i in range(n):
        lines.append(f"    var x{i} = Box(val: {i})")
    for i in range(n):
        lines.append(f"    let b{i} = &x{i}")
    for i in range(n):
        lines.append(f"    inspect(b{i})")
    lines.append("end.")
    lines.append("")
    return "\n".join(lines)


def generate_independent_control_fixture(n: int) -> str:
    """Matched control with N owners, N non-borrow declarations, and N temporary calls."""
    lines = [
        "entity Box:",
        "    val: int",
        "end.",
        "",
        "func inspect(b: &Box):",
        "    print(b.val)",
        "end.",
        "",
        "func main:",
    ]
    for i in range(n):
        lines.append(f"    var x{i} = Box(val: {i})")
    for i in range(n):
        lines.append(f"    let pad{i} = {i}")
    for i in range(n):
        lines.append(f"    inspect(&x{i})")
    lines.append("end.")
    lines.append("")
    return "\n".join(lines)


def generate_projection_borrow_fixture(n: int) -> str:
    """Generate function with N multi-field owners and projection loans on distinct fields."""
    lines = [
        "entity Point:",
        "    x",
        "    y",
        "end.",
        "",
        "func main:",
    ]
    for i in range(n):
        lines.append(f"    var p{i} = Point(x: {i}, y: {i + 1})")
        lines.append(f"    let rx{i} = &p{i}.x")
        lines.append(f"    let ry{i} = &mut p{i}.y")
        lines.append(f"    print p{i}.x")
        lines.append(f"    print p{i}.y")
    lines.append("end.")
    lines.append("")
    return "\n".join(lines)


def generate_projection_control_fixture(n: int) -> str:
    """Matched control for projection workload with temporary borrows."""
    lines = [
        "entity Point:",
        "    x",
        "    y",
        "end.",
        "",
        "func main:",
    ]
    for i in range(n):
        lines.append(f"    var p{i} = Point(x: {i}, y: {i + 1})")
        lines.append(f"    let pad1_{i} = {i}")
        lines.append(f"    let pad2_{i} = {i + 1}")
        lines.append(f"    print p{i}.x")
        lines.append(f"    print p{i}.y")
    lines.append("end.")
    lines.append("")
    return "\n".join(lines)


def generate_loop_chain_fixture(n: int) -> str:
    """Generate a loop with N variable ownership transfer dependency chains testing fixed-point convergence."""
    lines = [
        "entity Cell:",
        "    v: int",
        "end.",
        "",
        "func read_cell(c: &Cell) -> int:",
        "    out c.v",
        "end.",
        "",
        "func main:",
    ]
    for i in range(n):
        lines.append(f"    var c{i} = Cell(v: {i})")
    for i in range(n):
        lines.append(f"    var b{i} = &c{i}")
    lines.append("    var run_flag = 1")
    lines.append("    when run_flag > 0 loop")
    for i in range(n):
        lines.append(f"        let x{i} = read_cell(b{i})")
    for i in range(n - 1):
        lines.append(f"        b{i} = b{i+1}")
    lines.append(f"        b{n-1} = &c0")
    lines.append("        run_flag = 0")
    lines.append("    end")
    lines.append("end.")
    lines.append("")
    return "\n".join(lines)


STAT_PATTERN = re.compile(
    r"VIRC_PASS8_STATS "
    r"ast_nodes=(?P<ast_nodes>\d+) "
    r"nll_nodes=(?P<nll_nodes>\d+) "
    r"hash_bytes=(?P<hash_bytes>\d+) "
    r"map_probes=(?P<map_probes>\d+) "
    r"rehash_nodes=(?P<rehash_nodes>\d+) "
    r"overlap_checks=(?P<overlap_checks>\d+) "
    r"release_steps=(?P<release_steps>\d+) "
    r"loop_rounds=(?P<loop_rounds>\d+) "
    r"loop_state_ops=(?P<loop_state_ops>\d+)"
)


def parse_pass8_stats(output: str) -> dict[str, int]:
    """Parse the deterministic Pass 8 operation counters."""
    match = STAT_PATTERN.search(output)
    if match is None:
        raise RuntimeError(f"Compiler did not emit VIRC_PASS8_STATS counters. Output was:\n{output}")
    return {name: int(value) for name, value in match.groupdict().items()}


def measure_compile(virc: str, source_path: str, repeats: int = 3) -> tuple[float, dict[str, int]]:
    """Return median wall time in ms and deterministic Pass 8 operation counters."""
    cmd = [virc, source_path, "--check", "--color=never", "--borrow-stats"]
    warm = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
    if warm.returncode != 0:
        raise RuntimeError(f"Compiler failed ({warm.returncode}): {warm.stderr}\n{warm.stdout}")
    combined_out = warm.stdout + "\n" + warm.stderr
    expected_stats = parse_pass8_stats(combined_out)

    times = []
    for _ in range(repeats):
        t0 = time.perf_counter()
        res = subprocess.run(cmd, stdout=subprocess.PIPE, stderr=subprocess.PIPE, text=True)
        t1 = time.perf_counter()
        if res.returncode != 0:
            raise RuntimeError(f"Compiler failed: {res.stderr}")
        observed_stats = parse_pass8_stats(res.stdout + "\n" + res.stderr)
        if observed_stats != expected_stats:
            raise RuntimeError(
                f"Pass 8 counters were non-deterministic: {expected_stats} != {observed_stats}"
            )
        times.append((t1 - t0) * 1000.0)
    return statistics.median(times), expected_stats


def run_scaling_suite(virc: str, corpus_name: str, sizes: list[int], repeats: int,
                      gen_test_fn, gen_ctrl_fn, max_ratio: float, max_op_ratio: float,
                      assert_scaling: bool) -> bool:
    """Execute scaling suite for a given generator pair."""
    print(f"=== Pass 8 Scalability Contract: {corpus_name} ===")
    print(f"Sizes   : {sizes}")
    print(f"Repeats : {repeats}")
    print()

    results = []
    with tempfile.TemporaryDirectory(prefix=f"vir_perf_{corpus_name}_") as tmpdir:
        for n in sizes:
            test_src = os.path.join(tmpdir, f"test_{n}.vri")
            ctrl_src = os.path.join(tmpdir, f"ctrl_{n}.vri")

            with open(test_src, "w") as f:
                f.write(gen_test_fn(n))
            with open(ctrl_src, "w") as f:
                f.write(gen_ctrl_fn(n))

            test_ms, test_stats = measure_compile(virc, test_src, repeats)
            ctrl_ms, ctrl_stats = measure_compile(virc, ctrl_src, repeats)
            test_ops = sum(test_stats.values())
            ctrl_ops = sum(ctrl_stats.values())

            results.append({
                "n": n,
                "test_ms": test_ms,
                "ctrl_ms": ctrl_ms,
                "test_ops": test_ops,
                "ctrl_ops": ctrl_ops,
                "stats": test_stats,
            })

    header = f"{'N':>6} | {'Test ms':>10} | {'Ctrl ms':>10} | {'Wall x':>7} | {'Test ops':>12} | {'Op x':>7} | {'Overlaps':>9} | {'Probes':>9}"
    print(header)
    print("-" * len(header))

    failed = []
    for i, res in enumerate(results):
        ratio_str = op_ratio_str = "-"
        if i > 0:
            prev = results[i - 1]
            ratio = res["test_ms"] / max(0.001, prev["test_ms"])
            op_ratio = res["test_ops"] / max(1, prev["test_ops"])
            ratio_str = f"{ratio:.2f}x"
            op_ratio_str = f"{op_ratio:.2f}x"

            if assert_scaling:
                if ratio > max_ratio:
                    failed.append(f"{corpus_name} size {prev['n']} -> {res['n']}: wall ratio {ratio:.2f}x > {max_ratio}x")
                if op_ratio > max_op_ratio:
                    failed.append(f"{corpus_name} size {prev['n']} -> {res['n']}: operation ratio {op_ratio:.2f}x > {max_op_ratio}x")

        print(
            f"{res['n']:>6} | {res['test_ms']:>10.2f} | {res['ctrl_ms']:>10.2f} | "
            f"{ratio_str:>7} | {res['test_ops']:>12} | {op_ratio_str:>7} | "
            f"{res['stats']['overlap_checks']:>9} | {res['stats']['map_probes']:>9}"
        )
    print()

    if failed:
        print(f"FAILED SCALING ASSERTIONS ({corpus_name}):")
        for f_msg in failed:
            print(f"  - {f_msg}")
        return False
    else:
        print(f"ALL SCALING GATES PASSED for {corpus_name}.")
        print()
        return True


def run_loop_convergence_suite(virc: str, sizes: list[int], repeats: int) -> bool:
    """Verify loop dataflow fixed-point round bounds and deterministic state operations."""
    print("=== Pass 8 Loop Fixed-Point Dataflow Suite ===")
    print(f"Sizes   : {sizes}")
    print()

    header = f"{'N':>6} | {'Compile ms':>10} | {'Rounds':>8} | {'State Ops':>10} | {'Ops/Chain':>10}"
    print(header)
    print("-" * len(header))

    with tempfile.TemporaryDirectory(prefix="vir_perf_loop_") as tmpdir:
        for n in sizes:
            src = os.path.join(tmpdir, f"loop_{n}.vri")
            with open(src, "w") as f:
                f.write(generate_loop_chain_fixture(n))

            comp_ms, stats = measure_compile(virc, src, repeats)
            rounds = stats["loop_rounds"]
            state_ops = stats["loop_state_ops"]
            ops_per_chain = state_ops / max(1, n)

            # Assertions for fixed point:
            # 1. Rounds must be finite and <= 4 for single-latch monotone loops.
            if rounds > 4:
                print(f"FAIL: Loop size {n} took {rounds} rounds (> 4 expected finite bound)")
                return False
            # 2. State ops must be deterministic and > 0
            if state_ops <= 0:
                print(f"FAIL: Loop size {n} recorded {state_ops} state operations (expected > 0)")
                return False

            print(f"{n:>6} | {comp_ms:>10.2f} | {rounds:>8} | {state_ops:>10} | {ops_per_chain:>10.2f}")

    print()
    print("ALL LOOP FIXED-POINT CONVERGENCE GATES PASSED (rounds <= 4, monotone transfer).")
    print()
    return True


def main():
    parser = argparse.ArgumentParser(description="Pass 8 borrow checker scaling contract runner")
    parser.add_argument("--virc", default="bin/virc", help="Path to compiler binary")
    parser.add_argument("--corpus", default="all", choices=["all", "independent", "projection", "loop"],
                        help="Which performance corpus to execute")
    parser.add_argument("--sizes", default="32,64,128,256,512,1024", help="Workload sizes (consecutive doublings)")
    parser.add_argument("--loop-sizes", default="8,16,32,64,128", help="Loop chain sizes")
    parser.add_argument("--repeats", type=int, default=5, help="Number of repetitions per measurement")
    parser.add_argument("--assert-scaling", action="store_true", help="Assert scaling ratio ceilings")
    parser.add_argument("--max-ratio", type=float, default=2.8, help="Maximum allowed wall time factor per doubling")
    parser.add_argument("--max-op-ratio", type=float, default=2.8, help="Maximum allowed operation growth factor")
    args = parser.parse_args()

    virc = os.path.abspath(args.virc)
    if not os.path.isfile(virc):
        print(f"ERROR: virc binary not found at {virc}", file=sys.stderr)
        sys.exit(1)

    sizes = [int(s.strip()) for s in args.sizes.split(",") if s.strip()]
    loop_sizes = [int(s.strip()) for s in args.loop_sizes.split(",") if s.strip()]

    all_passed = True

    if args.corpus in ("all", "independent"):
        ok = run_scaling_suite(
            virc=virc,
            corpus_name="Independent Named Borrows",
            sizes=sizes,
            repeats=args.repeats,
            gen_test_fn=generate_independent_borrow_fixture,
            gen_ctrl_fn=generate_independent_control_fixture,
            max_ratio=args.max_ratio,
            max_op_ratio=args.max_op_ratio,
            assert_scaling=args.assert_scaling,
        )
        if not ok:
            all_passed = False

    if args.corpus in ("all", "projection"):
        ok = run_scaling_suite(
            virc=virc,
            corpus_name="Projection-Heavy Borrows (Root-Partitioned)",
            sizes=sizes,
            repeats=args.repeats,
            gen_test_fn=generate_projection_borrow_fixture,
            gen_ctrl_fn=generate_projection_control_fixture,
            max_ratio=args.max_ratio,
            max_op_ratio=args.max_op_ratio,
            assert_scaling=args.assert_scaling,
        )
        if not ok:
            all_passed = False

    if args.corpus in ("all", "loop"):
        ok = run_loop_convergence_suite(
            virc=virc,
            sizes=loop_sizes,
            repeats=args.repeats,
        )
        if not ok:
            all_passed = False

    if not all_passed and args.assert_scaling:
        sys.exit(1)


if __name__ == "__main__":
    main()
