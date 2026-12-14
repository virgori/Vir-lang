---
module: router
title: Web Router
summary: HTTP request routing, path parameter extraction, wildcard matching, sub-router mounting, and response construction.
source:
  - name: web.router
    path: vir/web/router.vri
status: draft
notes: >-
  Provides URL path routing, parametric and wildcard segment matching, HTTP request/response modeling,
  and prefix mounting for web services.
---

# Web Router

The `web.router` module provides high-performance URL path routing, parameter extraction (`:param`),
wildcard segment matching (`*`), sub-router mounting, and HTTP request/response models.

```vir
import Router, router_new, router_get, router_post, router_match, router_mount from web.router
import Request, Response, response_json, STATUS_OK from web.router

func main:
    var r = router_new()
    router_get(r, "/users/:id", 101)
    router_post(r, "/users", 102)

    let match_res = router_match(r, "GET", "/users/42")
    if match_res.matched do
        # Matched route with handler 101
    end
    out 0
end.
```

## Boundary

| In `router` | Not in `router` |
|---|---|
| URL path parsing, segment tokenization, and matching | TCP socket listen / accept loops → [`socket`](socket.md) |
| Parametric `:param` and wildcard `*` extraction | HTTP/1.1 or HTTP/2 byte stream protocol framing → `intervir.http` |
| Route grouping and sub-router prefix mounting | HTML template rendering → [`html`](html.md) |
| In-memory `Request` and `Response` structures | Database persistence / ORM → [`sql`](sql.md) / [`sqlite`](sqlite.md) |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `Request` | `router.Request` | `entity Request: method: string, path: string, headers: Map of (string, string), query: Map of (string, string), body: string` | `vir/web/router.vri` | keep |
| `Response` | `router.Response` | `entity Response: status: int, headers: Map of (string, string), body: string` | `vir/web/router.vri` | keep |
| `RouteSegment` | `router.Segment` | `entity Segment: segmentType: int, value: string` | `vir/web/router.vri` | rename |
| `Route` | `router.Route` | `entity Route: method: string, pattern: string, segments: Vec of (Segment), handlerId: int` | `vir/web/router.vri` | rename |
| `RouteMatch` | `router.Match` | `entity Match: matched: bool, handlerId: int, parameters: Map of (string, string)` | `vir/web/router.vri` | rename |
| `Router` | `router.Router` | `entity Router: routes: Vec of (Route)` | `vir/web/router.vri` | keep |
| `request_new` | `router.request` | `router.request(method: string, path: string) -> Request` | `vir/web/router.vri` | rename |
| `response_new` | `router.response` | `router.response(status: int, body: string) -> Response` | `vir/web/router.vri` | rename |
| `response_json` | `router.json` | `router.json(status: int, jsonBody: string) -> Response` | `vir/web/router.vri` | rename |
| `response_html` | `router.html` | `router.html(status: int, htmlBody: string) -> Response` | `vir/web/router.vri` | rename |
| `response_redirect`| `router.redirect`| `router.redirect(location: string, permanent: bool) -> Response` | `vir/web/router.vri` | rename |
| `router_new` | `router.alloc` | `router.alloc() -> Router` | `vir/web/router.vri` | rename |
| `router_add` | `router.add` | `router.add(ref r: Router, method: string, pattern: string, handlerId: int)` | `vir/web/router.vri` | rename |
| `router_get` | `router.get` | `router.get(ref r: Router, pattern: string, handlerId: int)` | `vir/web/router.vri` | rename |
| `router_post` | `router.post` | `router.post(ref r: Router, pattern: string, handlerId: int)` | `vir/web/router.vri` | rename |
| `router_put` | `router.put` | `router.put(ref r: Router, pattern: string, handlerId: int)` | `vir/web/router.vri` | rename |
| `router_delete` | `router.delete` | `router.delete(ref r: Router, pattern: string, handlerId: int)` | `vir/web/router.vri` | rename |
| `router_patch` | `router.patch` | `router.patch(ref r: Router, pattern: string, handlerId: int)` | `vir/web/router.vri` | rename |
| `router_match` | `router.match` | `router.match(ref r: Router, method: string, path: string) -> Match` | `vir/web/router.vri` | rename |
| `router_mount` | `router.mount` | `router.mount(ref parent: Router, prefix: string, ref child: Router)` | `vir/web/router.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `router.Request` | `router.Request` | `entity Request` | stable |
| `router.Response` | `router.Response` | `entity Response` | stable |
| `router.Match` | `router.Match` | `entity Match` | stable |
| `router.Router` | `router.Router` | `entity Router` | stable |
| `router.request` | `router.request` | `router.request(method: string, path: string) -> Request` | stable |
| `router.response` | `router.response` | `router.response(status: int, body: string) -> Response` | stable |
| `router.json` | `router.json` | `router.json(status: int, jsonBody: string) -> Response` | stable |
| `router.html` | `router.html` | `router.html(status: int, htmlBody: string) -> Response` | stable |
| `router.redirect` | `router.redirect` | `router.redirect(location: string, permanent: bool) -> Response` | stable |
| `router.alloc` | `router.alloc` | `router.alloc() -> Router` | stable |
| `router.add` | `router.add` | `router.add(ref r: Router, method: string, pattern: string, handlerId: int)` | stable |
| `router.get` | `router.get` | `router.get(ref r: Router, pattern: string, handlerId: int)` | stable |
| `router.post` | `router.post` | `router.post(ref r: Router, pattern: string, handlerId: int)` | stable |
| `router.match` | `router.match` | `router.match(ref r: Router, method: string, path: string) -> Match` | stable |
| `router.mount` | `router.mount` | `router.mount(ref parent: Router, prefix: string, ref child: Router)` | stable |

---

<a id="router.Request"></a>
## `router.Request`

<!--
id: router.Request
api: router.Request
-->

```vir
entity Request:
    method: string
    path: string
    headers: Map of (string, string)
    query: Map of (string, string)
    body: string
```

Represents an incoming HTTP request.

---

<a id="router.Response"></a>
## `router.Response`

<!--
id: router.Response
api: router.Response
-->

```vir
entity Response:
    status: int
    headers: Map of (string, string)
    body: string
```

Represents an HTTP response.

---

<a id="router.Match"></a>
## `router.Match`

<!--
id: router.Match
api: router.Match
previous: RouteMatch
-->

```vir
entity Match:
    matched: bool
    handlerId: int
    parameters: Map of (string, string)
```

Route matching result structure.

---

<a id="router.Router"></a>
## `router.Router`

<!--
id: router.Router
api: router.Router
-->

```vir
entity Router:
    routes: Vec of (Route)
```

HTTP route registry and dispatcher.

---

<a id="router.request"></a>
## `router.request`

<!--
id: router.request
api: router.request
previous: request_new
-->

```vir
router.request(method: string, path: string) -> Request
```

Constructs a new `Request` with specified HTTP method and URL path.

---

<a id="router.response"></a>
## `router.response`

<!--
id: router.response
api: router.response
previous: response_new
-->

```vir
router.response(status: int, body: string) -> Response
```

Constructs a new `Response` with integer status code and string body.

---

<a id="router.json"></a>
## `router.json`

<!--
id: router.json
api: router.json
previous: response_json
-->

```vir
router.json(status: int, jsonBody: string) -> Response
```

Constructs an HTTP response with JSON payload and application/json Content-Type.

---

<a id="router.html"></a>
## `router.html`

<!--
id: router.html
api: router.html
previous: response_html
-->

```vir
router.html(status: int, htmlBody: string) -> Response
```

Constructs an HTTP response with HTML payload and text/html Content-Type.

---

<a id="router.redirect"></a>
## `router.redirect`

<!--
id: router.redirect
api: router.redirect
previous: response_redirect
-->

```vir
router.redirect(location: string, permanent: bool) -> Response
```

Constructs an HTTP redirect response (301 Permanent or 302 Found).

---

<a id="router.alloc"></a>
## `router.alloc`

<!--
id: router.alloc
api: router.alloc
previous: router_new
-->

```vir
router.alloc() -> Router
```

Allocates and initializes an empty `Router` with an empty route collection.

---

<a id="router.add"></a>
## `router.add`

<!--
id: router.add
api: router.add
previous: router_add
-->

```vir
router.add(ref r: Router, method: string, pattern: string, handlerId: int)
```

Registers a route matching given HTTP method and pattern with assigned integer `handlerId`.

---

<a id="router.get"></a>
## `router.get`

<!--
id: router.get
api: router.get
previous: router_get
-->

```vir
router.get(ref r: Router, pattern: string, handlerId: int)
```

Shorthand helper to register a GET route.

---

<a id="router.post"></a>
## `router.post`

<!--
id: router.post
api: router.post
previous: router_post
-->

```vir
router.post(ref r: Router, pattern: string, handlerId: int)
```

Shorthand helper to register a POST route.

---

<a id="router.match"></a>
## `router.match`

<!--
id: router.match
api: router.match
previous: router_match
-->

```vir
router.match(ref r: Router, method: string, path: string) -> Match
```

Searches registered routes for a match against the given HTTP method and request URL path. Returns `Match` containing `matched: bool`, `handlerId: int`, and extracted path parameters in `parameters: Map of (string, string)`.

---

<a id="router.mount"></a>
## `router.mount`

<!--
id: router.mount
api: router.mount
previous: router_mount
-->

```vir
router.mount(ref parent: Router, prefix: string, ref child: Router)
```

Mounts all routes from a child `Router` onto a parent `Router` under a specified path prefix (e.g. `/api/v1`).

## Notes

- Segment matching precedence: exact literal segments are evaluated before parametric segments (`:name`), which are evaluated before trailing wildcard segments (`*`).
- Path normalization: leading and trailing slashes are consistently handled during segment splitting and mounting.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_router_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Route matching tests: Exact paths, `:param` extraction, `*` wildcard matching, and sub-router prefix mounting.
- Semantic validation: `./bin/virc stdlib/vir/web/router.vri --check --json` passes with zero diagnostics.

