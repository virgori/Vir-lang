#!/usr/bin/env python3
"""
tools/check_registry_naming.py — Deterministic Registry Naming Gate (VIR-SPC-0020 & STLB-ISS-0034)

Verifies that canonical standard library API registry documents conform to:
1. No unclassified snake_case in canonical API IDs, symbols, or signatures.
2. No abbreviated public parameters (buf, len) or snake_case parameters in canonical headings.
3. No UPPER_SNAKE_CASE constants in canonical public surfaces.
4. Allows legacy names exclusively in Migration Map tables and 'previous:' metadata.
"""

import sys
import os
import re
from pathlib import Path

FORBIDDEN_ABBREVIATIONS = {"buf", "len"}

def check_file(path: Path) -> list[str]:
    errors = []
    text = path.read_text(encoding="utf-8")
    lines = text.splitlines()

    in_migration_map = False
    in_api_table = False
    in_detailed_entry = False
    current_entry_id = None

    for idx, line in enumerate(lines, 1):
        stripped = line.strip()

        # Track section boundaries
        if stripped.startswith("## Migration map"):
            in_migration_map = True
            in_api_table = False
            continue
        elif stripped.startswith("## API"):
            in_migration_map = False
            in_api_table = True
            continue
        elif stripped.startswith("## `") or stripped.startswith("## "):
            in_migration_map = False
            in_api_table = False
            in_detailed_entry = True

        # Check API table rows
        if in_api_table and stripped.startswith("|"):
            parts = [p.strip() for p in stripped.split("|")[1:-1]]
            if len(parts) >= 3 and parts[0] != "ID" and not parts[0].startswith("---"):
                api_id = parts[0].strip("`")
                api_sym = parts[1].strip("`")
                # Exclude explicitly deprecated or internal status if any
                status = parts[3] if len(parts) >= 4 else ""
                if status in ("stable", "draft", "proposed", "planned"):
                    if "_" in api_id:
                        errors.append(f"{path}:{idx}: Canonical API ID contains snake_case: '{api_id}'")
                    if "_" in api_sym:
                        errors.append(f"{path}:{idx}: Canonical API symbol contains snake_case: '{api_sym}'")

        # Check HTML comment metadata in detailed entry
        if stripped.startswith("id:") and not in_migration_map:
            val = stripped.split(":", 1)[1].strip()
            if "_" in val and not val.startswith("legacy_"):
                errors.append(f"{path}:{idx}: Canonical metadata id contains snake_case: '{val}'")
        if stripped.startswith("api:") and not in_migration_map:
            val = stripped.split(":", 1)[1].strip()
            if "_" in val and not val.startswith("legacy_"):
                errors.append(f"{path}:{idx}: Canonical metadata api contains snake_case: '{val}'")

        # Check parameter headings: #### `name: type`
        if stripped.startswith("#### `") and not in_migration_map:
            m = re.match(r"^####\s*`([a-zA-Z0-9_]+)\s*:", stripped)
            if m:
                param_name = m.group(1)
                if "_" in param_name:
                    errors.append(f"{path}:{idx}: Canonical parameter contains snake_case: '{param_name}'")
                if param_name in FORBIDDEN_ABBREVIATIONS:
                    errors.append(f"{path}:{idx}: Canonical parameter uses forbidden abbreviation: '{param_name}'")

        # Check constant naming in canonical API table or headings
        if in_api_table and stripped.startswith("|"):
            parts = [p.strip() for p in stripped.split("|")[1:-1]]
            if len(parts) >= 2:
                sym = parts[1].strip("`")
                if re.match(r"^[A-Z0-9]+_[A-Z0-9_]+$", sym):
                    errors.append(f"{path}:{idx}: Canonical constant uses UPPER_SNAKE_CASE: '{sym}'")

    return errors

def main():
    repo_root = Path(__file__).resolve().parent.parent
    registry_dir = repo_root / "stdlib" / "registry"

    # Files in scope for STLB-ISS-0034
    target_files = [
        registry_dir / "rand.md",
        registry_dir / "crypto.md",
    ]

    # Mode to check specific files or all
    if len(sys.argv) > 1:
        target_files = [Path(arg) for arg in sys.argv[1:]]

    all_errors = []
    for f in target_files:
        if not f.exists():
            print(f"ERROR: File not found: {f}", file=sys.stderr)
            sys.exit(1)
        errs = check_file(f)
        if errs:
            all_errors.extend(errs)

    if all_errors:
        print("Canonical Registry Naming Violations found:")
        for err in all_errors:
            print(f"  {err}")
        sys.exit(1)

    print(f"Registry naming check passed for {len(target_files)} file(s).")

if __name__ == "__main__":
    main()
