#!/usr/bin/env python3
"""Standardized cross-language benchmark runner governed by BCH-SPC-0001 / BCH-SPC-0002."""

from __future__ import annotations

import argparse
import shutil
import datetime as dt
import json
import os
import platform
import re
import statistics
import subprocess
import sys
import time
from pathlib import Path
from typing import Any

REPO_ROOT = Path(__file__).resolve().parents[1]
BENCH_ROOT = REPO_ROOT / "benchmarks"
BUILD_ROOT = REPO_ROOT / ".benchmarks" / "build"
RESULTS_ROOT = REPO_ROOT / ".benchmarks" / "results"

# Reuse deterministic stdlib YAML parser from tools/paper.py
sys.path.insert(0, str(REPO_ROOT / "tools"))
import paper as vps  # noqa: E402


def run_cmd_text(cmd: list[str], cwd: Path | None = None) -> str:
    try:
        res = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True, check=False)
        out = (res.stdout or res.stderr).strip()
        return out
    except FileNotFoundError:
        return "not found"


def collect_environment(virc_path: Path) -> dict[str, Any]:
    cpu = platform.processor() or platform.machine()
    if sys.platform == "darwin":
        brand = run_cmd_text(["sysctl", "-n", "machdep.cpu.brand_string"])
        if brand:
            cpu = brand

    low_power_mode = None
    power_source = "unknown"
    if sys.platform == "darwin":
        pm = run_cmd_text(["pmset", "-g"])
        m = re.search(r"lowpowermode\s+(\d+)", pm)
        if m:
            low_power_mode = int(m.group(1))
        batt = run_cmd_text(["pmset", "-g", "batt"])
        if "AC Power" in batt:
            power_source = "AC Power"
        elif "Battery Power" in batt:
            power_source = "Battery Power"

    virc_ver_raw = run_cmd_text([str(virc_path), "--version"])
    virc_ver = next((ln.strip() for ln in reversed(virc_ver_raw.splitlines()) if ln.strip()), virc_ver_raw)
    clang_ver = run_cmd_text(["clang", "--version"]).splitlines()[0] if run_cmd_text(["clang", "--version"]) else "not found"
    rustc_ver = run_cmd_text(["rustc", "--version"])
    go_ver = run_cmd_text(["go", "version"])
    git_rev = run_cmd_text(["git", "rev-parse", "--short", "HEAD"], cwd=REPO_ROOT)

    return {
        "cpu": cpu,
        "os_arch": f"{platform.system()} {platform.release()} ({platform.machine()})",
        "low_power_mode": low_power_mode,
        "power_source": power_source,
        "degraded_power_mode": low_power_mode == 1,
        "virc_version": virc_ver,
        "clang_version": clang_ver,
        "rustc_version": rustc_ver,
        "go_version": go_ver,
        "git_rev": git_rev,
        "timestamp": dt.datetime.now().isoformat(timespec="seconds"),
    }


def load_registry() -> dict[str, Any]:
    reg_path = BENCH_ROOT / "REGISTRY.yaml"
    data = vps.parse_yaml(reg_path.read_text(encoding="utf-8"), str(reg_path))
    if not isinstance(data, dict) or not isinstance(data.get("benchmarks"), list):
        raise RuntimeError(f"Malformed benchmark registry: {reg_path}")
    return data


def validate_registry(reg: dict[str, Any]) -> list[str]:
    errors: list[str] = []
    seen_codes: set[str] = set()
    seen_slugs: set[str] = set()
    for entry in reg["benchmarks"]:
        code = entry.get("code")
        slug = entry.get("slug")
        if not isinstance(code, str) or not re.fullmatch(r"BCH-[0-9]{3}", code):
            errors.append(f"Invalid benchmark code: {code!r}")
        elif code in seen_codes:
            errors.append(f"Duplicate benchmark code: {code}")
        else:
            seen_codes.add(code)
        if not isinstance(slug, str) or slug in seen_slugs:
            errors.append(f"Invalid or duplicate slug: {slug!r}")
        else:
            seen_slugs.add(slug)
        src_dir = BENCH_ROOT / str(entry.get("source_dir", ""))
        if not src_dir.is_dir():
            errors.append(f"{code} ({slug}): missing source_dir {src_dir}")
            continue
        if not (src_dir / "module.list").is_file():
            errors.append(f"{code} ({slug}): missing module.list in {src_dir}")
        targets = entry.get("targets", [])
        if not isinstance(targets, list) or not targets:
            errors.append(f"{code} ({slug}): no targets declared")
            continue
        for t in targets:
            src_file = src_dir / str(t.get("source", ""))
            if not src_file.is_file():
                errors.append(f"{code} ({slug}): missing target source {src_file}")
    return errors


def resolve_compiler(lang: str) -> str | None:
    if lang == "c":
        return shutil.which("clang") or shutil.which("gcc")
    if lang == "cpp":
        return shutil.which("clang++") or shutil.which("g++")
    if lang == "rust":
        return shutil.which("rustc")
    if lang == "go":
        return shutil.which("go")
    return "vir"


def compile_target(
    virc_path: Path, src_path: Path, out_path: Path, lang: str, extra_flags: list[str]
) -> float:
    out_path.parent.mkdir(parents=True, exist_ok=True)
    if lang == "vir":
        cmd = [str(virc_path), "-O3", "-q", *extra_flags, str(src_path), "-o", str(out_path)]
    elif lang == "c":
        cc = resolve_compiler("c") or "clang"
        cmd = [cc, "-O3", *extra_flags, str(src_path), "-lm", "-o", str(out_path)]
    elif lang == "cpp":
        cxx = resolve_compiler("cpp") or "clang++"
        cmd = [cxx, "-O3", "-std=c++20", "-x", "c++", *extra_flags, str(src_path), "-lm", "-o", str(out_path)]
    elif lang == "rust":
        cmd = ["rustc", "-C", "opt-level=3", *extra_flags, str(src_path), "-o", str(out_path)]
    elif lang == "go":
        cmd = ["go", "build", *extra_flags, "-o", str(out_path), str(src_path)]
    else:
        raise RuntimeError(f"Unsupported language: {lang}")

    t0 = time.perf_counter()
    res = subprocess.run(cmd, cwd=REPO_ROOT, capture_output=True, text=True)
    elapsed_ms = (time.perf_counter() - t0) * 1000.0
    if res.returncode != 0:
        raise RuntimeError(f"Compile failed ({' '.join(cmd)}):\n{res.stdout}\n{res.stderr}")
    return elapsed_ms


def verify_outputs(
    slug: str, outputs: dict[str, str], expected: str | None, tolerance: int, is_smoke: bool
) -> None:
    if not is_smoke and expected is not None:
        exp_lines = expected.strip().splitlines()
        for label, out in outputs.items():
            got_lines = out.strip().splitlines()
            if tolerance == 0:
                if got_lines != exp_lines:
                    raise RuntimeError(
                        f"[{slug}] Oracle mismatch for {label}: got {got_lines!r}, expected {exp_lines!r}"
                    )
            else:
                if len(got_lines) != len(exp_lines):
                    raise RuntimeError(
                        f"[{slug}] Oracle line-count mismatch for {label}: got {got_lines!r}, expected {exp_lines!r}"
                    )
                for g, e in zip(got_lines, exp_lines):
                    if abs(int(g) - int(e)) > tolerance:
                        raise RuntimeError(
                            f"[{slug}] Oracle tolerance exceeded for {label}: got {g}, expected {e} ±{tolerance}"
                        )
    else:
        # Smoke mode: verify all targets agree with each other (within tolerance)
        vals = list(outputs.values())
        ref_lines = vals[0].strip().splitlines()
        for label, out in outputs.items():
            got_lines = out.strip().splitlines()
            if tolerance == 0:
                if got_lines != ref_lines:
                    raise RuntimeError(
                        f"[{slug}] Cross-language smoke mismatch for {label}: got {got_lines!r}, ref {ref_lines!r}"
                    )
            else:
                if len(got_lines) != len(ref_lines) or any(
                    abs(int(g) - int(r)) > tolerance for g, r in zip(got_lines, ref_lines)
                ):
                    raise RuntimeError(
                        f"[{slug}] Cross-language smoke mismatch for {label}: got {got_lines!r}, ref {ref_lines!r}"
                    )


def measure_peak_rss_mb(cmd: list[str]) -> float | None:
    if sys.platform == "darwin" and Path("/usr/bin/time").is_file():
        res = subprocess.run(["/usr/bin/time", "-l", *cmd], capture_output=True, text=True, check=True)
        m = re.search(r"(\d+)\s+maximum resident set size", res.stderr)
        if m:
            return int(m.group(1)) / (1024.0 * 1024.0)
    return None


def run_benchmark(
    entry: dict[str, Any], virc_path: Path, smoke: bool, force_rss: bool
) -> dict[str, Any]:
    code = entry["code"]
    slug = entry["slug"]
    src_dir = BENCH_ROOT / entry["source_dir"]
    build_dir = BUILD_ROOT / slug
    arg = str(entry["smoke_arg"] if smoke else entry["default_arg"])
    warmups = 1 if smoke else int(entry.get("warmups", 2))
    runs = 1 if smoke else int(entry.get("runs", 7))
    tolerance = int(entry.get("oracle_tolerance", 0))
    want_rss = force_rss or (bool(entry.get("measure_rss", False)) and not smoke)

    compiled: list[dict[str, Any]] = []
    exe_ext = ".exe" if sys.platform == "win32" else ""
    for t in entry["targets"]:
        if smoke and t.get("fixed_arg") and str(t["fixed_arg"]) != arg:
            # Skip fixed-size variants during smoke if smoke_arg differs
            continue
        if t["lang"] != "vir" and resolve_compiler(t["lang"]) is None:
            continue
        out_bin = build_dir / f"{slug}_{t['id']}{exe_ext}"
        extra_flags = list(t.get("extra_flags", []))
        compile_ms = compile_target(virc_path, src_dir / t["source"], out_bin, t["lang"], extra_flags)
        size_kb = out_bin.stat().st_size / 1024.0
        pass_arg = t.get("pass_arg", True)
        cmd = [str(out_bin), arg] if pass_arg else [str(out_bin)]
        compiled.append({
            "id": t["id"],
            "label": t["label"],
            "lang": t["lang"],
            "cmd": cmd,
            "compile_ms": compile_ms,
            "size_kb": size_kb,
        })

    # Verify outputs first (BCH-SPC-0001 §6)
    outputs: dict[str, str] = {}
    rss_map: dict[str, float | None] = {}
    for item in compiled:
        res = subprocess.run(item["cmd"], capture_output=True, text=True, check=True)
        outputs[item["label"]] = res.stdout.strip()
        rss_map[item["label"]] = measure_peak_rss_mb(item["cmd"]) if want_rss else None

    verify_outputs(slug, outputs, entry.get("expected_output"), tolerance, smoke)

    # Warmup
    for item in compiled:
        for _ in range(warmups):
            subprocess.run(item["cmd"], stdout=subprocess.DEVNULL, check=True)

    # Interleaved timed runs (BCH-SPC-0001 §7)
    samples: dict[str, list[float]] = {item["label"]: [] for item in compiled}
    for _ in range(runs):
        for item in compiled:
            t0 = time.perf_counter()
            subprocess.run(item["cmd"], stdout=subprocess.DEVNULL, check=True)
            samples[item["label"]].append((time.perf_counter() - t0) * 1000.0)

    target_results: list[dict[str, Any]] = []
    for item in compiled:
        ts = samples[item["label"]]
        target_results.append({
            "id": item["id"],
            "label": item["label"],
            "lang": item["lang"],
            "median_ms": statistics.median(ts),
            "min_ms": min(ts),
            "max_ms": max(ts),
            "mean_ms": statistics.mean(ts),
            "sd_ms": statistics.stdev(ts) if len(ts) > 1 else 0.0,
            "compile_ms": item["compile_ms"],
            "size_kb": item["size_kb"],
            "peak_rss_mb": rss_map[item["label"]],
        })

    target_results.sort(key=lambda r: r["median_ms"])
    fastest = target_results[0]["median_ms"]
    for r in target_results:
        r["ratio"] = r["median_ms"] / fastest if fastest > 0 else 1.0

    ver_out = next(iter(outputs.values())).replace("\n", " | ")
    print(f"\n=== {code} {slug} (arg={arg}, verified: {ver_out}) ===")
    print(f"{'Target':28s} {'Median (ms)':>11s} {'Min (ms)':>9s} {'Mean±SD (ms)':>16s} {'Ratio':>7s} {'Compile':>9s} {'Size':>9s}")
    print("-" * 96)
    for r in target_results:
        sz = f"{r['size_kb']:.1f} KB" if r["size_kb"] < 1024 else f"{r['size_kb']/1024:.2f} MB"
        rss_note = f"  RSS={r['peak_rss_mb']:.1f}MB" if r["peak_rss_mb"] is not None else ""
        print(
            f"{r['label']:28s} {r['median_ms']:11.2f} {r['min_ms']:9.2f} "
            f"{r['mean_ms']:8.2f}±{r['sd_ms']:<7.2f} {r['ratio']:6.2f}x "
            f"{r['compile_ms']:7.1f}ms {sz:>9s}{rss_note}"
        )

    return {
        "code": code,
        "slug": slug,
        "title": entry["title"],
        "arg": arg,
        "verified_output": ver_out,
        "warmups": warmups,
        "runs": runs,
        "results": target_results,
    }


def emit_vps_report(env: dict[str, Any], suite_results: list[dict[str, Any]], title: str) -> Path:
    today_iso = dt.date.today().isoformat()
    cmd = [str(REPO_ROOT / "paper"), "new", "report", "BCH", title, "--date", today_iso]
    res = subprocess.run(cmd, cwd=REPO_ROOT, capture_output=True, text=True, check=True)
    m = re.search(r"Created (BCH-RPT-\d{4}-\d{8}): (\S+)", res.stdout)
    if not m:
        raise RuntimeError(f"Could not parse created report ID from: {res.stdout}")
    report_id, rel_path = m.group(1), m.group(2)
    report_path = REPO_ROOT / rel_path

    def pick(results: list[dict[str, Any]], tid: str) -> str:
        for r in results:
            if r["id"] == tid:
                return f"{r['median_ms']:.2f} ms"
        return "—"

    rows = []
    for item in suite_results:
        rs = item["results"]
        vir_row = next((r for r in rs if r["id"] == "vir"), rs[0])
        rows.append(
            f"| `{item['code']}` | {item['title']} | {pick(rs, 'vir')} | {pick(rs, 'c')} | "
            f"{pick(rs, 'cpp')} | {pick(rs, 'rust')} | {pick(rs, 'go')} | {vir_row['ratio']:.2f}x |"
        )
    table = "\n".join(rows)
    power_note = "DEGRADED_POWER_MODE (`lowpowermode = 1`)" if env["degraded_power_mode"] else f"CLEAN (`lowpowermode = {env['low_power_mode']}`, {env['power_source']})"

    meta, _ = vps.parse_paper(report_path)
    meta["owners"] = ["compiler"]
    meta["components"] = ["benchmarks", "papers/BCH"]
    meta["tags"] = ["benchmark", "baseline"] + (["degraded-power-mode"] if env["degraded_power_mode"] else ["clean-power"])

    body = f"""# {report_id} — {title}

## 1. Executive Summary

Kết quả chạy tự động `{len(suite_results)}` bài benchmark qua `benchmarks/run.py` trên `{env['cpu']}` với `{env['virc_version']}` (commit `{env['git_rev']}`).

## 2. Environment

| Field | Value |
|---|---|
| Host CPU | {env['cpu']} |
| OS / Arch | {env['os_arch']} |
| Power State / Low Power Mode | {power_note} |
| `virc` version | {env['virc_version']} |
| `clang` / `clang++` version | {env['clang_version']} |
| `rustc` version | {env['rustc_version']} |
| `go` version | {env['go_version']} |
| Git revision | `{env['git_rev']}` |

## 3. Methodology & Compliance

- Tuân thủ `BCH-SPC-0001` và `BCH-SPC-0002`.
- Toàn bộ `{len(suite_results)}/{len(suite_results)}` bài đã vượt qua xác minh output oracle trước khi tính giờ.
- Đo theo vòng tròn xen kẽ (interleaved), xếp hạng theo Median (ms).

## 4. Results Summary

| Code | Benchmark | Vir (`-O3`) | C (`-O3`) | C++ (`-O3`) | Rust (`-O3`) | Go | Ratio (Vir / Best) |
|---|---|---:|---:|---:|---:|---:|---:|
{table}

## 5. Analysis & Findings

- `OBSERVED`: Số liệu được thu thập tự động bằng `benchmarks/run.py` tại `{env['timestamp']}`.

## 6. Known Limitations

- Trạng thái nguồn điện lúc đo: {power_note}.

## 7. Follow-up Issues

- Xem `BCH-ISS-0001` và danh sách `VIRC-ISS-*` đang mở.

## 8. Conclusion

BASELINE_RECORDED

## 9. Related Papers

### Specifications

- `BCH-SPC-0001`
- `BCH-SPC-0002`

### Issues

- None linked yet.

## 10. Revision History

| Date | Change |
|---|---|
| {today_iso} | Generated benchmark report `{report_id}` via `benchmarks/run.py --emit-report`. |
"""
    vps.write_paper(report_path, meta, body)
    subprocess.run([str(REPO_ROOT / "paper"), "registry", "--write"], cwd=REPO_ROOT, check=True)
    subprocess.run([str(REPO_ROOT / "paper"), "validate"], cwd=REPO_ROOT, check=True)
    return report_path


def main() -> int:
    parser = argparse.ArgumentParser(description="Vir Cross-Language Benchmark Runner (BCH-SPC-0001)")
    parser.add_argument("--virc", type=Path, default=REPO_ROOT / "bin" / "virc", help="Path to virc binary")
    parser.add_argument("--bench", help="Comma-separated benchmark slugs or codes (e.g. sieve,matmul or BCH-001)")
    parser.add_argument("--category", help="Run all benchmarks in a category (integer, fp, simd, bitwise, branch, memory, recursion, datastruct, text, abstraction)")
    parser.add_argument("--all", action="store_true", help="Run all 19 registered benchmarks")
    parser.add_argument("--smoke", action="store_true", help="Fast compilation + oracle verification smoke run")
    parser.add_argument("--rss", action="store_true", help="Force Peak RSS measurement on every benchmark")
    parser.add_argument("--allow-low-power", action="store_true", help="Allow running even when macOS Low Power Mode is enabled")
    parser.add_argument("--emit-report", action="store_true", help="Emit a dated VPS BCH-RPT-<NNNN>-<YYYYMMDD> paper")
    parser.add_argument("--report-title", default="Cross-language benchmark run", help="Title for emitted BCH-RPT paper")
    parser.add_argument("--validate-registry", action="store_true", help="Validate benchmarks/REGISTRY.yaml and exit")
    args = parser.parse_args()

    reg = load_registry()
    errors = validate_registry(reg)
    if errors:
        for e in errors:
            print(f"ERROR: {e}", file=sys.stderr)
        return 1
    if args.validate_registry:
        print(f"Registry valid: {len(reg['benchmarks'])} standardized benchmarks, {len(reg.get('legacy_benchmarks', []))} legacy.")
        return 0

    env = collect_environment(args.virc)
    print(f"Host: {env['cpu']} | {env['os_arch']} | Power: {env['power_source']} (lowpowermode={env['low_power_mode']})")
    print(f"Vir:  {env['virc_version']} | Git: {env['git_rev']}")

    if env["degraded_power_mode"] and not args.smoke and not args.allow_low_power:
        print(
            "ERROR: macOS Low Power Mode is ENABLED (lowpowermode=1), violating BCH-SPC-0001 §3.\n"
            "Turn off Low Power Mode for official measurements, or pass --allow-low-power / --smoke.",
            file=sys.stderr,
        )
        return 2

    selected = list(reg["benchmarks"])
    if args.bench:
        wanted = {tok.strip().lower() for tok in args.bench.split(",") if tok.strip()}
        selected = [b for b in selected if b["slug"].lower() in wanted or b["code"].lower() in wanted]
    elif args.category:
        selected = [b for b in selected if b.get("category") == args.category]
    elif not args.all and not args.smoke:
        parser.print_help()
        return 0

    if not selected:
        print("ERROR: No matching benchmarks selected.", file=sys.stderr)
        return 1

    suite_results = [run_benchmark(b, args.virc, smoke=args.smoke, force_rss=args.rss) for b in selected]

    RESULTS_ROOT.mkdir(parents=True, exist_ok=True)
    ts = dt.datetime.now().strftime("%Y%m%d_%H%M%S")
    mode = "smoke" if args.smoke else "run"
    json_path = RESULTS_ROOT / f"{mode}_{ts}.json"
    json_path.write_text(json.dumps({"environment": env, "benchmarks": suite_results}, indent=2) + "\n", encoding="utf-8")
    print(f"\nSaved raw JSON results: {json_path.relative_to(REPO_ROOT)}")

    if args.emit_report:
        if args.smoke:
            print("ERROR: --emit-report cannot be used with --smoke (BCH-SPC-0001 §7).", file=sys.stderr)
            return 2
        report_path = emit_vps_report(env, suite_results, args.report_title)
        print(f"Emitted validated VPS report: {report_path.relative_to(REPO_ROOT)}")

    return 0


if __name__ == "__main__":
    raise SystemExit(main())
