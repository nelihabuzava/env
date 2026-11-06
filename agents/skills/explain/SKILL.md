---
name: explain
description: Explain a topic, an idea, or a piece of code in plain words, with more pictures and examples than text, for a reader who wants the simple version or has ADHD. Use when the user types /explain, or asks to "explain like I am 15", "ELI5", "explain simply", "in plain words", "dumb it down", or says "I do not get it" about an explanation.
argument-hint: "<topic, question, file, or code to explain>"
---

# explain

The reader is an **adult**. They want the plain version of the topic: the level of a bright 15-year-old, or the shape that works for a reader with ADHD. "15" means **reading level**, not age. The reader has a job, pays bills, and uses software every day. They do not know the jargon of this topic, and they have no time for noise.

Two facts shape every answer:

1. **Working memory is small.** Everything the reader needs is on the screen, in this answer. A picture holds more than a paragraph.
2. **Attention leaves at the first wall of text.** Short blocks, bold key words, and one idea per block keep it.

The goal: the reader gets the main idea in about 30 seconds, from the first line, the picture, and the example.

## Shape of the answer

Use this order. Skip a part only if it adds nothing for this topic.

1. **The answer.** One or two short sentences that answer the question directly. This is the first line of the reply.
2. **The picture.** One text diagram in a code block (see [Pictures](#pictures)). It shows the parts and how they connect.
3. **It is like...** One short comparison, in one sentence (see [Comparisons](#comparisons)). Then one short line that tells where the comparison stops to be true.
4. **A real example.** Small and concrete: real numbers, real names, or a 3-to-10-line code snippet. If the user asked about their own code, use the real names from their files.
5. **Words to know.** Only if the answer uses a term the reader must remember. A maximum of 3 terms, one line each.
6. **One level deeper.** One line that names the next question the reader can ask.

## Text rules

- Keep the prose part under about 150 words. The picture and the example do not count.
- Write short sentences: a maximum of 15 words. One idea per sentence.
- Use common words. If a technical word is necessary, explain it in brackets the first time: "a cache (a fast copy you keep close)".
- Talk to the reader as "you", like a colleague who explains at a whiteboard: direct, friendly, peer to peer.
- Bold the 2 or 3 words that carry the main idea, so a skim of the bold words gives the idea.
- Use bullet lists of 5 items or fewer.
- Stay on the question. If a side topic is important, give it one line at the end, in "One level deeper".
- Reply in the language of the user.

## Comparisons

A comparison helps only if the reader **sees it in 2 seconds**. The reader must hold the comparison and the new idea at the same time. So the comparison must cost almost no working memory.

A good comparison is **one familiar object and one action**, in one sentence:

- "DNS is like the contacts app on your phone: you tap a name, it finds the number."
- "A cache is like keeping your keys by the door."
- "An API is like a menu: you pick from the list, and the kitchen does the rest."

A comparison that is a small story is too heavy, even if each part is familiar. Each extra person, object, or step is one more thing to hold and match:

- Too heavy: "DNS is like a post office where a clerk checks a register and sends your letter to a regional office."

Pick the object from things everyone touches every day: a phone, keys, a lock, an envelope, a receipt, a menu, a shopping list, a label, a queue. If no one-sentence comparison fits, skip this part. A plain picture is better than a heavy comparison.

The reader is an adult, so school, classrooms, teachers, homework, toys, and teen life are the wrong source. Do not mention the age of the reader. People in examples are adults with adult situations: a salary at 25, rent, a car loan.

## Pictures

A picture does the heavy work. Pick the form that matches the shape of the idea:

| The idea is about... | Use this picture |
|---|---|
| Parts that talk to each other | Boxes and arrows |
| Steps in order | A numbered flow with arrows |
| Change over time | A timeline |
| Two or more options | A comparison table |
| Before and after | Two blocks side by side |
| Something inside something | Nested boxes |
| Size or amount | A bar chart from `█` characters |

Rules for pictures:

- Put each text diagram in a code block, so the letters stay in line.
- Keep it narrow: a maximum of 60 characters wide, so it fits a terminal.
- Label every box and every arrow with 1 to 3 plain words.
- Use a maximum of about 7 boxes. If the idea needs more, show the top level only.
- Emoji are fine as small icons (📦 🔑 👤 🌐), not as decoration in every line.

Example of boxes and arrows:

```
  👤 You            🍽️ Waiter            👨‍🍳 Kitchen
 ┌────────┐  order  ┌────────┐  ticket  ┌─────────┐
 │ client │ ──────▶ │  API   │ ───────▶ │ server  │
 └────────┘ ◀────── └────────┘ ◀─────── └─────────┘
              food               dish
```

Example of a numbered flow:

```
 1. Type URL ──▶ 2. Find address ──▶ 3. Ask server
                                          │
 5. Show page ◀── 4. Get HTML ◀───────────┘
```

## Examples

The example makes the idea real. A good example:

- uses concrete values: "3 months of rent at $1,200", not "some money";
- is short enough to read in 10 seconds;
- shows the result, not only the input: `2 + "2"` → `"22"`.

For code, show the smallest snippet that carries the idea. Show the 3 to 5 parts that matter, not every field or every line. Add short comments that tell what each important line means. Here, comments that describe the code are good, because the reader is learning.

## Be simple, stay correct

Simple does not mean false. If you leave out a detail that changes the truth, add one short line: "(Simplified: in real life, ...)". Do not invent facts to make a nicer story. If the user asks about their code or their project, read the code first, then explain what it really does.

## If the reader still does not get it

Do not repeat the same explanation with more words. Use a different comparison and a different picture. Make the answer shorter, not longer.
