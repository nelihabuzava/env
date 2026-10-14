---
name: cut-fluff
description: Cut fluff from docs, tech designs, specs, READMEs, PR or ticket texts, and code comments, and write the result in ASD-STE100 (Simplified Technical English). Keep the core meaning and every fact; remove filler, repetition, and noise comments. Code logic stays the same. Use when the user asks to trim, condense, shorten, tighten, or de-fluff text ("сократи", "убери воду"), to rewrite text in STE, or says a doc, comment block, or file is too long or wordy.
---

# Cut fluff

Remove the words that carry no meaning. Keep every fact, decision, and instruction. The reader gets the same information in less time.

## Find the core first

Read the whole text before you cut. Then say to yourself, in one to three sentences, what the reader must know or do after reading. This is the **core**.

The core is the tie-breaker for every cut: a line that supports the core stays, a line that does not support it goes. If you cannot state the core, the text has a deeper problem than wordiness. Tell the user; do not guess.

## Fluff in prose

- **Throat-clearing**: "In this document we will describe…", "It is important to note that…", "As mentioned above…".
- **Restatement**: the same point twice, an intro that previews the sections, a summary that repeats them.
- **Padding words**: "basically", "really", "in order to" → "to", "a number of" → the number, "is able to" → "can".
- **Empty praise**: "robust", "seamless", "powerful", "best-in-class" with no fact behind them.
- **Common knowledge**: what any reader of this doc already knows ("Kafka is a distributed event streaming platform").
- **Duplicate examples**: keep one example per point, the one that shows the most.

## Fluff in code

Change only text. The code logic stays exactly the same: the diff touches comments, docblocks, and commented-out code only. Reviewers read code diffs line by line, so keep the comments that stay as they are, unless a comment is wordy. When you shorten a comment, write it in STE.

Remove:

- Comments that repeat the code: `// increment the counter`, `// constructor`, `// return the result`.
- Docblock lines that repeat the signature: `@param string $name The name` when the native type already says `string $name`; a summary line that only repeats the method name.
- Commented-out code. Git keeps the history.
- Banners, section dividers, author and date stamps.

Keep a comment when it:

- explains **why**: a non-obvious decision, a workaround, a bug or ticket reference, a performance or security reason;
- is read by a **tool**: types that native types cannot express (`@param list<string>`, `@return array<int, User>`, `@var`), `@phpstan-*`, `@psalm-*`, `@template`, `@throws`, `@deprecated`, `@internal`, `phpcs:ignore`, `eslint-disable`, `@ts-expect-error`, `noqa`, `type: ignore`;
- is a license or legal notice;
- is a TODO or FIXME that names a ticket or a concrete problem.

Project rules win over this list. Before you cut, check `CLAUDE.md`, `AGENTS.md`, and the linter config. If they require a docblock on each public method, keep the docblock and make it short.

## Design docs: the one-page test

Use this for tech designs, specs, RFCs, ADRs, and proposals.

A design doc is honest when its decision part fits on **one page** (about 500 words): problem, scope, key decisions with reasons, constraints. Reference material (data model tables, schemas, API lists, examples) can follow it, and each piece of it must trace back to a decision on that page.

Fluff often hides a gap. When a section is fluff all the way down ("Errors will be handled in a robust and consistent way" with no mechanism), the doc is missing research, not words. Do not invent the missing content. Replace the fluff with one line that names the gap, for example `**Open question:** what happens when the retry limit is reached?`, and list each gap in your report.

If the decision part still does not fit one page after the cut, say so in the report.

## Write in STE

Write every non-code output in ASD-STE100 (Simplified Technical English): the trimmed text, the comments and docblocks you shorten, the gap markers, and your report to the user. STE gives short and clear text for all readers, also for readers whose first language is not English.

- Write one idea in each sentence. A procedural sentence has a maximum of 20 words, a descriptive sentence a maximum of 25 words. A paragraph has a maximum of 6 sentences.
- Write instructions in the imperative: "Run `make up`." Write one instruction in each sentence. Put a condition before its instruction: "If the build fails, run `make clean`."
- Use the active voice and simple tenses: present, past, future.
- Use one word for one meaning, and the same term for the same thing in all the text. Use simple, common words: "use", not "utilize"; "start", not "commence".
- Use a maximum of 3 nouns in a noun cluster. Break a longer cluster with "of", "for", or a clause.
- Keep the articles and verbs. Fluff is words with no meaning; "the" and "is" carry grammar. Telegram style is shorter to write, but it is harder to read.
- Use a vertical list for steps and for three or more parallel items.
- Keep technical names as they are: code, commands, config keys, and product names.

STE is a standard for English. When the text is in a different language, keep that language and apply the same rules.

## How to work

1. **Read and find the core.** Check project rules for comments and docs.
2. **Cut and reshape.** Delete the fluff, then rewrite what is left in the shortest clear form, in STE. Rewrite sentences, merge paragraphs, and turn prose into lists or tables where the reader scans faster: steps, criteria, and parallel items become a list; items with the same attributes become a table. Merge or remove a section that only repeats another.
   - The meaning stays the same: the same facts, the same scope, the same certainty. Keep a hedge that carries real doubt ("probably caused by the cache change"); remove a hedge that only softens the tone ("I think we should maybe").
   - Keep the original language, domain terms, and file format. Add no new facts; the only new text is gap markers.
   - A file path: edit the file in place. Pasted text: return the trimmed text.
3. **Check.** Compare with the original. Every fact (numbers, names, versions, paths, commands, config keys, links, dates), decision, reason, warning, and edge case is still there. For code: the diff contains only comment and docblock lines; run the linter or a syntax check if it is fast.
4. **Report** in a few lines of STE: size before → after (lines or words), the kinds of fluff you cut, comments you kept that may look like noise, and gaps you found.

There is no target ratio. A dense doc can lose 5%, a padded one 60%. Cut what is fluff, not to reach a number.

## Example

Before:

> In order to get started with the service, it is important to first make sure that you have Docker installed on your machine. Docker is a popular containerization platform. Once Docker is installed, you will be able to run `make up`, which will basically start all of the containers that are needed for the service to work properly.

After:

> Install Docker. Then run `make up` to start all containers.

Before:

> Before you deploy, it is a good idea to make sure that the migrations have been run, because otherwise the app may fail on start. You should also check that the `REDIS_URL` variable is set, and it would be great if you could also clear the cache with `bin/console cache:clear`, as stale cache has caused problems for us in the past.

After:

> Before you deploy:
> - Run the migrations. If you do not run them, the app can fail when it starts.
> - Make sure that the `REDIS_URL` variable has a value.
> - Run `bin/console cache:clear`. An old cache caused failures before.

Before:

```php
/**
 * Gets the user by ID.
 *
 * @param int $id The ID
 * @return User|null The user or null
 */
public function findUser(int $id): ?User
{
    // Look up the user in the repository
    // $user = $this->cache->get($id);
    return $this->users->find($id); // returns null for soft-deleted users, see AT-412
}
```

After:

```php
public function findUser(int $id): ?User
{
    return $this->users->find($id); // returns null for soft-deleted users, see AT-412
}
```
