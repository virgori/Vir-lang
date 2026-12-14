# Declarations and function interfaces

## Grouped declarations

Canonical multiline form:

```vir
let
    source = loadSource(path)
    tokens = lex(source)

var
    index = 0
    errors = 0

const
    maxErrors = 32
    defaultCapacity = 4096
```

Same-line group members require `;`:

```vir
let width = 80; height = 24
var row = 0; column = 0
```

Indent multiline members for readability, but never treat indentation as
syntax. These layouts are semantically identical:

```vir
var a = 10
    b = 20
    a = 30
    c = 40
```

```vir
var a = 10
b = 20
a = 30
c = 40
```

Within an active group, resolve each bare `name = expression` left-to-right. If
the name is already accessible, the line is assignment; otherwise it declares
a binding with the active `var`/`let`/`const` kind. Assignment errors never
fall back to declaration. A bare outer name is assigned; write an explicit
declaration form to shadow it.

Avoid repetitive adjacent declarations:

```vir
# Avoid
var row = 0
var column = 0
var count = 0

# Prefer
var
    row = 0
    column = 0
    count = 0
```

Do not group bindings solely because their mutability matches. A binding used
much later or created under a narrower control-flow lifetime belongs near that
use.

## Parenthesized signatures

Use for a small interface. Pass-by-value has no `in` prefix.

```vir
func add(left: int, right: int) -> int:
    out left + right
end.

func increment(ref value: int):
    value = value + 1
end.
```

Never place an `in` section inside `()`.

## Parameter-group signatures

Use one keyword per semantic group, not one per parameter:

```vir
func transform:
    in
        source: string
        start: int
        length: int
    ref
        scratch: Buffer
        diagnostics: Diagnostics
    out
        consumed: int
        status: int

    # body
end.
```

Compact aligned form is valid for a short group:

```vir
func writeBuffer:
    ref buffer: Buffer
    in  source: ptr
        length: int

    # body
end.
```

The group ends at the next group keyword or the function body. Empty groups and
orphan members are errors. Prefer the expanded form when comments, long types,
or more than a few members make alignment fragile.

## Calls and initializers

Do not confuse the grammars:

- Entity field initializer: `User(name: "A", age: 30)`.
- Named function argument: `connect(host = name; timeout = 30)`.
- Positional call to block-declared parameters remains positional unless a
  verified named-call form is used.

