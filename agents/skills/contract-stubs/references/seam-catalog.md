# Seam catalog

Use this file when the project's architecture style is new to you, or to check a contract map for missed seams. Each table lists where the seams are and what the contract at each seam holds. The project's own patterns win over this catalog.

## External seams

| Seam | Contract elements |
|---|---|
| HTTP endpoint | Method, path, path and query parameters, request body DTO, response body DTO, status code for each error case, headers that a caller depends on. |
| RPC, GraphQL, gRPC | Operation name, input type, output type, error codes. The schema or `.proto` file, if the project keeps one. |
| MCP tool | Tool name, description, input schema, result shape, error result. |
| CLI command | Command name, arguments, options and their defaults, output format on stdout, messages on stderr, exit codes. |
| Message consumer | Topic or queue, message schema DTO, handler, result for a malformed or duplicate message, acknowledge and retry rule. |
| Message producer or event | Topic, event schema DTO, the condition that publishes it. |
| Scheduled job | Job name, schedule config key, input, result or side effect. |
| Webhook | URL, payload DTO, signature header, expected response. |
| UI component | Props, emitted events or callbacks, view model interface, UI states (loading, empty, error). |
| Library public API | Exported functions, classes, types, and errors. |
| File import or export | File format, columns or schema, encoding. |

## Layer styles

| Style | Inbound seam | Inward seam | Outbound seam |
|---|---|---|---|
| DDD, hexagonal, ports and adapters | Controller, CLI command, or consumer → application use case (command or query DTO, result DTO). | Use case → entity, value object, or domain service methods. | Port interface in domain or application ← adapter in infrastructure (repository, gateway, client). |
| Clean architecture | Controller → use case input port. Use case → output port (presenter). | Use case → entity methods. | Use case → gateway interface ← adapter. |
| MVC (Rails, Laravel, Django, Spring MVC) | Controller → service or model method. | Service → model methods. | Service → repository or client interface. Many MVC apps have no interfaces: add one only at I/O. |
| MVVM (mobile, desktop, frontend) | View ↔ view model: a state object and commands or intents. | View model → use case or model methods. | View model or use case → repository interface ← data source. |
| Frontend feature slices (React, Vue) | Component props and the hook or store API. | Hook → pure functions for the feature logic. | Hook or store → API client interface. |
| Functional core, imperative shell | Shell → pure core functions that take and return data. | Core → core. | Shell owns the I/O functions and passes their results in. |

## Module and bounded context seams

| Pattern | Contract |
|---|---|
| Facade or open host service | An interface that the provider module publishes, with DTOs in the published language. |
| Anti-corruption layer | A port in the consumer module. An adapter in the consumer calls the provider facade and translates the types. |
| Domain or integration event | An event DTO that the publisher owns, a handler in the subscriber, and a subscription in the wiring. |
| Shared kernel | Shared value objects. Change them with care: both sides depend on them. |

Use the pattern that the project already uses between these modules.

## Contract idioms by language

| Language | Port | DTO | Error |
|---|---|---|---|
| PHP | `interface` | `final readonly class` with a promoted constructor | Exception class |
| TypeScript | `interface` or `type` | `type` or `interface` with `readonly` fields, or a class | `Error` subclass, or a discriminated union result |
| Python | `typing.Protocol` or `abc.ABC` | `@dataclass(frozen=True)` | `Exception` subclass |
| Go | `interface`, defined on the consumer side | `struct` | `error` value: sentinel or typed |
| Rust | `trait` | `struct` | `enum` error with `Result` |
| Java, Kotlin | `interface` | `record`, `data class` | Exception, or a sealed result type |
| C# | `interface` | `record` | Exception, or a result type |

If the project uses a different style, use the project's style.
