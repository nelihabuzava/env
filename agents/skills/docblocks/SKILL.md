---
name: docblocks
description: Docblocks and doc comments for functions and methods, written as short manual entries (like php.net or MDN) that tell the intent, not the implementation. Use when the user asks to document, comment, or add docblocks, JSDoc, PHPDoc, docstrings, or API docs to code, and when you write new public functions or methods in any language.
---

# Docblocks

Write each docblock as a **manual entry**: the one or two sentences that a language reference shows for a built-in function. The reader learns what the function gives and when to use it, without reading the body.

Two manual entries show the target:

```
isset(mixed $var, mixed ...$vars): bool
Determine if a variable is declared and is different than null.

DateConstructor.now(): number
Returns the number of milliseconds elapsed since midnight, January 1, 1970 Universal Coordinated Time (UTC).
```

Each entry tells the result and the facts that the signature cannot show (the unit, the start point, the null case). Neither entry tells how the function works.

## Scope

- **On request**: document the functions and methods that the user points at (a file, a class, a diff).
- **In new code**: when you write a new public function or method, give it a docblock if it needs one (see the next section).
- **In changed code**: when your change alters the contract of a function or method (the result, a parameter, a side effect, an exception), make its docblock match the new contract. A docblock that your change made false is part of your change.
- **Other existing docblocks stay as they are.** Add docblocks only where none exist. If an existing docblock is wrong or wordy, report it to the user.

## Decide if a function needs a docblock

A docblock earns its place only when it tells the reader a fact that the name and the signature do not tell. Read the name, the parameter names, and the types as a reader without context. If they already tell the full contract, write no docblock.

| Signature | Docblock? | Reason |
|---|---|---|
| `isEmpty(array $lines): bool` | No | The name tells the full contract. |
| `getUserById(users: User[], id: string): User \| undefined` | No | The types tell the structure and the "not found" case. |
| `calculateTotal(array $lines, string $country): int` | Yes | The unit of the result and the structure of `$lines` are not visible. |
| `debounce(fn, wait: number)` | Yes | The unit of `wait` is not visible. |

Private helpers and test methods usually have clear names and need no docblock. Apply the same test to them.

## Write the summary

1. Write one or two sentences. One is the normal case.
2. Start with a verb in the third person: "Returns…", "Determines whether…", "Sends…", "Creates…".
3. Tell the result or the effect that the caller sees. Add the facts that the signature hides: the unit, the time zone, the start point, the order of the result, the behavior for an empty or a missing input, and a side effect such as a write or a sent message.
4. Describe the contract only. The summary stays true if somebody rewrites the body with a different algorithm, library, or storage.

| Weak summary | Manual-entry summary |
|---|---|
| Loops over the lines, multiplies price by quantity, and adds the tax rate from the provider. | Returns the invoice total in cents, with the tax of the given country included. |
| This function is a helper that calls `setTimeout` and clears the previous timer. | Returns a function that calls `fn` only after `wait` milliseconds pass without a new call. |
| Gets the due date. | Returns the date when payment is due, `term` days after the invoice date. |

## Add parameter and return tags only for a reason

Add a `@param`, `@return`, or the equivalent section only for a parameter or a return value that matches one of these three cases. For all other parameters and return values, write no tag. A tag that repeats the signature is noise that the reader must skip.

1. **The language cannot show the precise type.** Example: PHP `array` hides its keys and values, so write `@param array<int, array{unitPrice: int, quantity: int}> $lines`. In TypeScript, `InvoiceLine[]` already shows the structure, so write no tag.
2. **The name and the type do not tell the meaning.** Example: `int $elapsedTime` needs "Milliseconds since the job started." `int $elapsedTimeInMs` needs nothing.
3. **An example value makes the purpose clear.** Example: `string $field` with the description "Dot path to a nested field, for example `address.city`." Or `header: string` with "The value of the HTTP Range header, for example `bytes=0-499`."

If the language has type syntax inside tags (PHPDoc generics, JSDoc in plain JavaScript, Python type hints in the signature), use the precise type syntax first. Add words only when the type still leaves the meaning open.

Other tags (`@throws`, `@template`, `@deprecated`, `Raises:`) follow the same test: add a tag when it tells the caller a fact that the code does not show, or when the project convention or a static analysis tool requires it.

## Use the native format of the language

Use the doc comment format that the language tools read, so that the IDE shows the entry on hover:

| Language | Format |
|---|---|
| PHP | `/** ... */` PHPDoc above the method |
| TypeScript, JavaScript | `/** ... */` TSDoc or JSDoc above the declaration |
| Python | `"""..."""` docstring as the first statement of the function |
| Go | `//` comment above the declaration, starting with the function name |
| Rust | `///` comment above the item |
| Java, Kotlin | `/** ... */` Javadoc or KDoc |
| C# | `/// <summary>...</summary>` |

If the project already has a docblock style (tag order, Google or NumPy docstrings, a line length), follow that style.

## Examples

PHP, where `array` hides the structure and the result has a unit:

```php
/**
 * Returns the invoice total in cents, with the tax of the given country included.
 *
 * @param array<int, array{unitPrice: int, quantity: int}> $lines
 * @param string $country ISO 3166-1 alpha-2 code, for example `DE`.
 */
public function calculateTotal(array $lines, string $country): int

public function isEmpty(array $lines): bool
```

TypeScript, where the types already tell the structure:

```ts
/** Returns a function that calls `fn` only after `wait` milliseconds pass without a new call. */
export function debounce<T extends (...args: never[]) => void>(fn: T, wait: number): T

export function getUserById(users: User[], id: string): User | undefined
```

Python, where an example value tells the accepted format:

```python
def parse_duration(text: str) -> int:
    """Returns the total number of seconds in a duration such as "1h30m" or "45s".

    Raises ValueError if the text is not a valid duration.
    """
```

## Completion criterion

The work is done when every function and method in scope is in one of two states: it has a manual-entry docblock, or its name and signature tell its full contract and it has no docblock. Every tag that you added matches one of the three cases.
