---
module: validator
title: Validator
summary: Reusable schema validation, error budgeting, deterministic field paths, type coercion, and request binding.
source:
  - name: data.validator
    path: vir/data/validator.vri
status: stable
---

# Validator

The `validator` module provides reusable schema validation with deterministic nested field paths, configurable error budgeting, explicit integer and boolean coercion, and robust HTTP-independent query and form-data request binding.

## Boundary

- **In scope**: Structured error reporting (`ValidationError`), configurable error budget with limit-reached detection (`ValidationContext`), field and indexed array path building (`user.profile.email`, `orders[0].price`), standard validation rules (presence, string length, integer range, email syntax), fail-safe scalar type coercion, and URL-decoded key-value binding for query strings and form posts.
- **Out of scope**: Wire-level HTTP protocol handling, TLS transport, socket operations, database persistence.

## Migration map

| Current symbol | Proposed public | Signature (target) | Implementation source | Action |
|---|---|---|---|---|
| `ValidationError` | `validator.ValidationError` | `entity ValidationError` | `vir/data/validator.vri` | keep |
| `ValidationContext` | `validator.ValidationContext` | `entity ValidationContext` | `vir/data/validator.vri` | keep |
| `FormField` | `validator.FormField` | `entity FormField` | `vir/data/validator.vri` | keep |
| `validatorAlloc` | `validator.alloc` | `validator.alloc(maxErrors: int) -> ValidationContext` | `vir/data/validator.vri` | keep |
| `validatorIsValid` | `validator.isValid` | `validator.isValid(ref ctx: ValidationContext) -> bool` | `vir/data/validator.vri` | keep |
| `validatorErrorCount` | `validator.errorCount` | `validator.errorCount(ref ctx: ValidationContext) -> int` | `vir/data/validator.vri` | keep |
| `validatorTotalErrorsFound` | `validator.totalErrorsFound` | `validator.totalErrorsFound(ref ctx: ValidationContext) -> int` | `vir/data/validator.vri` | keep |
| `validatorIsLimitReached` | `validator.isLimitReached` | `validator.isLimitReached(ref ctx: ValidationContext) -> bool` | `vir/data/validator.vri` | keep |
| `validatorAddError` | `validator.addError` | `validator.addError(ref ctx: ValidationContext, path: string, code: string, message: string)` | `vir/data/validator.vri` | keep |
| `validatorClearErrors` | `validator.clearErrors` | `validator.clearErrors(ref ctx: ValidationContext)` | `vir/data/validator.vri` | keep |
| `validatorBuildFieldPath` | `validator.buildFieldPath` | `validator.buildFieldPath(parentPath: string, fieldName: string) -> string` | `vir/data/validator.vri` | keep |
| `validatorBuildIndexPath` | `validator.buildIndexPath` | `validator.buildIndexPath(arrayPath: string, index: int) -> string` | `vir/data/validator.vri` | keep |
| `validatorCheckRequired` | `validator.checkRequired` | `validator.checkRequired(ref ctx: ValidationContext, path: string, value: string) -> bool` | `vir/data/validator.vri` | keep |
| `validatorCheckLength` | `validator.checkLength` | `validator.checkLength(ref ctx: ValidationContext, path: string, value: string, minLength: int, maxLength: int) -> bool` | `vir/data/validator.vri` | keep |
| `validatorCheckIntegerRange` | `validator.checkIntegerRange` | `validator.checkIntegerRange(ref ctx: ValidationContext, path: string, value: int, minValue: int, maxValue: int) -> bool` | `vir/data/validator.vri` | keep |
| `validatorCheckEmail` | `validator.checkEmail` | `validator.checkEmail(ref ctx: ValidationContext, path: string, value: string) -> bool` | `vir/data/validator.vri` | keep |
| `validatorCoerceInteger` | `validator.coerceInteger` | `validator.coerceInteger(value: string, defaultValue: int) -> int` | `vir/data/validator.vri` | keep |
| `validatorCoerceBoolean` | `validator.coerceBoolean` | `validator.coerceBoolean(value: string, defaultValue: bool) -> bool` | `vir/data/validator.vri` | keep |
| `validatorParseQueryString` | `validator.parseQueryString` | `validator.parseQueryString(queryString: string) -> [FormField]` | `vir/data/validator.vri` | keep |
| `validatorParseFormData` | `validator.parseFormData` | `validator.parseFormData(formData: string) -> [FormField]` | `vir/data/validator.vri` | keep |

## API

| ID | Symbol | Signature | Status |
|---|---|---|---|
| `validator.validation-error` | `validator.ValidationError` | `entity ValidationError` | stable |
| `validator.validation-context` | `validator.ValidationContext` | `entity ValidationContext` | stable |
| `validator.form-field` | `validator.FormField` | `entity FormField` | stable |
| `validator.alloc` | `validator.alloc` | `validator.alloc(maxErrors: int) -> ValidationContext` | stable |
| `validator.is-valid` | `validator.isValid` | `validator.isValid(ref ctx: ValidationContext) -> bool` | stable |
| `validator.error-count` | `validator.errorCount` | `validator.errorCount(ref ctx: ValidationContext) -> int` | stable |
| `validator.total-errors-found` | `validator.totalErrorsFound` | `validator.totalErrorsFound(ref ctx: ValidationContext) -> int` | stable |
| `validator.is-limit-reached` | `validator.isLimitReached` | `validator.isLimitReached(ref ctx: ValidationContext) -> bool` | stable |
| `validator.add-error` | `validator.addError` | `validator.addError(ref ctx: ValidationContext, path: string, code: string, message: string)` | stable |
| `validator.clear-errors` | `validator.clearErrors` | `validator.clearErrors(ref ctx: ValidationContext)` | stable |
| `validator.build-field-path` | `validator.buildFieldPath` | `validator.buildFieldPath(parentPath: string, fieldName: string) -> string` | stable |
| `validator.build-index-path` | `validator.buildIndexPath` | `validator.buildIndexPath(arrayPath: string, index: int) -> string` | stable |
| `validator.check-required` | `validator.checkRequired` | `validator.checkRequired(ref ctx: ValidationContext, path: string, value: string) -> bool` | stable |
| `validator.check-length` | `validator.checkLength` | `validator.checkLength(ref ctx: ValidationContext, path: string, value: string, minLength: int, maxLength: int) -> bool` | stable |
| `validator.check-integer-range` | `validator.checkIntegerRange` | `validator.checkIntegerRange(ref ctx: ValidationContext, path: string, value: int, minValue: int, maxValue: int) -> bool` | stable |
| `validator.check-email` | `validator.checkEmail` | `validator.checkEmail(ref ctx: ValidationContext, path: string, value: string) -> bool` | stable |
| `validator.coerce-integer` | `validator.coerceInteger` | `validator.coerceInteger(value: string, defaultValue: int) -> int` | stable |
| `validator.coerce-boolean` | `validator.coerceBoolean` | `validator.coerceBoolean(value: string, defaultValue: bool) -> bool` | stable |
| `validator.parse-query-string` | `validator.parseQueryString` | `validator.parseQueryString(queryString: string) -> [FormField]` | stable |
| `validator.parse-form-data` | `validator.parseFormData` | `validator.parseFormData(formData: string) -> [FormField]` | stable |

---

### `validator.ValidationError`

Structured validation failure record.

```vir
entity ValidationError:
    path: string
    code: string
    message: string
end.
```

---

### `validator.ValidationContext`

Stateful validation tracking context with bounded error allocation.

```vir
entity ValidationContext:
    errors: [ValidationError]
    maxErrors: int
    totalFound: int
end.
```

---

### `validator.FormField`

Parsed key-value pair from query string or URL-encoded form body.

```vir
entity FormField:
    key: string
    value: string
end.
```

---

### `validator.alloc`

Allocates a new validation context with an optional upper bound on recorded errors (`0` for unlimited).

```vir
func validator.alloc(maxErrors: int) -> ValidationContext
```

---

### `validator.isValid`

Returns `true` if no validation errors have been encountered.

```vir
func validator.isValid(ref ctx: ValidationContext) -> bool
```

---

### `validator.errorCount`

Returns the number of currently retained validation error records.

```vir
func validator.errorCount(ref ctx: ValidationContext) -> int
```

---

### `validator.totalErrorsFound`

Returns the total count of validation errors observed, including those discarded past `maxErrors`.

```vir
func validator.totalErrorsFound(ref ctx: ValidationContext) -> int
```

---

### `validator.isLimitReached`

Returns `true` if observed errors exceeded the configured error budget.

```vir
func validator.isLimitReached(ref ctx: ValidationContext) -> bool
```

---

### `validator.addError`

Appends a new error record if within the error budget, incrementing `totalFound`.

```vir
func validator.addError(ref ctx: ValidationContext, path: string, code: string, message: string)
```

---

### `validator.clearErrors`

Resets the recorded error list and resets `totalFound` to `0`.

```vir
func validator.clearErrors(ref ctx: ValidationContext)
```

---

### `validator.buildFieldPath`

Combines a parent object path with a child field name using dot notation (`user.profile.email`).

```vir
func validator.buildFieldPath(parentPath: string, fieldName: string) -> string
```

---

### `validator.buildIndexPath`

Appends an array index subscript to a base collection path (`orders[0]`).

```vir
func validator.buildIndexPath(arrayPath: string, index: int) -> string
```

---

### `validator.checkRequired`

Validates that a string value is not empty.

```vir
func validator.checkRequired(ref ctx: ValidationContext, path: string, value: string) -> bool
```

---

### `validator.checkLength`

Validates that a string's byte length is within inclusive bounds `[minLength, maxLength]`.

```vir
func validator.checkLength(ref ctx: ValidationContext, path: string, value: string, minLength: int, maxLength: int) -> bool
```

---

### `validator.checkIntegerRange`

Validates that an integer falls within inclusive bounds `[minValue, maxValue]`.

```vir
func validator.checkIntegerRange(ref ctx: ValidationContext, path: string, value: int, minValue: int, maxValue: int) -> bool
```

---

### `validator.checkEmail`

Validates basic email structural compliance (single `@`, non-adjacent dots, valid domain, no whitespace).

```vir
func validator.checkEmail(ref ctx: ValidationContext, path: string, value: string) -> bool
```

---

### `validator.coerceInteger`

Converts a string representation to an integer, returning `defaultValue` upon syntax or conversion failure.

```vir
func validator.coerceInteger(value: string, defaultValue: int) -> int
```

---

### `validator.coerceBoolean`

Converts a string (`"true"`, `"1"`, `"false"`, `"0"`) to a boolean, returning `defaultValue` upon ambiguity.

```vir
func validator.coerceBoolean(value: string, defaultValue: bool) -> bool
```

---

### `validator.parseQueryString`

Parses a percent-encoded query string into an array of `FormField` records.

```vir
func validator.parseQueryString(queryString: string) -> [FormField]
```

---

### `validator.parseFormData`

Parses a URL-encoded form body into an array of `FormField` records.

```vir
func validator.parseFormData(formData: string) -> [FormField]
```
