---
module: collation
title: Collation
summary: Unicode collation compare + sort key — namespace collation.*.
source:
  - name: str.collation
    path: vir/str/collation.vri
status: draft
notes: >-
  Thin surface: compare + key → Buffer. Complete Unicode 17.0.0 DUCET,
  non-ignorable tertiary ordering. No compareCi or locale tailoring.
  Sort keys use Buffer. Shared pin and provenance in unicode.md.
---

# Collation

Unicode collation (UTS #10 / UCA-oriented) for ordering strings.

```vir
collation.compare(a, b) -> int     # <0 / 0 / >0
collation.key(s) -> Buffer         # binary sort key
```

Default ordering is **non-ignorable tertiary UCA**, with canonical NFD,
contractions (including discontiguous matching), expansions and implicit weights.
The generated table contains all 39,749 DUCET entries. Native verification
checks 208,039 adjacent valid sequences in the official non-ignorable short
ordering corpus; 30 ill-formed surrogate rows are rejected by the strict UTF-8
input contract. Shifted alternate weighting is not exposed. Keys are binary,
version-dependent values and must not be persisted across Unicode upgrades.

Locale-specific tailoring is **out** of this pass.

Shares the **stdlib Unicode data version** with [`unicode`](unicode.md)
(pin: **`17.0.0`**) and sibling text modules. Public string inputs inherit
VIRC-ISS-0089; Slice/Buffer internals remain length-bearing.

## Boundary

| In `collation` | Not in `collation` |
|---|---|
| Default `compare` / `key` | `compareCi` / case-fold API (separate audit) |
| Binary sort keys as [`Buffer`](buffer.md) | Building keys with [`StringBuilder`](builder.md) |
| | User-managed table object as the only compare path |
| | Locale tailoring |
| | Exposing `compare_keys` as required public |

## Architecture correction (closed)

Sort keys are **arbitrary binary**, not UTF-8 text:

```text
StringBuilder → valid UTF-8 text construction
Buffer        → arbitrary binary / collation keys
```

Implementation must **not** use `sb_append_byte` / `StringBuilder` for key
material. That conflicts with the [`builder`](builder.md) UTF-8 invariant.

```vir
collation.key(s) -> Buffer
```

## Public surface (closed)

```text
collation
├── compare
└── key
```

Default table is internal. Users must **not** be forced to construct/manage a
`CollationTable` for ordinary compare. If an advanced table parameter exists
later, it is optional — not the canonical path.

`collation_compare_keys` stays **internal** (or becomes ordinary `Buffer`
byte-lex compare).

## `compareCi` — removed

Case-insensitive compare ≠ collation. Current `collation_compare_ci` (and its
byte-index bug) is **out** of the canonical surface. Future Unicode case
folding needs its own audit (`casefold` / similar) — not a `compareCi` alias.

## Migration map

| Current | Public | Action |
|---|---|---|
| `collation_compare` | `collation.compare` | **rename** · default table internal |
| `collation_sort_key` | `collation.key` | **rename** · return `Buffer` |
| `collation_compare_keys` | — | **internal** |
| `collation_compare_ci` | — | **remove** public |
| `collation_default_table` | — | **internal** |
| `CollationTable` / `CollationElement` | — | **internal** unless advanced API later |
| `StringBuilder` in key path | `Buffer` | **fix** |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `collation.compare` | `collation.compare` | `collation.compare(a: string, b: string) -> int` | proposed |
| `collation.key` | `collation.key` | `collation.key(s: string) -> Buffer` | proposed |

---

<a id="collation.compare"></a>
## `collation.compare`

```vir
collation.compare(a: string, b: string) -> int
```

Ordering under default Unicode collation data: `<0` / `0` / `>0`.

Distinct from [`string.cmp`](string.md) (raw UTF-8 byte order).

### Status

`proposed` — **present** with explicit table arg — migrate to default-internal;
data coverage = **debt**.

### Implementation mapping

`vir/str/collation.vri` → `collation_compare`.

---

<a id="collation.key"></a>
## `collation.key`

```vir
collation.key(s: string) -> Buffer
```

Binary sort key for `s`. Suitable for storage / binary compare. Not a `string`.

### Status

`proposed` — **present** as `collation_sort_key` (likely `Vec` today) — migrate
to `Buffer`; stop using `StringBuilder`.

### Implementation mapping

`vir/str/collation.vri` → `collation_sort_key`.

### See also

- [`buffer`](buffer.md)
- [`builder`](builder.md) — text only

---

## Implementation readiness

1. Namespace `collation.*`; drop public `compareCi` / forced table.
2. `key` → `Buffer`; remove `StringBuilder` from key construction.
3. Expand collation data to conforming coverage for pinned Unicode version.
4. Locale tailoring = later pass.

**Next after unicode pack:** [`format`](format.md) + parse (`to_i64` / …)
audit — separate from this cluster.
