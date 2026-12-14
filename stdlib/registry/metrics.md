---
module: metrics
title: Metrics
summary: Prometheus-compatible application metrics collection, counters, gauges, histograms, and exposition text formatting.
source:
  - name: observability.metrics
    path: vir/observability/metrics.vri
status: stable
notes: >-
  Provides thread-safe metrics recording primitives (monotonic Counter, variable Gauge,
  bucketed Histogram with configurable bounds) and standard Prometheus text exposition format generation.
---

# Metrics

The `metrics` module provides in-process application observability primitives for instrumentation,
including monotonic counters, bidirectional gauges, bucketed latency histograms, and standard
Prometheus text exposition export.

```vir
import MetricRegistry, Counter, registry_new, counter_new, counter_inc, registry_add_counter, registry_expose from observability.metrics

func main:
    var reg = registry_new()
    var requests = counter_new("http_requests_total", "Total HTTP requests processed")
    counter_inc(requests, "")
    registry_add_counter(reg, requests)

    let metrics_text = registry_expose(reg)
    out 0
end.
```

## Boundary

| In `metrics` | Not in `metrics` |
|---|---|
| Monotonic counters, variable gauges, bucketed histograms | HTTP scraping endpoint server loop → `intervir.http` |
| Metric registry aggregation and label indexing | Push-gateway network client transmission → `net` |
| Prometheus text exposition format serialization | Structured log event emission → [`log`](log.md) |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `METRIC_COUNTER` | `metrics.typeCounter` | `const typeCounter: int = 1` | `vir/observability/metrics.vri` | rename |
| `METRIC_GAUGE` | `metrics.typeGauge` | `const typeGauge: int = 2` | `vir/observability/metrics.vri` | rename |
| `METRIC_HISTOGRAM` | `metrics.typeHistogram` | `const typeHistogram: int = 3` | `vir/observability/metrics.vri` | rename |
| `Counter` | `metrics.Counter` | `entity Counter: name: string, help: string, values: Map` | `vir/observability/metrics.vri` | keep |
| `Gauge` | `metrics.Gauge` | `entity Gauge: name: string, help: string, values: Map` | `vir/observability/metrics.vri` | keep |
| `HistBucket` | `metrics.Bucket` | `entity Bucket: upperBound: float, count: int` | `vir/observability/metrics.vri` | rename |
| `Histogram` | `metrics.Histogram` | `entity Histogram: name: string, help: string, buckets: Vec, sum: float, count: int` | `vir/observability/metrics.vri` | keep |
| `MetricRegistry` | `metrics.Registry` | `entity Registry: counters: Vec, gauges: Vec, histograms: Vec` | `vir/observability/metrics.vri` | rename |
| `counter_new` | `metrics.counter` | `metrics.counter(name: string, help: string) -> Counter` | `vir/observability/metrics.vri` | rename |
| `counter_inc` | `metrics.increment` | `metrics.increment(ref counter: Counter, labels: string)` | `vir/observability/metrics.vri` | rename |
| `counter_add` | `metrics.add` | `metrics.add(ref counter: Counter, labels: string, value: float)` | `vir/observability/metrics.vri` | rename |
| `counter_get` | `metrics.getCounter` | `metrics.getCounter(ref counter: Counter, labels: string) -> float` | `vir/observability/metrics.vri` | rename |
| `gauge_new` | `metrics.gauge` | `metrics.gauge(name: string, help: string) -> Gauge` | `vir/observability/metrics.vri` | rename |
| `gauge_set` | `metrics.setGauge` | `metrics.setGauge(ref gauge: Gauge, labels: string, value: float)` | `vir/observability/metrics.vri` | rename |
| `gauge_inc` | `metrics.incrementGauge`| `metrics.incrementGauge(ref gauge: Gauge, labels: string)` | `vir/observability/metrics.vri` | rename |
| `gauge_dec` | `metrics.decrementGauge`| `metrics.decrementGauge(ref gauge: Gauge, labels: string)` | `vir/observability/metrics.vri` | rename |
| `gauge_get` | `metrics.getGauge` | `metrics.getGauge(ref gauge: Gauge, labels: string) -> float` | `vir/observability/metrics.vri` | rename |
| `histogram_new` | `metrics.histogram` | `metrics.histogram(name: string, help: string, ref bounds: Vec) -> Histogram` | `vir/observability/metrics.vri` | rename |
| `histogram_default_bounds`| `metrics.defaultBounds`| `metrics.defaultBounds() -> Vec` | `vir/observability/metrics.vri` | rename |
| `histogram_observe` | `metrics.observe` | `metrics.observe(ref histogram: Histogram, value: float)` | `vir/observability/metrics.vri` | rename |
| `registry_new` | `metrics.alloc` | `metrics.alloc() -> Registry` | `vir/observability/metrics.vri` | rename |
| `registry_add_counter` | `metrics.addCounter` | `metrics.addCounter(ref registry: Registry, ref counter: Counter)` | `vir/observability/metrics.vri` | rename |
| `registry_add_gauge` | `metrics.addGauge` | `metrics.addGauge(ref registry: Registry, ref gauge: Gauge)` | `vir/observability/metrics.vri` | rename |
| `registry_add_histogram`| `metrics.addHistogram`| `metrics.addHistogram(ref registry: Registry, ref histogram: Histogram)` | `vir/observability/metrics.vri` | rename |
| `registry_expose` | `metrics.expose` | `metrics.expose(ref registry: Registry) -> string` | `vir/observability/metrics.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `metrics.typeCounter` | `metrics.typeCounter` | `const typeCounter: int = 1` | stable |
| `metrics.typeGauge` | `metrics.typeGauge` | `const typeGauge: int = 2` | stable |
| `metrics.typeHistogram`| `metrics.typeHistogram`| `const typeHistogram: int = 3` | stable |
| `metrics.Counter` | `metrics.Counter` | `entity Counter` | stable |
| `metrics.Gauge` | `metrics.Gauge` | `entity Gauge` | stable |
| `metrics.Bucket` | `metrics.Bucket` | `entity Bucket` | stable |
| `metrics.Histogram` | `metrics.Histogram` | `entity Histogram` | stable |
| `metrics.Registry` | `metrics.Registry` | `entity Registry` | stable |
| `metrics.counter` | `metrics.counter` | `metrics.counter(name: string, help: string) -> Counter` | stable |
| `metrics.increment` | `metrics.increment` | `metrics.increment(ref counter: Counter, labels: string)` | stable |
| `metrics.add` | `metrics.add` | `metrics.add(ref counter: Counter, labels: string, value: float)` | stable |
| `metrics.getCounter` | `metrics.getCounter` | `metrics.getCounter(ref counter: Counter, labels: string) -> float` | stable |
| `metrics.gauge` | `metrics.gauge` | `metrics.gauge(name: string, help: string) -> Gauge` | stable |
| `metrics.setGauge` | `metrics.setGauge` | `metrics.setGauge(ref gauge: Gauge, labels: string, value: float)` | stable |
| `metrics.incrementGauge`| `metrics.incrementGauge`| `metrics.incrementGauge(ref gauge: Gauge, labels: string)` | stable |
| `metrics.decrementGauge`| `metrics.decrementGauge`| `metrics.decrementGauge(ref gauge: Gauge, labels: string)` | stable |
| `metrics.getGauge` | `metrics.getGauge` | `metrics.getGauge(ref gauge: Gauge, labels: string) -> float` | stable |
| `metrics.histogram` | `metrics.histogram` | `metrics.histogram(name: string, help: string, ref bounds: Vec) -> Histogram` | stable |
| `metrics.defaultBounds`| `metrics.defaultBounds`| `metrics.defaultBounds() -> Vec` | stable |
| `metrics.observe` | `metrics.observe` | `metrics.observe(ref histogram: Histogram, value: float)` | stable |
| `metrics.alloc` | `metrics.alloc` | `metrics.alloc() -> Registry` | stable |
| `metrics.addCounter` | `metrics.addCounter` | `metrics.addCounter(ref registry: Registry, ref counter: Counter)` | stable |
| `metrics.addGauge` | `metrics.addGauge` | `metrics.addGauge(ref registry: Registry, ref gauge: Gauge)` | stable |
| `metrics.addHistogram` | `metrics.addHistogram`| `metrics.addHistogram(ref registry: Registry, ref histogram: Histogram)` | stable |
| `metrics.expose` | `metrics.expose` | `metrics.expose(ref registry: Registry) -> string` | stable |

---

<a id="metrics.typeCounter"></a>
## `metrics.typeCounter`

<!--
id: metrics.typeCounter
api: metrics.typeCounter
previous: METRIC_COUNTER
-->

```vir
const typeCounter: int = 1
```

Type discriminator constant identifying a Counter metric.

---

<a id="metrics.typeGauge"></a>
## `metrics.typeGauge`

<!--
id: metrics.typeGauge
api: metrics.typeGauge
previous: METRIC_GAUGE
-->

```vir
const typeGauge: int = 2
```

Type discriminator constant identifying a Gauge metric.

---

<a id="metrics.typeHistogram"></a>
## `metrics.typeHistogram`

<!--
id: metrics.typeHistogram
api: metrics.typeHistogram
previous: METRIC_HISTOGRAM
-->

```vir
const typeHistogram: int = 3
```

Type discriminator constant identifying a Histogram metric.

---

<a id="metrics.Counter"></a>
## `metrics.Counter`

<!--
id: metrics.Counter
api: metrics.Counter
-->

```vir
entity Counter:
    name: string
    help: string
    values: Map
```

Monotonically increasing cumulative metric tracking event counts.

---

<a id="metrics.Gauge"></a>
## `metrics.Gauge`

<!--
id: metrics.Gauge
api: metrics.Gauge
-->

```vir
entity Gauge:
    name: string
    help: string
    values: Map
```

Instantaneous numerical value metric that can arbitrarily increase and decrease.

---

<a id="metrics.Bucket"></a>
## `metrics.Bucket`

<!--
id: metrics.Bucket
api: metrics.Bucket
previous: HistBucket
-->

```vir
entity Bucket:
    upperBound: float
    count: int
```

Single upper-bound threshold bucket in a Histogram.

---

<a id="metrics.Histogram"></a>
## `metrics.Histogram`

<!--
id: metrics.Histogram
api: metrics.Histogram
-->

```vir
entity Histogram:
    name: string
    help: string
    buckets: Vec
    sum: float
    count: int
```

Statistical distribution metric sampling observations into configurable buckets.

---

<a id="metrics.Registry"></a>
## `metrics.Registry`

<!--
id: metrics.Registry
api: metrics.Registry
previous: MetricRegistry
-->

```vir
entity Registry:
    counters: Vec
    gauges: Vec
    histograms: Vec
```

Collector holding registered counters, gauges, and histograms.

---

<a id="metrics.counter"></a>
## `metrics.counter`

<!--
id: metrics.counter
api: metrics.counter
previous: counter_new
-->

```vir
metrics.counter(name: string, help: string) -> Counter
```

Constructs a new `Counter` with given identifier and descriptive documentation string.

### Parameters

#### `name: string`

Metric identifier.

#### `help: string`

Help documentation string.

### Returns

Initialized `Counter`.

### Errors

None.

---

<a id="metrics.increment"></a>
## `metrics.increment`

<!--
id: metrics.increment
api: metrics.increment
previous: counter_inc
-->

```vir
metrics.increment(ref counter: Counter, labels: string)
```

Increments counter value by 1.0 for the specified label set.

---

<a id="metrics.add"></a>
## `metrics.add`

<!--
id: metrics.add
api: metrics.add
previous: counter_add
-->

```vir
metrics.add(ref counter: Counter, labels: string, value: float)
```

Adds a non-negative float value to the counter.

---

<a id="metrics.getCounter"></a>
## `metrics.getCounter`

<!--
id: metrics.getCounter
api: metrics.getCounter
previous: counter_get
-->

```vir
metrics.getCounter(ref counter: Counter, labels: string) -> float
```

Reads current accumulated counter value for the specified labels.

---

<a id="metrics.gauge"></a>
## `metrics.gauge`

<!--
id: metrics.gauge
api: metrics.gauge
previous: gauge_new
-->

```vir
metrics.gauge(name: string, help: string) -> Gauge
```

Constructs a new `Gauge` with given name and documentation string.

---

<a id="metrics.setGauge"></a>
## `metrics.setGauge`

<!--
id: metrics.setGauge
api: metrics.setGauge
previous: gauge_set
-->

```vir
metrics.setGauge(ref gauge: Gauge, labels: string, value: float)
```

Sets instantaneous gauge value for the specified labels.

---

<a id="metrics.incrementGauge"></a>
## `metrics.incrementGauge`

<!--
id: metrics.incrementGauge
api: metrics.incrementGauge
previous: gauge_inc
-->

```vir
metrics.incrementGauge(ref gauge: Gauge, labels: string)
```

Increments gauge value by 1.0.

---

<a id="metrics.decrementGauge"></a>
## `metrics.decrementGauge`

<!--
id: metrics.decrementGauge
api: metrics.decrementGauge
previous: gauge_dec
-->

```vir
metrics.decrementGauge(ref gauge: Gauge, labels: string)
```

Decrements gauge value by 1.0.

---

<a id="metrics.getGauge"></a>
## `metrics.getGauge`

<!--
id: metrics.getGauge
api: metrics.getGauge
previous: gauge_get
-->

```vir
metrics.getGauge(ref gauge: Gauge, labels: string) -> float
```

Reads current instantaneous gauge value.

---

<a id="metrics.histogram"></a>
## `metrics.histogram`

<!--
id: metrics.histogram
api: metrics.histogram
previous: histogram_new
-->

```vir
metrics.histogram(name: string, help: string, ref bounds: Vec) -> Histogram
```

Constructs a Histogram with specified upper bound thresholds and an automatic `+Inf` bucket.

---

<a id="metrics.defaultBounds"></a>
## `metrics.defaultBounds`

<!--
id: metrics.defaultBounds
api: metrics.defaultBounds
previous: histogram_default_bounds
-->

```vir
metrics.defaultBounds() -> Vec
```

Generates standard Prometheus HTTP latency buckets (`0.005s` through `10.0s`).

---

<a id="metrics.observe"></a>
## `metrics.observe`

<!--
id: metrics.observe
api: metrics.observe
previous: histogram_observe
-->

```vir
metrics.observe(ref histogram: Histogram, value: float)
```

Records a numerical observation in the histogram, updating sum, count, and matching bucket thresholds.

---

<a id="metrics.alloc"></a>
## `metrics.alloc`

<!--
id: metrics.alloc
api: metrics.alloc
previous: registry_new
-->

```vir
metrics.alloc() -> Registry
```

Allocates an empty metric registry container.

---

<a id="metrics.addCounter"></a>
## `metrics.addCounter`

<!--
id: metrics.addCounter
api: metrics.addCounter
previous: registry_add_counter
-->

```vir
metrics.addCounter(ref registry: Registry, ref counter: Counter)
```

Registers a counter with the collector.

---

<a id="metrics.addGauge"></a>
## `metrics.addGauge`

<!--
id: metrics.addGauge
api: metrics.addGauge
previous: registry_add_gauge
-->

```vir
metrics.addGauge(ref registry: Registry, ref gauge: Gauge)
```

Registers a gauge with the collector.

---

<a id="metrics.addHistogram"></a>
## `metrics.addHistogram`

<!--
id: metrics.addHistogram
api: metrics.addHistogram
previous: registry_add_histogram
-->

```vir
metrics.addHistogram(ref registry: Registry, ref histogram: Histogram)
```

Registers a histogram with the collector.

---

<a id="metrics.expose"></a>
## `metrics.expose`

<!--
id: metrics.expose
api: metrics.expose
previous: registry_expose
-->

```vir
metrics.expose(ref registry: Registry) -> string
```

Serializes all registered metrics into standard Prometheus exposition text format.

## Notes

- Conforms to Prometheus text exposition format version 0.0.4 (`# HELP`, `# TYPE`, bucket labels, `_sum`, `_count`).

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_metrics_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Observability tests: Counter increment/add, Gauge set/inc/dec, Histogram observation and bucket distribution, Prometheus format exposition.
- Semantic validation: `./bin/virc stdlib/vir/observability/metrics.vri --check --json` passes with zero diagnostics.

