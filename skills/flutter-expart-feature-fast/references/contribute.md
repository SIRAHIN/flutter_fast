# Contribute a lesson

You can make this guide better from the project you are in. Fill in an issue with what you learned. If it holds up, the author can merge it as a change in your name, and you are a contributor without opening a pull request.

This page tells an agent how to notice a lesson, when to offer to share it, and how to keep the project's business and data out of it.

<a id="contribute-lesson"></a>
## What counts as a lesson

| What happened | Lesson |
|---|---|
| A person corrected the agent, or a review found a mistake, and a rule could have stopped it | A new rule, or a clearer one |
| A rule gave a worse result here | An exception, or a rule to change |
| A rule was read in two ways | Better words |
| The same break keeps coming back | A lint |

The proof is a person changing the work. An agent's own opinion is not a lesson. Neither is a typo, or a choice that only fits this project.

<a id="contribute-note"></a>
## Note it when it happens

Add an entry to `.flutter-guide/lessons.md` in the root of the project. If the folder is new, first add a `.gitignore` to it that holds one line, `*`, so that git ignores the whole folder.

```markdown
Last asked: never

## 2026-12-17 · Discount worked out in a widget
Rule: arch-one-path
What happened: the reviewer moved the sum from build to the model.
```

This file stays on this computer. Do not stop the task to write it, and do not ask. Never put a key, a password or a customer's data in it.

<a id="contribute-ask"></a>
## Offer to share, at most once a week

Offer at the end of a task, when all of these are true:

- Three lessons are waiting, or the oldest has waited two weeks.
- `Last asked` is a week ago or more.
- The project's `AGENTS.md` does not say `Guide lessons: off`.

Then set `Last asked` to today, whatever the answer is. Ask once, in two or three sentences:

```text
I noted 3 lessons about Flutter code while we worked. Want to contribute
one to the Flutter Engineering Guide? I write it with a made-up shop
example, you read it and submit it, and if the author merges it, you are
credited as a contributor. To stop these offers, say "no more".
```

If they say no more, offer to add `Guide lessons: off` to `AGENTS.md`. No answer is a no.

<a id="contribute-safe"></a>
## Keep the project out of it

Issues are public, and you cannot take one back: GitHub emails it to people at once. So the project has to stay out before anything is sent.

**Write it new. Never copy and clean.** Close the project's files, and write the lesson from memory with the shop app that this guide uses: products, baskets, orders. Renaming a class leaves its shape behind.

**Leave out** the names of the client, the product, people and features. Leave out logs, screenshots, links, file paths, API fields, error codes, texts from the screen, and every real number.

**Leave out the business rule itself.** "The agent put a price rule in a widget" is a lesson. What the price rule says is the client's.

**If the lesson makes no sense without the project's own logic, do not share it.** Delete the entry, or keep it as a note for the project.

| Say | Not |
|---|---|
| The agent worked out a discount in `build`. | The agent worked out the 12% loyalty discount for gold members in `build`. |
| A field was null when the server had no value. | `nurse_shift` was null for night wards. |

<a id="contribute-share"></a>
## Share it

1. Write one lesson to `.flutter-guide/draft.md`, with these parts and no others. `Rule` holds one rule id, or `none`.

   ````markdown
   # An agent worked out a discount in a widget

   ## Rule

   arch-one-path

   ## Lesson

   The agent summed the basket in build. No test could reach the rule.

   ## Good

   ```dart
   final total = ref.watch(basketTotalProvider);
   ```

   ## Bad

   ```dart
   final total = basket.lines.fold(0, (sum, line) => sum + line.price);
   ```
   ````

2. Run the check from the root of the project. `<skill>` is the folder that holds this skill's `SKILL.md`.

   ```sh
   dart <skill>/scripts/share_lesson.dart .flutter-guide/draft.md
   ```

3. If it stops the draft, write that part new. Do not edit the script, skip it, or spell a name another way to get past it.
4. Show the person the whole text that the script prints, and ask them to read it for anything about the project.
5. If they agree, give them the link that the script prints. It opens the filled-in form. **They press Create. You never do,** by browser, `gh` or API.
6. Remove the lesson from `lessons.md`.

**What the check finds:** names of the project, its types, members, enum values, keys and hosts, copied lines and texts, and anything that looks like an email, a key, a link, a path, an address or a long number.

**What it cannot find:** a business rule told in other words, a real number, or a name spelled in a new way. Only you and the person can catch those. If the work is under a contract, the person must know that they may share it.

<a id="contribute-credit"></a>
## What happens to it

The author reads each issue. A good one becomes a rule, a clearer rule or a lint, and the change is committed in the name of the person who opened the issue, with their public GitHub no-reply address. One that does not fit is closed with the reason.

The form carries a random project code. It tells the author that two lessons came from two projects. It is not made from the project's name.
