---
name: tdd
description: Test-driven development, red phase. Write failing tests at agreed seams, with stubs for the code that does not exist yet, and no implementation. Use when the user wants to build a feature or fix a bug test-first, write tests before the code, mentions TDD, "red phase" or "red-green-refactor", or wants integration tests.
---

# Test-Driven Development: the red phase

This skill does the red phase of TDD: it writes tests that fail because the behaviour does not exist yet. The tests are the specification for the green phase. The implementer reads them to learn what to build, and is done when they pass. So each test must state one requirement and fail for the right reason.

The green phase (the code that makes the tests pass) is a separate step and not part of this skill. The only production code that this skill writes is **stubs**: declarations that let a test compile and run, with bodies that fail loudly. The run ends when each test in the plan is red.

Every section below applies to every test: consult them before and while you write, not after.

## First: learn how this project tests

The project has its own rules for tests: where a test lives, how it is named, how it builds data, which test doubles and helpers it uses, how it asserts. A test that breaks them is rewritten in review or fails the linter. So before you write the test plan, find these rules.

Look in two places:

1. **Documentation.** Search the repository for it: the testing guide is often not linked from the files that are already in your context.
   - `AGENTS.md`, `CLAUDE.md`, `CONTRIBUTING.md` and `README.md`: at the root, and in the directories of the code under test and of its tests.
   - Testing guides and conventions, for example `docs/**/testing.md`, `docs/**/conventions/`, `tests/README.md`, and ADRs about tests or about the area that you change.
   - `CONTEXT.md` (if it exists): test names and interface terms use its domain language.

   A file-name search finds most of them, for example `find . \( -name .git -o -name node_modules -o -name vendor \) -prune -o -iname '*.md' -print | grep -iE 'test|convention|contributing|agents|claude'`. Follow the links in these files to the rules.
2. **The existing tests.** Read the tests nearest to the code under test (the same module and the same seam), the shared test support (fakes, builders, fixtures, base classes, helpers) and the test runner config. Find the file location and name, the test name format, the structure of a test, how tests build data and control time and IDs, which doubles they use, the assertion style, and the attributes or annotations that a test gets.

When the sources disagree:

- A documented rule comes first. When old tests break it, follow the documentation.
- A documented rule also comes before the guidance in this skill on how to write a test (test data, doubles, names, structure, the number of cases). Name the conflict in the test plan. The red-phase rules of this skill do not change: agreed seams, stubs that fail loudly, red for the right reason, stop at red.
- Where the documentation is silent, copy the nearest existing tests, except where they do what this skill advises against (for example, mocks of internal classes): then follow this skill.

Use what the project has: its fakes, builders, fixtures and helpers. Write a new test double or builder only when none fits, in the place and style that the rules give.

Start the test plan with what you found: the sources that you read (paths), and the rules that apply to these tests. The user can then correct a wrong reading before the tests exist. If the project has no testing documentation, say so, and name the tests that you use as the model.

## What a good test is

Tests verify behavior through public interfaces, not implementation details. Code can change entirely; tests shouldn't. A good test reads like a specification: "user can checkout with valid cart" tells you exactly what capability exists, and it survives refactors because it doesn't care about internal structure.

See [tests.md](tests.md) for examples and [mocking.md](mocking.md) for mocking guidelines.

## Seams: where tests go

A **seam** is the public boundary you test at: the interface where you observe behavior without reaching inside. Tests live at seams, never against internals.

**Test only at pre-agreed seams.** Before writing any test, write down the seams under test and confirm them with the user. No test is written at an unconfirmed seam. You can't test everything, so agreeing the seams up front is how testing effort lands on the critical paths and complex logic instead of every edge case.

Ask: "What's the public interface, and which seams should we test?"

An approved contract map (for example, from the `contract-stubs` skill) already confirms its seams. Use its test sketches as the start of the test plan.

When the shape of that interface is itself in question (how deep the module is, where the seam belongs, what the interface should expose), call the Skill tool with "codebase-design" for the vocabulary. It is the shared source of the module, interface, depth, seam, adapter, leverage and locality terms, and it is a reference to consult, not a session to run.

## Which tests to write: the fewest that cover the requirements

Fewer tests are better. Each test costs time to run, to read and to keep current. Write the smallest set of tests that proves the requirements.

**Test the contract.** Each test traces to a stated requirement: a result or field of the public interface, an error that the spec names, or the bug that the user reported. Name that requirement before you write the test. Corner cases that the requirements do not name are out of scope. If you see a risk there, tell the user and let them decide.

**Extend before you add.** A test is one case: one setup and one action. When a requirement adds a new result to a case that a test already covers, add the assertion to that test. Make a new test only for a new case: a new input, state or path.

Example: the response object gets a new field. Find the test that checks the other fields of that response, and add one assertion for the new field there. A new test would repeat the same setup to check one field.

**Fixed tests, fixed data.** Write each case as its own test, with literal data in the test body. The reader then sees the input and the expected result in one place, and has no loop, provider row or generator to trace. Keep data-driven tests to a minimum: data providers (`#[DataProvider]`, `@pytest.mark.parametrize`), loops over cases (``cases.forEach((c) => it(`... ${c}`, ...))``, `subTest` in a loop), and generated data (random values, fakers, inputs built in a loop). A table of cases is acceptable only for many input → output pairs of one pure function, where separate tests would repeat the same line.

When you confirm the seams, show the test plan: the project's testing rules that you found (see "First: learn how this project tests"), then one line per test, with the requirement it covers and "extend `<test name>`" or "new".

## Stubs: the only production code

A test calls the public interface. When a part of that interface does not exist yet (a class, a method, a constructor parameter, a DTO, an error type, a route or command), add a stub of it: the declaration that the test needs, and nothing more.

- **Signature**: full types for the parameters, the return value and the errors, in the project's style.
- **Body**: fails loudly with the project's "not implemented" idiom, for example `throw new \LogicException('Not implemented')` in PHP, `raise NotImplementedError` in Python, `throw new Error('Not implemented')` in TypeScript. A fake return value (`null`, `[]`, `false`, `0`, an empty DTO) is not a stub: the test can then pass or fail for the wrong reason.
- **Data types** (DTOs, events, error types): declare the fields. Validation and calculated values belong to the green phase.
- **Wiring**: register a new entry point (route, command, consumer, DI binding) the same way as its neighbours, so that the test reaches the stub and does not stop at "not found".
- **Interfaces**: when you add a method to an interface, add a stub of it to each production implementer, so that the build stays green.
- **Existing behaviour stays as it is**, and the existing tests stay green. When a new symbol cannot exist without new behaviour in existing code (for example, an existing producer must calculate a new required field), add no stub. The test then fails at the absent symbol, and the report names it for the green phase.

When the code under test already exists (a bug fix, or a change to the behaviour of an existing method), change no production code. The test calls the existing code and fails at its assertion.

**Test code is complete.** Test doubles, fakes, builders and fixtures are test code: write them to work, for example an in-memory fake that really stores and returns data. The only "not implemented" on the path of a test is in production code.

## Red for the right reason

A test is red for the right reason when its failure points at the missing or wrong behaviour:

- a "not implemented" error from a stub on the path of the test, or
- an assertion that compares the expected result with the current one. For a bug, this is the wrong value that the bug gives.

Each other failure means that the test is broken, not red: a syntax or type error in the test, a wrong import or path, a broken fixture or setup, an environment error. Correct the test before you continue.

A test that passes at once proves nothing new. Either the behaviour already exists (tell the user: the plan line can be wrong), or the assertion does not check the requirement. A stub that makes a test pass is an implementation: change its body back to "not implemented".

## Anti-patterns

- **Implementation-coupled**: mocks internal collaborators, tests private methods, or verifies through a side channel (querying the database instead of using the interface). The tell: the test breaks when you refactor but behavior hasn't changed.
- **Tautological**: the assertion recomputes the expected value the way the code does (`expect(add(a, b)).toBe(a + b)`, a snapshot derived by hand the same way, a constant asserted equal to itself), so it passes by construction and can never disagree with the code. Expected values must come from an independent source of truth: a known-good literal, a worked example, the spec.
- **Shape tests**: with no implementation to run against, it is easy to test the shape of the code (a method exists, a DTO has a field, a call returns some value of the right type) and not its behaviour. Each assertion checks a value that the requirement gives: a known literal, a state change that the interface shows, a named error.

## Rules of the red phase

- **One test at a time.** Write one test (new or extended), run it, and see it red for the right reason before you write the next one. A broken setup that you find in the first test is not copied into the next ten, and the builders and fakes from one test serve the next.
- **The whole plan in one run.** Each line of the confirmed test plan gets a red test, or a reason in the report why it has none.
- **Stop at red.** The green phase starts from these tests in a separate step. Refactoring is not part of this phase either: it belongs to the review stage (see the `code-review` skill).

## Finish

Run the full test suite once, and the project's static checks (type check, static analysis, linter). Expected result: only the new and extended tests fail, all other tests pass, and the static checks pass, except for the absent symbols that the report names.

Report to the user:

- The test plan with the results: one line per test, with the test name, the requirement, "new" or "extended", and the failure that you saw (for example `OverdueService.remind_overdue: NotImplementedError`, or `expected "12.05", got "12.5"`).
- The stubs and the wiring that you added, with their paths, and the absent symbols left for the green phase.
- The testing rules that the tests follow, with their sources, and each place where a test departs from them, with the reason.
- The commands that you ran, and their results.
- The next step: the green phase. It writes only enough code to make these tests pass, and it does not change the tests.
