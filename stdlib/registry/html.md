---
module: html
title: Html
summary: Standalone HTML encoding, strict structural parsing and DOM-style queries.
source:
  - name: html
    path: vir/html/html.vri
  - name: html.dom
    path: vir/html/dom.vri
  - name: html.tree
    path: vir/html/tree.vri
  - name: html.codec
    path: vir/html/codec.vri
  - name: html.entities
    path: vir/html/entities.vri
status: draft
notes: >-
  No HTTP or InterVir dependency. Strict explicit-structure parser; not browser
  recovery or sanitization. WHATWG named-reference snapshot 2026-10-27.
---

# Html

`import html` provides reusable HTML processing in CLI, document tooling and
servers. InterVir owns template contexts and HTTP responses and calls this core.

```vir
import html, HtmlNode from html
import Option from option

func main:
    var document = html.load("<main><h1 class='title'>Vir &amp; HTML</h1></main>")
    case document.querySelector("main > h1.title")
        Option.Some(value):
            var heading: HtmlNode = value as HtmlNode
            print(heading.textContent())
            heading.free()
        Option.None: print("missing")
    end
    document.free()
    out 0
end.
```

When importing selected names, also import `HtmlNode`/`HtmlDocument`/`HtmlNodeList`
for explicit type annotations. `html.load` returns a document directly and panics
on malformed input. `html.parse` returns `Result of (HtmlDocument)` for recoverable
input errors (`ErrorKind.InvalidData`, with byte offset in the message).

## Boundary

Core HTML data has no HTTP, filesystem, template or InterVir dependency.
`escapeText` encodes text; `escapeAttribute` encodes both quotes for **quoted**
attribute values; `escape` is the conservative five-character encoder. These
operations are not JavaScript/CSS/URL encoders or HTML sanitizers. Parsing and
serialization preserve scripts, handlers and URLs; they do not make markup safe.

## Migration map

New code uses `html.*` and document/node methods. The unregistered legacy
`web/template.vri` helper is not re-exported. InterVir's legacy pointer APIs
delegate to this codec; new applications use `template.render`.

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `html.escape` | `html.escape` | `html.escape(text: string) -> string` | draft |
| `html.escapeText` | `html.escapeText` | `html.escapeText(text: string) -> string` | draft |
| `html.escapeAttribute` | `html.escapeAttribute` | `html.escapeAttribute(text: string) -> string` | draft |
| `html.unescape` | `html.unescape` | `html.unescape(text: string) -> string` | draft |
| `html.unescapeAttribute` | `html.unescapeAttribute` | `html.unescapeAttribute(text: string) -> string` | draft |
| `html.load` | `html.load` | `html.load(text: string) -> HtmlDocument` | draft |
| `html.parse` | `html.parse` | `html.parse(text: string) -> Result of (HtmlDocument)` | draft |
| `html.document.querySelector` | `document.querySelector` | `document.querySelector(selector: string) -> Option of (HtmlNode)` | draft |
| `html.document.querySelectorAll` | `document.querySelectorAll` | `document.querySelectorAll(selector: string) -> HtmlNodeList` | draft |
| `html.document.getElementById` | `document.getElementById` | `document.getElementById(id: string) -> Option of (HtmlNode)` | draft |
| `html.document.textContent` | `document.textContent` | `document.textContent() -> string` | draft |
| `html.document.serialize` | `document.serialize` | `document.serialize() -> string` | draft |
| `html.document.free` | `document.free` | `document.free()` | draft |
| `html.node.tagName` | `node.tagName` | `node.tagName() -> string` | draft |
| `html.node.textContent` | `node.textContent` | `node.textContent() -> string` | draft |
| `html.node.innerHTML` | `node.innerHTML` | `node.innerHTML() -> string` | draft |
| `html.node.outerHTML` | `node.outerHTML` | `node.outerHTML() -> string` | draft |
| `html.node.getAttribute` | `node.getAttribute` | `node.getAttribute(name: string) -> Option of (string)` | draft |
| `html.node.hasAttribute` | `node.hasAttribute` | `node.hasAttribute(name: string) -> bool` | draft |
| `html.node.free` | `node.free` | `node.free()` | draft |
| `html.list.length` | `nodes.length` | `nodes.length() -> int` | draft |
| `html.list.item` | `nodes.item` | `nodes.item(index: int) -> Option of (HtmlNode)` | draft |
| `html.list.free` | `nodes.free` | `nodes.free()` | draft |

Indexed operations for advanced callers remain available: html.count, kind,
parent, firstChild, nextSibling, tagName, attribute, byId, firstByTag,
textContent, outerHtml, stringify and free. They take a ref HtmlDocument plus
zero-based node index where applicable. Root is 0; absent relations are -1;
invalid indices panic. Prefer the document/node methods above for applications.

## Parsing contract

The parser accepts UTF-8 structural HTML fragments/documents with **explicit
non-void end tags**. It supports comments, doctype, ASCII-insensitive tag and
attribute names, boolean/unquoted/single/double-quoted attributes, HTML void
elements, raw text (including script/style) and RCDATA (title/textarea).
Duplicate attributes use the first occurrence for lookup. Text/attribute entity
decoding is single-pass; unknown names remain literal. Invalid numeric scalars
map to U+FFFD; HTML's Windows-1252 numeric-reference replacements are applied.

This is a strict structural processor, **not** a complete WHATWG browser tree
builder. It does not insert implied html/head/body, close optional end tags,
run adoption-agency/table foster-parenting repair, integrate SVG/MathML
namespaces, execute scripts or implement CSS/layout. Structurally invalid input,
unterminated comments/quotes and self-closing non-void HTML return Failure.
Comments/doctypes/start-tag spelling is preserved; text entities may canonicalize
on serialization, and closing tag names are lowercased. No script/URL sanitizer
is implied. Input line endings are preserved, rather than browser preprocessing.

## Selector contract

Supported: tag, `*`, `#id`, `.class`, `[attribute]`, `[attribute=value]` (quoted or
simple unquoted values), compounds, descendant whitespace, direct-child `>`,
and comma groups. Results are unique and in document order. Tag/attribute names
are ASCII-insensitive; id/class/attribute values compare case-sensitively.
Supported identifier characters are ASCII letters/digits, `_` and `-`.
Unsupported grammar (pseudo classes, sibling combinators, escapes, additional
attribute operators) panics explicitly, including on an empty document.

## Ownership and performance

The document owns a source copy and growable node records. Node indices remain
stable across growth and belong to one live document. Parsing/traversal are
iterative; no fixed node or nesting ceiling is imposed.

DOM query nodes/lists are **immutable owned snapshots**, not live browser DOM
views. They survive freeing the original document. Returned strings are owned
copies. Release each document, node and list with `free` after use; do not use
them afterward. Repeated free of the same handle is harmless. Snapshots retain
shared immutable backing in O(1); the final owner releases source/tree storage.
Handles are local-thread values: ownership counts are not atomic and must not
be shared concurrently across workers. This is not a live-mutation API. Selectors use iterative
ancestor matching so mixed descendant/child chains do not stop greedily.


---

<a id="html.escape"></a>
## `html.escape`

<!--
id: html.escape
api: html.escape
-->

```vir
html.escape(text: string) -> string
```

Encode &, <, > and both quotes for ordinary text or quoted attributes.

### Parameters

#### `text: string`

UTF-8 input; empty is allowed. This does not encode JavaScript, CSS or URL schemes.

### Returns

`string`: An owned escaped copy.

### Errors

Invalid UTF-8 panics.

### Example

```vir
html.escape("<b>\"Vir\"</b>")
```

---

<a id="html.escapeText"></a>
## `html.escapeText`

<!--
id: html.escapeText
api: html.escapeText
-->

```vir
html.escapeText(text: string) -> string
```

Encode &, < and > in ordinary HTML text; quotes remain literal.

### Parameters

#### `text: string`

UTF-8 text content, including empty input.

### Returns

`string`: An owned escaped text copy.

### Errors

Invalid UTF-8 panics.

### Example

```vir
html.escapeText("a < b")
```

---

<a id="html.escapeAttribute"></a>
## `html.escapeAttribute`

<!--
id: html.escapeAttribute
api: html.escapeAttribute
-->

```vir
html.escapeAttribute(text: string) -> string
```

Encode HTML metacharacters and both quotes for a quoted attribute value.

### Parameters

#### `text: string`

UTF-8 attribute content; caller supplies surrounding quotes.

### Returns

`string`: An owned escaped attribute copy.

### Errors

Invalid UTF-8 panics.

### Example

```vir
html.escapeAttribute("Vir & HTML")
```

---

<a id="html.unescape"></a>
## `html.unescape`

<!--
id: html.unescape
api: html.unescape
-->

```vir
html.unescape(text: string) -> string
```

Decode HTML named/numeric references once using text-context longest matching.

### Parameters

#### `text: string`

UTF-8 text; unknown names remain literal and invalid numeric scalars become U+FFFD.

### Returns

`string`: An owned decoded copy.

### Errors

Invalid UTF-8 panics.

### Example

```vir
html.unescape("&copy; &#x1F600;")
```

---

<a id="html.unescapeAttribute"></a>
## `html.unescapeAttribute`

<!--
id: html.unescapeAttribute
api: html.unescapeAttribute
-->

```vir
html.unescapeAttribute(text: string) -> string
```

Decode references using HTML attribute ambiguity rules.

### Parameters

#### `text: string`

UTF-8 attribute content; semicolon-less references followed by = or alphanumeric text remain literal.

### Returns

`string`: An owned decoded attribute copy.

### Errors

Invalid UTF-8 panics.

### Example

```vir
html.unescapeAttribute("A&amp;B")
```

---

<a id="html.load"></a>
## `html.load`

<!--
id: html.load
api: html.load
-->

```vir
html.load(text: string) -> HtmlDocument
```

Parse strict explicitly closed HTML and return an owned document directly.

### Parameters

#### `text: string`

UTF-8 fragment/document. Empty input creates only a root node.

### Returns

`HtmlDocument`: Owned document; release with document.free().

### Errors

Malformed UTF-8/structure panics; use html.parse for recoverable errors.

### Example

```vir
var document = html.load("<p>Vir</p>")
document.free()
```

---

<a id="html.parse"></a>
## `html.parse`

<!--
id: html.parse
api: html.parse
-->

```vir
html.parse(text: string) -> Result of (HtmlDocument)
```

Recoverable counterpart of load with identical structural parsing.

### Parameters

#### `text: string`

UTF-8 fragment/document; see the strict parsing contract.

### Returns

`Result of (HtmlDocument)`: Success owns a document. Failure contains InvalidData and the reason/byte offset.

### Errors

Malformed UTF-8 or structure returns ErrorKind.InvalidData; no partial document escapes.

### Example

```vir
html.parse("<p>Vir</p>")
```

---

<a id="html.document.querySelector"></a>
## `document.querySelector`

<!--
id: html.document.querySelector
api: document.querySelector
-->

```vir
document.querySelector(selector: string) -> Option of (HtmlNode)
```

Find the first element in document order matching supported CSS grammar.

### Parameters

#### `selector: string`

Nonempty tag/id/class/attribute/compound/child/descendant/group selector.

### Returns

`Option of (HtmlNode)`: Some owns an independent snapshot; None means no match.

### Errors

Unsupported/malformed selector grammar panics explicitly.

### Example

```vir
document.querySelector("main > .card")
```

---

<a id="html.document.querySelectorAll"></a>
## `document.querySelectorAll`

<!--
id: html.document.querySelectorAll
api: document.querySelectorAll
-->

```vir
document.querySelectorAll(selector: string) -> HtmlNodeList
```

Find all matching elements, de-duplicated in document order.

### Parameters

#### `selector: string`

Same grammar as querySelector; unsupported syntax panics.

### Returns

`HtmlNodeList`: Owned list snapshot, including an empty list; release with list.free().

### Errors

Unsupported/malformed selector grammar panics explicitly.

### Example

```vir
var nodes = document.querySelectorAll("a[href]")
nodes.free()
```

---

<a id="html.document.getElementById"></a>
## `document.getElementById`

<!--
id: html.document.getElementById
api: document.getElementById
-->

```vir
document.getElementById(id: string) -> Option of (HtmlNode)
```

Find the first element whose decoded id exactly matches the value.

### Parameters

#### `id: string`

Case-sensitive id, including Unicode or empty values; no CSS escaping is needed.

### Returns

`Option of (HtmlNode)`: Owned node snapshot on a match; otherwise None.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
document.getElementById("content")
```

---

<a id="html.document.textContent"></a>
## `document.textContent`

<!--
id: html.document.textContent
api: document.textContent
-->

```vir
document.textContent() -> string
```

Concatenate descendant text, decoding references outside raw-text elements.

### Parameters

#### `document: HtmlDocument`

Live owned document receiver; comments/doctypes do not contribute text.

### Returns

`string`: Owned text copy; whitespace is preserved.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
document.textContent()
```

---

<a id="html.document.serialize"></a>
## `document.serialize`

<!--
id: html.document.serialize
api: document.serialize
-->

```vir
document.serialize() -> string
```

Serialize the complete document without executing or sanitizing markup.

### Parameters

#### `document: HtmlDocument`

Live document receiver.

### Returns

`string`: Owned markup string; reference spelling may canonicalize.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
document.serialize()
```

---

<a id="html.document.free"></a>
## `document.free`

<!--
id: html.document.free
api: document.free
-->

```vir
document.free()
```

Release the owned input copy and node storage.

### Parameters

#### `document: HtmlDocument`

Owned receiver; do not use it afterward. Repeated free is harmless.

### Returns

`void`: No value. Previously returned snapshots/strings remain valid.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
document.free()
```

---

<a id="html.node.tagName"></a>
## `node.tagName`

<!--
id: html.node.tagName
api: node.tagName
-->

```vir
node.tagName() -> string
```

Read the ASCII-lowercase element name.

### Parameters

#### `node: HtmlNode`

Live owned element snapshot.

### Returns

`string`: Owned tag-name copy.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
node.tagName()
```

---

<a id="html.node.textContent"></a>
## `node.textContent`

<!--
id: html.node.textContent
api: node.textContent
-->

```vir
node.textContent() -> string
```

Read decoded descendant text of the snapshot.

### Parameters

#### `node: HtmlNode`

Live element snapshot; raw script/style text is not entity-decoded.

### Returns

`string`: Owned text copy.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
node.textContent()
```

---

<a id="html.node.innerHTML"></a>
## `node.innerHTML`

<!--
id: html.node.innerHTML
api: node.innerHTML
-->

```vir
node.innerHTML() -> string
```

Serialize child nodes without the selected element's own start/end tags.

### Parameters

#### `node: HtmlNode`

Live element snapshot; void/empty elements produce an empty string.

### Returns

`string`: Owned child-markup copy.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
node.innerHTML()
```

---

<a id="html.node.outerHTML"></a>
## `node.outerHTML`

<!--
id: html.node.outerHTML
api: node.outerHTML
-->

```vir
node.outerHTML() -> string
```

Serialize the selected element and its descendants.

### Parameters

#### `node: HtmlNode`

Live element snapshot; output is not sanitized.

### Returns

`string`: Owned element-markup copy.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
node.outerHTML()
```

---

<a id="html.node.getAttribute"></a>
## `node.getAttribute`

<!--
id: html.node.getAttribute
api: node.getAttribute
-->

```vir
node.getAttribute(name: string) -> Option of (string)
```

Get the first occurrence of an ASCII-insensitive attribute name.

### Parameters

#### `name: string`

Attribute name; values are decoded in attribute context. Boolean attributes have empty values.

### Returns

`Option of (string)`: Some owns a value copy; None distinguishes absence from an empty attribute.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
node.getAttribute("href")
```

---

<a id="html.node.hasAttribute"></a>
## `node.hasAttribute`

<!--
id: html.node.hasAttribute
api: node.hasAttribute
-->

```vir
node.hasAttribute(name: string) -> bool
```

Test attribute presence independently of its value.

### Parameters

#### `name: string`

ASCII-insensitive attribute name.

### Returns

`bool`: True for present attributes, including empty/boolean values.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
node.hasAttribute("disabled")
```

---

<a id="html.node.free"></a>
## `node.free`

<!--
id: html.node.free
api: node.free
-->

```vir
node.free()
```

Release the snapshot's backing reference; final ownership releases source/tree storage.

### Parameters

#### `node: HtmlNode`

Owned snapshot receiver; do not use afterward.

### Returns

`void`: No value. Other documents/lists/nodes remain valid.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
node.free()
```

---

<a id="html.list.length"></a>
## `nodes.length`

<!--
id: html.list.length
api: nodes.length
-->

```vir
nodes.length() -> int
```

Return the number of selected elements.

### Parameters

#### `nodes: HtmlNodeList`

Live owned list snapshot.

### Returns

`int`: Nonnegative item count, zero for no matches.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
nodes.length()
```

---

<a id="html.list.item"></a>
## `nodes.item`

<!--
id: html.list.item
api: nodes.item
-->

```vir
nodes.item(index: int) -> Option of (HtmlNode)
```

Copy an independently owned element snapshot from the list.

### Parameters

#### `index: int`

Zero-based list index. Negative or index >= length returns None.

### Returns

`Option of (HtmlNode)`: Some owns a new snapshot that survives list.free(); otherwise None.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
nodes.item(0)
```

---

<a id="html.list.free"></a>
## `nodes.free`

<!--
id: html.list.free
api: nodes.free
-->

```vir
nodes.free()
```

Release the list's indices and shared document reference.

### Parameters

#### `nodes: HtmlNodeList`

Owned list receiver; do not use afterward.

### Returns

`void`: No value. Previously returned item snapshots remain valid.

### Errors

Using a released receiver is invalid. No additional recoverable error result.

### Example

```vir
nodes.free()
```

## Evidence

STLB-ISS-0044 / STLB-PLN-0012 / STLB-RPT-0012. Inputs, provenance and generation:
[`../html-data/2026-10-27/README.md`](../html-data/2026-10-27/README.md).
Native tests: `bash tests/test_html.sh`; optional `INTERVIR_ROOT` adds real
template integration fixtures. Draft status does not claim untested targets or
full browser parsing conformance.
