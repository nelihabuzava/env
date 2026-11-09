---
name: implement
description: "Implement a piece of work based on a spec or set of tickets."
disable-model-invocation: true
---

Implement the work described by the user in the spec or tickets.

Use subagents for multiple tickets.

Use /tdd where possible, at pre-agreed seams, to write the failing tests (red phase). Then make them pass (green phase): write only enough code to pass them, with no changes to the tests and no speculative features.

Run typechecking regularly, single test files regularly, and the full test suite once at the end.

Once done, use /docblocks on the functions and methods that this work added or changed, so each one that needs a docblock has a correct one.

Then use /cut-fluff on the comments, docblocks, and docs that this work added or changed, so the review sees the final text. Leave text outside your diff as it is.

Then use /code-review to review the work.

Mark tickets as done (change status, mark checklists) when you're done and review done and fixed.
