---
name: contract-stubs
description: Design a task, a spec, or a ticket list in code before TDD. Write the contracts (DTOs, interfaces, class and method stubs, wiring) at the external, module, and layer seams. Write no implementation and no tests.
disable-model-invocation: true
---

# Contract stubs

Turn a task into **contracts** in code. A contract is the agreement at a seam: names, types, data shapes, errors, and the behaviour that a caller can expect. The result is a skeleton that compiles: DTOs, interfaces, and class stubs. Each method body that has behaviour fails loudly with "not implemented".

The next stage is the red phase of TDD, and it is not part of this skill. The test author uses only your contracts and writes each test as if the code exists. Each test compiles, runs, and fails at a stub. This sets the bar: **no test for the task needs a new type, method, or constructor parameter.** If a test needs one, the contract set is not complete.

Your work is design only:

- Write signatures, data types, doc comments, and wiring.
- Leave all behaviour to the implementer: rules, validation, calculation, I/O, and mapping.
- Write no test files and no test doubles. The test author makes the fakes from your interfaces.

Use the vocabulary of the `codebase-design` skill: module, interface, seam, adapter. Name things with the words of the project's domain glossary.

## The three seam kinds

1. **External seam**: the place where the outside world touches the feature. Examples: an HTTP endpoint, an RPC or GraphQL operation, an MCP tool, a CLI command, a message consumer or producer, a scheduled job, a webhook, the props and events of a UI component, a public library API, a file import or export. A person who checks the feature by hand, or an integration test, uses this seam.
2. **Module seam**: the place where one module or bounded context calls or listens to another. The provider side publishes the contract: a facade, a published interface, or an event in the published language. The caller does not see the internal model of the provider.
3. **Layer seam**: the place where one architectural layer calls another.
   - Inbound: the delivery layer calls an application use case with a command or query DTO, and gets a result DTO.
   - Inward: the use case calls the public methods of the domain model (entities, value objects, domain services) that the behaviour needs.
   - Outbound: the inner layer owns a port interface, and the outer layer has the adapter.

The project's architecture gives the names of the layers and modules: domain/application/infrastructure, MVC, MVVM, clean architecture, feature folders, packages, or services. If the architecture style is new to you, or to check the map for missed seams, read [references/seam-catalog.md](references/seam-catalog.md).

Types that cross a seam are contracts too: DTOs, value objects, entities, domain events, and error types. Tests build them and assert on them, so they must exist.

Internal structure is not a contract. Private methods, helpers inside one layer, and the split of one use case into small classes belong to the implementer.

## Steps

### 1. Read the source

The source is a task text, a list of tasks, a spec, a design doc, or a path or URL to a ticket. Read all of it, with the linked tickets and their comments.

Find each **behaviour** that a test can check: the trigger, the input, the observable result, and each error case that the source names. Give each behaviour a number: B1, B2, and so on. These are the coverage targets.

- If the source only changes old behaviour and adds no contract (for example, a bug fix), tell the user and stop.
- If a behaviour has no observable result, ask the user.

Done when: each behaviour in the source has a number, an input, and an observable result.

### 2. Learn the project

Find these facts in the code and its docs:

- The language. The commands for the build, the type check, the static analysis, the architecture rules, and the tests (see `Makefile`, `package.json`, the CI config, `AGENTS.md`, `CLAUDE.md`).
- The layers, the modules or bounded contexts, and the dependency rules between them.
- The domain glossary (`CONTEXT.md` or similar) and the ADRs for the area.
- The project idioms: interface style, DTO style, error style (exceptions, result types, error values), the "not implemented" idiom, and the doc comment style.

Then find a **reference feature**: an existing feature with the same shape as the new one, for example another endpoint, tool, or consumer. Trace it from the external seam to storage and back. Write down each file, each layer, and each wiring point: route table, DI config, tool registry, command list, consumer map. The new contracts copy its placement, naming, and wiring.

Done when: for each layer that the new feature touches, you can name the target directory and the wiring point, and a real file in the project shows each of them.

### 3. Map the seams

For each behaviour, trace its path: trigger → external seam → application → domain → outbound ports → back to the caller. Mark each seam on the path. For each seam, write down the contract:

- The name, the kind (interface, DTO, class stub, error type, event), and the location.
- The signature in the project's language: parameters, return type, and errors.
- The caller and the implementer.

Reuse before you add. Extend an existing interface, DTO, facade, or error type before you make a new one.

Add a port only for a dependency that a test must replace: I/O, time, random values or IDs, or another module. A class with no such dependency behind it needs no interface. For each new port, plan a production adapter stub and its binding in the wiring.

Done when: each behaviour has a path, and each seam on that path has a contract.

### 4. Check testability

For each behaviour, write a one-line test sketch: the seam, the call, the doubles at the ports, and the assertion. Use only symbols that are in the code or in your map.

Example: `B3 → POST /coupons/{code}/redeem via the router; fake CouponRepository holds an expired coupon → 410, body.code = "COUPON_EXPIRED"`.

If a sketch needs a symbol that does not exist, add it to the map. These gaps are frequent:

- A constructor or factory to build the input, or to put the system in the "given" state.
- An accessor or a DTO field to read the result.
- A named error type for each error case, so that a test can expect it.
- A port for the clock, for random IDs, or for other I/O, so that the result is deterministic.
- A way to see a side effect: a port call that a fake can record, or an event that a test can catch.

Then check the map against these rules. Each rule makes the contracts easy to use, mock, and replace in tests:

- Dependencies come in through the constructor or the parameters. A class does not create its collaborators.
- A port is narrow and specific: one method for each operation, not a generic `execute(query)`.
- The consumer side owns the port. The port uses the consumer's types, not the types of a vendor library.
- A DTO is plain data. A test builds one in one expression.
- A method returns its result. A test does not have to read hidden state.

Done when: each behaviour has a sketch, and each sketch uses only symbols that are in the code or in the map.

### 5. Get approval

Show the contract map to the user, then stop and wait. Use the format in [Contract map format](#contract-map-format).

Change the map when the user gives answers or corrections. Show it again. Continue until the user approves it. Write no code before the approval.

### 6. Write the stubs

Write the approved contracts in the project's language and style, at the locations from step 2.

- **Signatures**: give full types for parameters, return values, and nullability, as far as the language permits. Declare the errors that a method can raise, in the language's form: `@throws`, `Result<T, E>`, an error return value, or the doc comment.
- **Doc comments**: write the contract that the signature cannot show: the behaviour, the preconditions, the error cases, and the side effects. Keep them short.
- **Data types** (DTOs, events, error types, value objects): write them complete as data, with fields, a constructor, and accessors if the language needs them. Leave validation and calculated values to the implementer, and write the rule in the doc comment.
- **Behaviour methods**: the body fails loudly with the project's "not implemented" idiom. If the project has none, use the language default. For example: `throw new \LogicException('Not implemented')` in PHP, `raise NotImplementedError` in Python, `throw new Error('Not implemented')` in TypeScript, `panic("not implemented")` in Go, `todo!()` in Rust.
- **Fail loudly, always.** A fake return value (`null`, `[]`, `false`, `0`, an empty DTO) is not a stub: a test can then pass or fail for the wrong reason.
- **Constructors** of stub classes take the full list of dependencies from the map. Tests construct these classes with doubles, so the constructor is a contract too.
- **Existing interfaces**: when you add a method to an interface, add a stub of it to each class that implements the interface, also to the test doubles. Then the build stays green.
- **Wiring**: register each new entry point and binding the same way as the reference feature: route, tool, command, consumer, event subscription, and the binding of each port to its adapter. An integration test then reaches the stub and fails with "not implemented", not with "not found" or "unknown service".

### 7. Verify

Run the project's checks from step 2: build or compile, type check, static analysis, architecture rules, and linter. Run the existing tests. The stubs must not break them.

- If a check fails on a contract, correct the contract.
- If a check fails only because a body is a stub (for example, an injected dependency that is not used yet), use the project's existing mechanism for this case. If the project has none, tell the user. Keep the dependency in the contract.
- If a check cannot run in this environment, write down which check and why.

Read the new code again. Find fake return values and logic that is more than a data assignment, and replace them with stubs.

Done when: each check is green, or each remaining failure has a reported cause.

### 8. Report

Tell the user:

- The contracts for each seam kind, with the file paths.
- The wiring changes.
- The test sketch table: behaviour → seam → call → assertion. The test author starts from it.
- The assumptions and the open questions.
- The checks that you ran, and their results.
- The next step: TDD at these seams (for example, the `tdd` skill).

## Contract map format

````markdown
## Contract map: <feature>

Source: <task, spec path, or ticket>
Reference feature: <name> (<entry file>)

### Behaviours
- B1: <trigger and input> → <observable result>
- B2: ...

### External seams
#### <Contract name> (<kind>) — `<path>` — B1, B2
```<language>
<signature: the type with its public methods, or the DTO with its fields>
```

### Module seams
<same entry form>

### Layer seams
<same entry form; group the entries by layer pair, for example application → domain>

### Changes to existing contracts
- `<path>`: <method or field that you add>, and the implementers that get a stub

### Wiring
- `<path>`: <registration>

### Test sketches
| Behaviour | Seam | Call | Doubles | Assertion |
|---|---|---|---|---|

### Assumptions and questions
- <each decision that the source does not give>
````
