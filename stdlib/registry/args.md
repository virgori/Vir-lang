---
module: args
title: Command-Line Argument Parser
summary: Declarative command-line argument parser supporting flags, single options, multi-value options, required parameters, default values, and help text.
source:
  - name: cli.args
    path: vir/cli/args.vri
status: stable
---

# Command-Line Argument Parser

The `cli.args` module provides declarative command-line argument parsing for Vir applications.
It handles flags, valued options (via `--key value` or `--key=value`), multi-value arguments,
positional arguments, default values, and required parameter validation.

## Boundary

| In `args` | Not in `args` |
|---|---|
| Command-line argument parsing and flag definition | Raw process arguments retrieval → [`process`](process.md) |
| Positional and option argument validation | Environment variables lookup → [`env`](env.md) |
| Formatted usage and help generation | Terminal ANSI color formatting → `cli.color` |

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `ArgType` | `args.Type` | `enum Type: Flag = 1, Single = 2, Multi = 3` | `vir/cli/args.vri` | rename |
| `ArgParser` | `args.Parser` | `entity Parser: program, description, version, defs, positional, results, errors` | `vir/cli/args.vri` | rename |
| `argparser_new` | `args.alloc` | `args.alloc(program: string, description: string) -> Parser` | `vir/cli/args.vri` | rename |
| `argparser_version` | `args.version` | `args.version(ref p: Parser, versionString: string)` | `vir/cli/args.vri` | rename |
| `argparser_flag` | `args.flag` | `args.flag(ref p: Parser, shortName: string, longName: string, help: string)` | `vir/cli/args.vri` | rename |
| `argparser_option` | `args.option` | `args.option(ref p: Parser, shortName: string, longName: string, help: string, defaultValue: string)` | `vir/cli/args.vri` | rename |
| `argparser_required`| `args.required` | `args.required(ref p: Parser, shortName: string, longName: string, help: string)` | `vir/cli/args.vri` | rename |
| `argparser_add` | `args.add` | `args.add(ref p: Parser, shortName: string, longName: string, help: string, argumentType: int, required: bool, defaultValue: string)` | `vir/cli/args.vri` | rename |
| `argparser_parse` | `args.parse` | `args.parse(ref p: Parser) -> bool` | `vir/cli/args.vri` | rename |
| `argparser_parse_slice`| `args.parseSlice` | `args.parseSlice(ref p: Parser, ref argv: Vec) -> bool` | `vir/cli/args.vri` | rename |
| `argparser_has` | `args.has` | `args.has(ref p: Parser, name: string) -> bool` | `vir/cli/args.vri` | rename |
| `argparser_get` | `args.get` | `args.get(ref p: Parser, name: string) -> Option of (string)` | `vir/cli/args.vri` | rename |
| `argparser_get_all` | `args.getAll` | `args.getAll(ref p: Parser, name: string) -> Vec` | `vir/cli/args.vri` | rename |
| `argparser_positional`| `args.positional` | `args.positional(ref p: Parser) -> Vec` | `vir/cli/args.vri` | rename |
| `argparser_errors` | `args.errors` | `args.errors(ref p: Parser) -> Vec` | `vir/cli/args.vri` | rename |
| `argparser_print_help`| `args.printHelp` | `args.printHelp(ref p: Parser)` | `vir/cli/args.vri` | rename |
| `argparser_free` | `args.free` | `args.free(ref p: Parser)` | `vir/cli/args.vri` | rename |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `args.Type` | `args.Type` | `enum ArgType` | stable |
| `args.Parser` | `args.Parser` | `entity ArgParser` | stable |
| `args.alloc` | `args.alloc` | `args.alloc(program: string, description: string) -> ArgParser` | stable |
| `args.version` | `args.version` | `args.version(ref p: ArgParser, version: string)` | stable |
| `args.flag` | `args.flag` | `args.flag(ref p: ArgParser, short: string, long: string, help: string)` | stable |
| `args.option` | `args.option` | `args.option(ref p: ArgParser, short: string, long: string, help: string, defaultValue: string)` | stable |
| `args.required` | `args.required` | `args.required(ref p: ArgParser, short: string, long: string, help: string)` | stable |
| `args.add` | `args.add` | `args.add(ref p: ArgParser, short: string, long: string, help: string, argType: int, required: bool, defaultValue: string)` | stable |
| `args.parse` | `args.parse` | `args.parse(ref p: ArgParser) -> bool` | stable |
| `args.parseSlice` | `args.parseSlice` | `args.parseSlice(ref p: ArgParser, ref argv: Vec) -> bool` | stable |
| `args.has` | `args.has` | `args.has(ref p: ArgParser, name: string) -> bool` | stable |
| `args.get` | `args.get` | `args.get(ref p: ArgParser, name: string) -> Option of (string)` | stable |
| `args.getAll` | `args.getAll` | `args.getAll(ref p: ArgParser, name: string) -> Vec` | stable |
| `args.positional` | `args.positional` | `args.positional(ref p: ArgParser) -> Vec` | stable |
| `args.errors` | `args.errors` | `args.errors(ref p: ArgParser) -> Vec` | stable |
| `args.printHelp` | `args.printHelp` | `args.printHelp(ref p: ArgParser)` | stable |
| `args.free` | `args.free` | `args.free(ref p: ArgParser)` | stable |

## Types

### `ArgType`
```vir
enum ArgType:
    Flag   = 1
    Single = 2
    Multi  = 3
end.
```

### `ArgParser`
```vir
entity ArgParser:
    program:     string,
    description: string,
    version:     string,
    defs:        Vec,
    positional:  Vec,
    results:     Vec,
    errors:      Vec
end.
```

## Functions

### `argparser_new`
```vir
argparser_new(program: string, desc: string) -> ArgParser
```
Creates a new argument parser instance initialized with program name and description.

### `argparser_version`
```vir
argparser_version(ref p: ArgParser, ver: string)
```
Configures the version string printed upon receiving `--version`.

### `argparser_flag`
```vir
argparser_flag(ref p: ArgParser, short: string, long: string, help: string)
```
Registers a boolean switch flag (e.g. `-v`, `--verbose`).

### `argparser_option`
```vir
argparser_option(ref p: ArgParser, short: string, long: string, help: string, default_val: string)
```
Registers a single-value option with an optional default value.

### `argparser_required`
```vir
argparser_required(ref p: ArgParser, short: string, long: string, help: string)
```
Registers a mandatory argument that produces an error if omitted during parsing.

### `argparser_add`
```vir
argparser_add(ref p: ArgParser, short: string, long: string, help: string, atype: int, required: bool, default_val: string)
```
General registration function supporting custom `ArgType` values (such as `ArgType.Multi`).

### `argparser_parse`
```vir
argparser_parse(ref p: ArgParser) -> bool
```
Parses process arguments obtained from the operating system environment. Returns `true` on success.

### `argparser_parse_slice`
```vir
argparser_parse_slice(ref p: ArgParser, ref argv: Vec) -> bool
```
Parses arguments from an in-memory vector of strings. Returns `true` if all validations pass.

### `argparser_has`
```vir
argparser_has(ref p: ArgParser, name: string) -> bool
```
Returns `true` if the option was matched during parsing.

### `argparser_get`
```vir
argparser_get(ref p: ArgParser, name: string) -> Option of (string)
```
Returns `Option.Some(val)` with the option value, or `Option.None` if absent.

### `argparser_get_all`
```vir
argparser_get_all(ref p: ArgParser, name: string) -> Vec
```
Returns a `Vec` containing all occurrences of a multi-value option.

### `argparser_positional`
```vir
argparser_positional(ref p: ArgParser) -> Vec
```
Returns the vector of parsed positional arguments.

### `argparser_errors`
```vir
argparser_errors(ref p: ArgParser) -> Vec
```
Returns the vector of validation error messages encountered during parsing.

### `argparser_print_help`
```vir
argparser_print_help(ref p: ArgParser)
```
Formats and prints program usage and registered options to standard output.

### `argparser_free`
```vir
argparser_free(ref p: ArgParser)
```
Releases all internal dynamically allocated vectors and argument definitions.

## Verification and Tests

- Canonical verification contract: `tests/spec_gap_contract/test_stdlib_cli_args_contract.vri` (100% PASS across `-O0`, `-O1`, `-O2`, `-O3`).
- Argument parsing tests: Flags (`-v`, `--verbose`), single options with `--key=val` and `--key val`, multi-options, required argument enforcement, and positional argument capture.
- Semantic validation: `./bin/virc stdlib/vir/cli/args.vri --check --json` passes with zero diagnostics.

