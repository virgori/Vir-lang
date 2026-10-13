---
module: rand
title: Rand
summary: Pseudo-random number generator based on the deterministic xoshiro256** algorithm.
source:
  - name: rand
    path: vir/rand/rand.vri
status: stable
notes: >-
  Deterministic PRNG for testing, simulations, games, and hash seed randomization.
  Strictly non-cryptographic; secret generation must use crypto.rng instead.
---

# Rand

Pseudo-random number generation built on SplitMix64 seeding and the xoshiro256**
algorithm. Designed for deterministic reproduction, fuzzing, testing, and
general simulations.

## Boundary

| In `rand` | Out |
|---|---|
| Deterministic xoshiro256** PRNG state (`Rng`) | Cryptographic keys, secrets, tokens, nonces → [`crypto.rng`](crypto.md) |
| Reproducible seeding via SplitMix64 | Hardware / OS entropy collection → [`crypto.rng`](crypto.md) |
| Uniform ranges, floats, bools, and slice shuffles | Security-sensitive random numbers (fail-closed) |
| Global thread-default PRNG instance | Cross-thread shared mutable PRNG synchronization |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `rng_new` | `rand.new` | `rand.new(seed: int) -> Rng` | `vir/rand/rand.vri` | rename |
| `rng_from_time` | `rand.fromTime` | `rand.fromTime() -> Rng` | `vir/rand/rand.vri` | rename |
| `rng_next_u64` | `rand.nextU64` | `rand.nextU64(ref r: Rng) -> int` | `vir/rand/rand.vri` | rename |
| `rng_next_i64` | `rand.nextI64` | `rand.nextI64(ref r: Rng) -> int` | `vir/rand/rand.vri` | rename |
| `rng_next_u32` | `rand.nextU32` | `rand.nextU32(ref r: Rng) -> int` | `vir/rand/rand.vri` | rename |
| `rng_next_bool` | `rand.nextBool` | `rand.nextBool(ref r: Rng) -> bool` | `vir/rand/rand.vri` | rename |
| `rng_next_f64` | `rand.nextF64` | `rand.nextF64(ref r: Rng) -> float` | `vir/rand/rand.vri` | rename |
| `rng_range_i64` | `rand.rangeI64` | `rand.rangeI64(ref r: Rng, low: int, high: int) -> int` | `vir/rand/rand.vri` | rename |
| `rng_range_usize` | `rand.rangeUsize` | `rand.rangeUsize(ref r: Rng, low: int, high: int) -> int` | `vir/rand/rand.vri` | rename |
| `rng_range_f64` | `rand.rangeF64` | `rand.rangeF64(ref r: Rng, low: float, high: float) -> float` | `vir/rand/rand.vri` | rename |
| `rng_shuffle` | `rand.shuffle` | `rand.shuffle of (T)(ref r: Rng, ref values: Vec of (T)) -> void` | `vir/rand/rand.vri` | rename |
| `rng_choice` | `rand.choice` | `rand.choice of (T)(ref r: Rng, values: Vec of (T)) -> T` | `vir/rand/rand.vri` | rename |
| `rng_fill_bytes` | `rand.fillBytes` | `rand.fillBytes(ref r: Rng, buffer: ptr, length: int) -> void` | `vir/rand/rand.vri` | rename |
| `random_u64` | `rand.randomU64` | `rand.randomU64() -> int` | `vir/rand/rand.vri` | rename |
| `random_i64` | `rand.randomI64` | `rand.randomI64() -> int` | `vir/rand/rand.vri` | rename |
| `random_f64` | `rand.randomF64` | `rand.randomF64() -> float` | `vir/rand/rand.vri` | rename |
| `random_range` | `rand.randomRange` | `rand.randomRange(low: int, high: int) -> int` | `vir/rand/rand.vri` | rename |
| `random_bool` | `rand.randomBool` | `rand.randomBool() -> bool` | `vir/rand/rand.vri` | rename |
| `seed_random` | `rand.seedRandom` | `rand.seedRandom(seed: int) -> void` | `vir/rand/rand.vri` | rename |
| `rand_int` | `rand.randomRange` | `rand.randomRange(low: int, high: int) -> int` | `vir/rand/rand.vri` | merge |
| `rand_float` | `rand.rangeF64` | `rand.rangeF64(ref r: Rng, low: float, high: float) -> float` | `vir/rand/rand.vri` | merge |
| `rand_u32` | `rand.nextU32` | `rand.nextU32(ref r: Rng) -> int` | `vir/rand/rand.vri` | merge |
| `rand_bytes` | `rand.fillBytes` | `rand.fillBytes(ref r: Rng, buffer: ptr, length: int) -> void` | `vir/rand/rand.vri` | split |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `rand.Rng` | `rand.Rng` | `entity Rng` | stable |
| `rand.new` | `rand.new` | `rand.new(seed: int) -> Rng` | stable |
| `rand.fromTime` | `rand.fromTime` | `rand.fromTime() -> Rng` | stable |
| `rand.nextU64` | `rand.nextU64` | `rand.nextU64(ref r: Rng) -> int` | stable |
| `rand.nextI64` | `rand.nextI64` | `rand.nextI64(ref r: Rng) -> int` | stable |
| `rand.nextU32` | `rand.nextU32` | `rand.nextU32(ref r: Rng) -> int` | stable |
| `rand.nextBool` | `rand.nextBool` | `rand.nextBool(ref r: Rng) -> bool` | stable |
| `rand.nextF64` | `rand.nextF64` | `rand.nextF64(ref r: Rng) -> float` | stable |
| `rand.rangeI64` | `rand.rangeI64` | `rand.rangeI64(ref r: Rng, low: int, high: int) -> int` | stable |
| `rand.rangeUsize` | `rand.rangeUsize` | `rand.rangeUsize(ref r: Rng, low: int, high: int) -> int` | stable |
| `rand.rangeF64` | `rand.rangeF64` | `rand.rangeF64(ref r: Rng, low: float, high: float) -> float` | stable |
| `rand.shuffle` | `rand.shuffle` | `rand.shuffle of (T)(ref r: Rng, ref values: Vec of (T)) -> void` | stable |
| `rand.choice` | `rand.choice` | `rand.choice of (T)(ref r: Rng, values: Vec of (T)) -> T` | stable |
| `rand.fillBytes` | `rand.fillBytes` | `rand.fillBytes(ref r: Rng, buffer: ptr, length: int) -> void` | stable |
| `rand.randomU64` | `rand.randomU64` | `rand.randomU64() -> int` | stable |
| `rand.randomI64` | `rand.randomI64` | `rand.randomI64() -> int` | stable |
| `rand.randomF64` | `rand.randomF64` | `rand.randomF64() -> float` | stable |
| `rand.randomRange` | `rand.randomRange` | `rand.randomRange(low: int, high: int) -> int` | stable |
| `rand.randomBool` | `rand.randomBool` | `rand.randomBool() -> bool` | stable |
| `rand.seedRandom` | `rand.seedRandom` | `rand.seedRandom(seed: int) -> void` | stable |

---

<a id="rand.Rng"></a>
## `rand.Rng`

<!--
id: rand.Rng
api: rand.Rng
-->

```vir
entity Rng:
    s0: int
    s1: int
    s2: int
    s3: int
end.
```

State container for the xoshiro256** pseudo-random number generator, comprising
four 64-bit integer state variables (`s0`, `s1`, `s2`, `s3`). Instances must be
created via `rand.new` or `rand.fromTime` to ensure proper SplitMix64 diffusion.

### Parameters

None.

### Returns

An `Rng` value holding the internal 256-bit generator state.

### Errors

None.

### Example

```vir
import Rng, new from rand

var rng = new(42)
```

---

<a id="rand.new"></a>
## `rand.new`

<!--
id: rand.new
api: rand.new
previous: rng_new
-->

```vir
func new(seed: int) -> Rng
```

Constructs an `Rng` instance seeded deterministically from an integer seed using
the SplitMix64 algorithm to initialize the four 64-bit state words. Identical
seeds yield identical sequences across runs.

### Parameters

#### `seed: int`
Arbitrary 64-bit integer seed value. Zero is valid because SplitMix64 scrambles
all bits.

### Returns

An initialized `Rng` instance ready for generation.

### Errors

None.

### Example

```vir
import new from rand

var r = new(12345)
```

---

<a id="rand.fromTime"></a>
## `rand.fromTime`

<!--
id: rand.fromTime
api: rand.fromTime
previous: rng_from_time
-->

```vir
func fromTime() -> Rng
```

Constructs an `Rng` instance seeded non-deterministically from the current
system clock timestamp in nanoseconds.

### Parameters

None.

### Returns

An `Rng` instance initialized with current timestamp entropy.

### Errors

None.

### Example

```vir
import fromTime from rand

var r = fromTime()
```

---

<a id="rand.nextU64"></a>
## `rand.nextU64`

<!--
id: rand.nextU64
api: rand.nextU64
previous: rng_next_u64
-->

```vir
func nextU64(ref r: Rng) -> int
```

Advances the generator state according to the xoshiro256** algorithm and returns
the next pseudo-random 64-bit unsigned integer value.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

### Returns

A 64-bit integer in the full domain `[0, 2^64 - 1]`.

### Errors

None.

### Example

```vir
import new, nextU64 from rand

var r = new(100)
var value = nextU64(r)
```

---

<a id="rand.nextI64"></a>
## `rand.nextI64`

<!--
id: rand.nextI64
api: rand.nextI64
previous: rng_next_i64
-->

```vir
func nextI64(ref r: Rng) -> int
```

Returns the next pseudo-random 64-bit signed integer value.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

### Returns

A 64-bit signed integer in the domain `[-2^63, 2^63 - 1]`.

### Errors

None.

### Example

```vir
import new, nextI64 from rand

var r = new(100)
var val = nextI64(r)
```

---

<a id="rand.nextU32"></a>
## `rand.nextU32`

<!--
id: rand.nextU32
api: rand.nextU32
previous: rng_next_u32
-->

```vir
func nextU32(ref r: Rng) -> int
```

Returns the upper 32 bits of the next pseudo-random 64-bit word.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

### Returns

A 32-bit unsigned integer in `[0, 2^32 - 1]`.

### Errors

None.

### Example

```vir
import new, nextU32 from rand

var r = new(100)
var u = nextU32(r)
```

---

<a id="rand.nextBool"></a>
## `rand.nextBool`

<!--
id: rand.nextBool
api: rand.nextBool
previous: rng_next_bool
-->

```vir
func nextBool(ref r: Rng) -> bool
```

Returns a pseudo-random boolean value with uniform probability (50% true, 50% false).

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

### Returns

A boolean flag (`true` or `false`).

### Errors

None.

### Example

```vir
import new, nextBool from rand

var r = new(100)
var coin = nextBool(r)
```

---

<a id="rand.nextF64"></a>
## `rand.nextF64`

<!--
id: rand.nextF64
api: rand.nextF64
previous: rng_next_f64
-->

```vir
func nextF64(ref r: Rng) -> float
```

Returns a pseudo-random 64-bit floating point number uniformly distributed in the
half-open interval `[0.0, 1.0)`.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

### Returns

A 64-bit float in `[0.0, 1.0)`.

### Errors

None.

### Example

```vir
import new, nextF64 from rand

var r = new(100)
var prob = nextF64(r)
```

---

<a id="rand.rangeI64"></a>
## `rand.rangeI64`

<!--
id: rand.rangeI64
api: rand.rangeI64
previous: rng_range_i64
-->

```vir
func rangeI64(ref r: Rng, low: int, high: int) -> int
```

Returns a pseudo-random 64-bit integer uniformly distributed in the half-open
interval `[low, high)`. If `low >= high`, returns `low`.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

#### `low: int`
Inclusive lower bound.

#### `high: int`
Exclusive upper bound.

### Returns

An integer in `[low, high)`.

### Errors

None.

### Example

```vir
import new, rangeI64 from rand

var r = new(100)
var dieRoll = rangeI64(r, 1, 7)
```

---

<a id="rand.rangeUsize"></a>
## `rand.rangeUsize`

<!--
id: rand.rangeUsize
api: rand.rangeUsize
previous: rng_range_usize
-->

```vir
func rangeUsize(ref r: Rng, low: int, high: int) -> int
```

Returns a pseudo-random non-negative index uniformly distributed in `[low, high)`.
If `low >= high`, returns `low`.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

#### `low: int`
Inclusive lower index bound.

#### `high: int`
Exclusive upper index bound.

### Returns

An index integer in `[low, high)`.

### Errors

None.

### Example

```vir
import new, rangeUsize from rand

var r = new(100)
var idx = rangeUsize(r, 0, 10)
```

---

<a id="rand.rangeF64"></a>
## `rand.rangeF64`

<!--
id: rand.rangeF64
api: rand.rangeF64
previous: rng_range_f64
-->

```vir
func rangeF64(ref r: Rng, low: float, high: float) -> float
```

Returns a pseudo-random floating point value uniformly distributed in the
half-open interval `[low, high)`.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

#### `low: float`
Inclusive lower floating bound.

#### `high: float`
Exclusive upper floating bound.

### Returns

A float in `[low, high)`.

### Errors

None.

### Example

```vir
import new, rangeF64 from rand

var r = new(100)
var temperature = rangeF64(r, 20.0, 30.0)
```

---

<a id="rand.shuffle"></a>
## `rand.shuffle`

<!--
id: rand.shuffle
api: rand.shuffle
previous: rng_shuffle
-->

```vir
func shuffle of (T)(ref r: Rng, ref values: Vec of (T))
```

Shuffles the elements of the provided growable vector in-place using the
Fisher-Yates (Knuth) algorithm.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

#### `values: Vec of (T)`
Mutable reference to the vector whose elements are to be rearranged.

### Returns

Void.

### Errors

None.

### Example

```vir
import new, shuffle from rand
import Vec from collections.vec

var r = new(100)
var v = Vec.new of (int)()
v.push(1)
v.push(2)
v.push(3)
shuffle of (int)(r, v)
```

---

<a id="rand.choice"></a>
## `rand.choice`

<!--
id: rand.choice
api: rand.choice
previous: rng_choice
-->

```vir
func choice of (T)(ref r: Rng, values: Vec of (T)) -> T
```

Selects and returns an element chosen uniformly at random from the non-empty
vector.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

#### `values: Vec of (T)`
Vector from which to sample an element. Must not be empty.

### Returns

The sampled element of type `T`.

### Errors

None.

### Example

```vir
import new, choice from rand
import Vec from collections.vec

var r = new(100)
var v = Vec.new of (int)()
v.push(10)
v.push(20)
var picked = choice of (int)(r, v)
```

---

<a id="rand.fillBytes"></a>
## `rand.fillBytes`

<!--
id: rand.fillBytes
api: rand.fillBytes
previous: rng_fill_bytes
-->

```vir
func fillBytes(ref r: Rng, buffer: ptr, length: int)
```

Fills a caller-owned raw buffer with `length` pseudo-random bytes generated from
`r`. Does not allocate memory.

### Parameters

#### `r: Rng`
Mutable reference to the generator state.

#### `buffer: ptr`
Pointer to the caller-allocated memory destination.

#### `length: int`
Number of bytes to write. Must be non-negative.

### Returns

Void.

### Errors

None.

### Example

```vir
import new, fillBytes from rand

var r = new(100)
var raw = alloc(64)
fillBytes(r, raw, 64)
free(raw)
```

---

<a id="rand.randomU64"></a>
## `rand.randomU64`

<!--
id: rand.randomU64
api: rand.randomU64
previous: random_u64
-->

```vir
func randomU64() -> int
```

Returns the next pseudo-random 64-bit integer using the global default generator.

### Parameters

None.

### Returns

A 64-bit unsigned integer value.

### Errors

None.

### Example

```vir
import randomU64 from rand

var val = randomU64()
```

---

<a id="rand.randomI64"></a>
## `rand.randomI64`

<!--
id: rand.randomI64
api: rand.randomI64
previous: random_i64
-->

```vir
func randomI64() -> int
```

Returns the next pseudo-random 64-bit signed integer using the global default generator.

### Parameters

None.

### Returns

A 64-bit signed integer value.

### Errors

None.

### Example

```vir
import randomI64 from rand

var val = randomI64()
```

---

<a id="rand.randomF64"></a>
## `rand.randomF64`

<!--
id: rand.randomF64
api: rand.randomF64
previous: random_f64
-->

```vir
func randomF64() -> float
```

Returns the next pseudo-random 64-bit float in `[0.0, 1.0)` using the global default generator.

### Parameters

None.

### Returns

A 64-bit float in `[0.0, 1.0)`.

### Errors

None.

### Example

```vir
import randomF64 from rand

var f = randomF64()
```

---

<a id="rand.randomRange"></a>
## `rand.randomRange`

<!--
id: rand.randomRange
api: rand.randomRange
previous: random_range
-->

```vir
func randomRange(low: int, high: int) -> int
```

Returns a pseudo-random integer in `[low, high)` using the global default generator.

### Parameters

#### `low: int`
Inclusive lower bound.

#### `high: int`
Exclusive upper bound.

### Returns

An integer in `[low, high)`.

### Errors

None.

### Example

```vir
import randomRange from rand

var roll = randomRange(1, 7)
```

---

<a id="rand.randomBool"></a>
## `rand.randomBool`

<!--
id: rand.randomBool
api: rand.randomBool
previous: random_bool
-->

```vir
func randomBool() -> bool
```

Returns a pseudo-random boolean using the global default generator.

### Parameters

None.

### Returns

A boolean flag.

### Errors

None.

### Example

```vir
import randomBool from rand

var coin = randomBool()
```

---

<a id="rand.seedRandom"></a>
## `rand.seedRandom`

<!--
id: rand.seedRandom
api: rand.seedRandom
previous: seed_random
-->

```vir
func seedRandom(seed: int)
```

Re-seeds the global default generator with a deterministic seed value.

### Parameters

#### `seed: int`
The 64-bit integer seed value.

### Returns

Void.

### Errors

None.

### Example

```vir
import seedRandom, randomU64 from rand

seedRandom(42)
var deterministic = randomU64()
```

## Notes

- `rand` implements xoshiro256** with SplitMix64 initialization. It has a period
  of `2^256 - 1` and passes standard empirical PRNG test batteries (BigCrush).
- It is **not** cryptographically secure. State recovery is mathematically
  feasible after observing consecutive outputs. Never generate private keys,
  salts, password tokens, or authentication challenges with `rand`.
- For cryptographic security, use [`crypto.rng`](crypto.md).
