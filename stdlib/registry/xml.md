---
module: xml
title: Xml
summary: XXE-safe XML parser, serializer, and DOM AST representation.
source:
  - name: xml
    path: vir/xml.vri
  - name: data.xml
    path: vir/data/xml.vri
status: stable
notes: >-
  Provides XXE-safe XML parsing and serialization with DOM AST (XmlNode, XmlNodeType),
  attribute management, entity encoding/decoding, and strict syntax validation.
---

# Xml

XXE-safe XML parser, serializer, and DOM tree representation for document processing.

```vir
include xml

func main:
    let src = "<root version=\"1.0\"><title>Vir Lang</title></root>"
    var res = xml_parse(src)
    case res
        Result.Success(root_val):
            var root = root_val as XmlNode
            print(root.tag)
            var opt_ver = xml.attr(root, "version")
            var out_xml = xml_stringify(root)
        Result.Failure(err):
            print("Parse failed")
    end
    out 0
end.
```

## Boundary

| In `xml` | Not in `xml` |
|---|---|
| XXE-safe parser (`xml_parse`) rejecting DOCTYPE / ENTITY | DTD validation / external entity resolution (prohibited) |
| In-memory DOM representation (`XmlNode`, `XmlNodeType`) | HTML5 lenient/quirks parser → `net.html` |
| Standard entity escaping/unescaping (`&amp;`, `&lt;`, `&gt;`, `&quot;`, `&apos;`) | XPath / XQuery / XSLT engine |
| XML tree serialization (`xml_stringify`) | Streaming SAX/StAX pull-parser |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `xml.parse` | `xml.parse` | `xml.parse(s: string) -> Result of (XmlNode, ParseError)` | `vir/data/xml.vri` | keep |
| `xml.stringify` | `xml.stringify` | `xml.stringify(ref node: XmlNode) -> string` | `vir/data/xml.vri` | keep |
| `xml.element` | `xml.element` | `xml.element(tag: string) -> XmlNode` | `vir/data/xml.vri` | keep |
| `xml.text` | `xml.text` | `xml.text(s: string) -> XmlNode` | `vir/data/xml.vri` | keep |
| `xml.attr` | `xml.attribute` | `xml.attribute(ref node: XmlNode, key: string) -> Option of (string)` | `vir/data/xml.vri` | rename |
| `xml.setAttr` | `xml.setAttribute` | `xml.setAttribute(ref node: XmlNode, key: string, value: string)` | `vir/data/xml.vri` | rename |
| `xml.child` | `xml.child` | `xml.child(ref node: XmlNode, index: int) -> XmlNode` | `vir/data/xml.vri` | keep |
| `xml.childrenCount` | `xml.childrenCount` | `xml.childrenCount(ref node: XmlNode) -> int` | `vir/data/xml.vri` | keep |
| `xml.addChild` | `xml.addChild` | `xml.addChild(ref node: XmlNode, child: XmlNode)` | `vir/data/xml.vri` | keep |
| `xml_parse` | `xml.parse` | `xml_parse(text: string) -> Result of (XmlNode, ParseError)` | `vir/data/xml.vri` | keep (compat) |
| `xml_stringify` | `xml.stringify` | `xml_stringify(ref node: XmlNode) -> string` | `vir/data/xml.vri` | keep (compat) |
| `XmlNodeType` | `XmlNodeType` | `enum XmlNodeType { Element = 1, Text = 2 }` | `vir/data/xml.vri` | keep |
| `XmlNode` | `XmlNode` | `entity XmlNode` | `vir/data/xml.vri` | keep |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `xml.parse` | `xml.parse` | `xml.parse(text: string) -> Result of (XmlNode, ParseError)` | stable |
| `xml.stringify` | `xml.stringify` | `xml.stringify(ref node: XmlNode) -> string` | stable |
| `xml.element` | `xml.element` | `xml.element(tag: string) -> XmlNode` | stable |
| `xml.text` | `xml.text` | `xml.text(content: string) -> XmlNode` | stable |
| `xml.nodeType` | `xml.nodeType` | `xml.nodeType(ref node: XmlNode) -> int` | stable |
| `xml.tag` | `xml.tag` | `xml.tag(ref node: XmlNode) -> string` | stable |
| `xml.textValue` | `xml.textValue` | `xml.textValue(ref node: XmlNode) -> string` | stable |
| `xml.childrenLength` | `xml.childrenLength` | `xml.childrenLength(ref node: XmlNode) -> int` | stable |
| `xml.childAt` | `xml.childAt` | `xml.childAt(ref node: XmlNode, index: int) -> XmlNode` | stable |
| `xml.addChild` | `xml.addChild` | `xml.addChild(ref parent: XmlNode, child: XmlNode)` | stable |
| `xml.attribute` | `xml.attribute` | `xml.attribute(ref node: XmlNode, key: string) -> Option of (string)` | stable |
| `xml.setAttribute` | `xml.setAttribute` | `xml.setAttribute(ref node: XmlNode, key: string, value: string)` | stable |
| `xml.XmlNodeType` | `xml.XmlNodeType` | `enum XmlNodeType { Element = 1, Text = 2 }` | stable |
| `xml.XmlNode` | `xml.XmlNode` | `entity XmlNode` | stable |

---

<a id="xml.parse"></a>
## `xml.parse`

<!--
id: xml.parse
api: xml.parse
previous: xml_parse
-->

Parses an XML string document into a root `XmlNode` tree. Enforces XXE security: DOCTYPE and ENTITY declarations are rejected.

```vir
func parse(text: string) -> Result of (XmlNode, ParseError)
```

- **Parameters:**
  - `text`: UTF-8 encoded XML document source string.
- **Returns:** `Success(root)` on valid document, or `Failure(ParseError)` on syntax or structural mismatch.
- **Security:** Rejects XXE vectors (`<!DOCTYPE ...>` and `<!ENTITY ...>`).

---

<a id="xml.stringify"></a>
## `xml.stringify`

<!--
id: xml.stringify
api: xml.stringify
previous: xml_stringify
-->

Serializes an `XmlNode` document tree into a canonical XML string with appropriate entity escaping.

```vir
func stringify(ref node: XmlNode) -> string
```

- **Parameters:**
  - `node`: Reference to root or subtree node.
- **Returns:** Serialized XML document string.

---

<a id="xml.element"></a>
## `xml.element`

<!--
id: xml.element
api: xml.element
previous: xml_element_new
-->

Constructs an empty element node with the specified tag name.

```vir
func element(tag: string) -> XmlNode
```

---

<a id="xml.text"></a>
## `xml.text`

<!--
id: xml.text
api: xml.text
previous: xml_text_new
-->

Constructs a text node containing literal character data.

```vir
func text(content: string) -> XmlNode
```

---

<a id="xml.nodeType"></a>
## `xml.nodeType`

<!--
id: xml.nodeType
api: xml.nodeType
previous: xml_get_type
-->

Returns node type discriminator integer.

```vir
func nodeType(ref node: XmlNode) -> int
```

---

<a id="xml.tag"></a>
## `xml.tag`

<!--
id: xml.tag
api: xml.tag
previous: xml_get_tag
-->

Returns element tag name.

```vir
func tag(ref node: XmlNode) -> string
```

---

<a id="xml.textValue"></a>
## `xml.textValue`

<!--
id: xml.textValue
api: xml.textValue
previous: xml_get_text
-->

Returns text node payload string.

```vir
func textValue(ref node: XmlNode) -> string
```

---

<a id="xml.childrenLength"></a>
## `xml.childrenLength`

<!--
id: xml.childrenLength
api: xml.childrenLength
previous: xml_children_len
-->

Returns count of direct child nodes.

```vir
func childrenLength(ref node: XmlNode) -> int
```

---

<a id="xml.childAt"></a>
## `xml.childAt`

<!--
id: xml.childAt
api: xml.childAt
previous: xml_child_at
-->

Returns child node at specified zero-based index.

```vir
func childAt(ref node: XmlNode, index: int) -> XmlNode
```

---

<a id="xml.addChild"></a>
## `xml.addChild`

<!--
id: xml.addChild
api: xml.addChild
previous: xml_add_child
-->

Appends a child node to the parent element node.

```vir
func addChild(ref parent: XmlNode, child: XmlNode)
```

---

<a id="xml.attribute"></a>
## `xml.attribute`

<!--
id: xml.attribute
api: xml.attribute
previous: xml_get_attr
-->

Retrieves an attribute value by key.

```vir
func attribute(ref node: XmlNode, key: string) -> Option of (string)
```

- **Returns:** `Some(value)` if attribute is defined on node, otherwise `None`.

---

<a id="xml.setAttribute"></a>
## `xml.setAttribute`

<!--
id: xml.setAttribute
api: xml.setAttribute
previous: xml_set_attr
-->

Inserts or updates an attribute on the specified node.

```vir
func setAttribute(ref node: XmlNode, key: string, value: string)
```

---

<a id="xml.XmlNodeType"></a>
## `xml.XmlNodeType`

<!--
id: xml.XmlNodeType
api: xml.XmlNodeType
-->

```vir
enum XmlNodeType:
    Element = 1
    Text = 2
```

---

<a id="xml.XmlNode"></a>
## `xml.XmlNode`

<!--
id: xml.XmlNode
api: xml.XmlNode
-->

```vir
entity XmlNode
```

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_xml_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Semantic validation: `./bin/virc stdlib/vir/xml.vri --check --json` passes with zero diagnostics.
- XXE rejection: Tested with DOCTYPE/ENTITY injection and mismatched closing tags.

