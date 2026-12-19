# Reviewing an existing app

Find out what the app must do before you read how it is built. Then check every rule, starting with the code that the rest stands on.

Read this before you review or refactor code that exists. This page is proposed: it comes from one review of one app, and it will change as more reviews use it.

<a id="review-claims"></a>
## What is written is a claim. Read it anyway.

A review compares what the app must do with how it is built. If you learn the first from the second, you compare the code with itself, and it passes.

So treat what is written, in code, in a comment or in a document, as a claim to check and not as a reason for a design. That does not mean you may skip it. A document is still the fastest way to learn what was meant.

<a id="review-facts"></a>
## Before you read the code

1. **List the modules from what the user does.** Write the list before you open a folder, and have a person confirm it. A folder is how someone once split the code. One folder may hold two modules, and one module may be spread over three folders.
2. **Read the sources in this order, for each module:** the API contract and the requirement documents, then the design file, then the running app, then the code. For a module with screens, the design file is required. Note the date you read it. If you brief other readers, name all four sources in the brief.
3. **Check where a source came from before you rank it.** A file named like a recorded reply is one only if it says who recorded it and when. See [test-service-recorded](testing.md#test-service-recorded).
4. **Ask a person only what the four sources do not answer.** Then ask as [the page for agents](agents.md#agent-how) says.
5. **Write the module's words in `CONTEXT.md`** before its first code step. A name fixed before the words are agreed gets fixed again. See [name-domain-words](naming.md#name-domain-words).

Mark each thing you worked out and did not read as inferred.

<a id="review-rules"></a>
## The rule check

6. **Review shared code first, then each feature.** A feature inherits the faults of what it stands on, and cannot fix them.
7. **Fill one row for every rule in the guide.** Mark it holds, broken or does not apply, and give the rule id, the file and the line for each break. Open every page, not the ones you expect to be broken. Take each id from its page and not from memory. File no step until the table is full.
8. **Search the whole app for each break.** If it repeats, it is one step for the whole app, with a lint where a machine can check it: see [flow-lint-over-prose](workflow.md#flow-lint-over-prose). If it does not, it is a step for that feature.
9. **Ask of each break whether the rule is wrong here or was applied badly.** The second is far more common. If you think it is the first, [stop and ask](agents.md#agent-triggers).
10. **Apply the same rules to the documents the code depends on.** Each fact has one home, as in [data-one-owner](data.md#data-one-owner). Each thing has one word, as in [name-domain-words](naming.md#name-domain-words). Nothing dead stays, as in [style-delete-unused](style.md#style-delete-unused), and the current text holds no history.

**Good**

```text
| Rule             | Payments              | Where                         |
|------------------|-----------------------|-------------------------------|
| arch-one-path    | holds                 |                               |
| err-return-result| broken, app-wide (14) | data/repository_base.dart:31  |
| nav-id-in-path   | does not apply        | no route takes an id          |
```

**Bad**

```text
Payments breaks the layering and error handling rules in several places.
```

The bad one cannot be checked, and nobody can tell which rules were never looked at.

<a id="review-steps"></a>
## The steps

11. **Give each step one purpose,** as in [flow-small-prs](workflow.md#flow-small-prs). Its issue holds the facts, the rule ids it fixes, the target design, how to tell it is done, the behaviour that must not change, and the files it touches.
12. **Run steps that share a file one after another,** each from the base branch after the one before it has merged. The list of files in each issue shows the overlap before any work starts. A rename touches many files, so it runs alone.
13. **Pin today's behaviour with tests before a step changes it.** If the behaviour looks like a bug, file it as its own issue. Do not fix it inside a refactor.
14. **Give whoever does a step its issue and the guide, and nothing else.** That keeps the step inside its scope. Whoever reviews a step does not merge it.

<a id="review-after"></a>
## After each module

15. **Run the app and walk the module's screens.** Tests and analysis do not show that the parts fit together. If you cannot run the app, ask a person to.
16. **State the result of a check as [the page for agents](agents.md#agent-claims) says:** who ran it, on which commit, and when.
17. **Write the summary last,** from the facts and the rule table, not from folder names. Keep the counts as you go: steps, pull requests, rebases, and what a person corrected. [Note each correction as a lesson](contribute.md#contribute-note).
