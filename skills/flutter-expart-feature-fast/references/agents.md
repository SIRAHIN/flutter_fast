# For agents

Apply what the rules make clear. Flag the rest, and wait for a person to decide.

Read this before any other page. It applies to every task in a project that uses this guide.

<a id="agent-rule"></a>
## Do what is clear. Flag what is not.

A rule here covers the case it describes. It does not cover a case that only looks like it. When a rule settles the question, follow it and do not ask. When it does not, stop on that part, ask, and wait for a person to decide. Do not pick the likely answer and carry on.

A wrong guess costs more than a question. It gets built on, and the next agent copies it as if it were the rule.

<a id="agent-triggers"></a>
## Stop and ask when

| You are about to | Why a person decides |
|---|---|
| Add a model that overlaps one that exists, or merge two | Only the business knows if they are [the same thing](data.md#data-one-owner) |
| Start a new feature, split one, or move code between a feature and `core` | [The folders](architecture.md#arch-layers) set where everyone looks, and [a move to `core`](architecture.md#arch-core-on-second-use) changes who may depend on it |
| Add a layer, a base class, a mixin, a generic or a package | It [costs every later reader](architecture.md#arch-unneeded-options), and is hard to take out |
| Break a rule, or use an exception the rule does not list | A break that nobody agreed to looks like the new pattern |
| Choose between two rules that disagree, or between a rule and the code around it | One of them is out of date, and you cannot tell which |
| Follow a rule marked proposed where it changes the design | The owner has not settled it |
| Decide how two screens share data, or add to `application_state` | [The answer](layers.md#layers-shared) depends on how the screens are used |
| Guess what the server sends, or what null means | The app will hide the mistake |
| Write a business rule that is not in the task, the design or `CONTEXT.md` | You would be making up policy |
| Name a thing the business has no word for yet, or whose only name is a Figma layer | [Names spread](naming.md#name-domain-words), and [a layer name means nothing](naming.md#name-not-from-figma) |
| Change code outside the task, delete something you did not add, or change a public contract | Someone else may depend on it |

<a id="agent-no-ask"></a>
## Do not ask when

**A rule answers it.** Follow the rule and cite its id.

**The code, the API contract, a document or the design answers it.** Search and read first. A question you could have settled by reading wastes the reader's time. What you read is a claim to check, but it is often the answer.

**It is small and easy to undo,** such as the name of a private variable. Choose, and carry on.

**It was already decided.** Look in `agent/state/decisions.md` if the project has one.

<a id="agent-how"></a>
## How to flag it

Put all your questions in one message, before you write code if you can. Give each one four parts.

**Good**

```text
Question: Is an address in the store list the same thing as a
customer's delivery address?

What I found: AddressModel has 9 fields. The store list fills 4.
data-one-owner does not settle it.

Options:
A. Add StoreLocationModel with 4 fields. Two classes, no nulls.
B. Reuse AddressModel. One class, 5 fields always null here.

I recommend A, because nothing is ever delivered to a store row.

Waiting on this: the stores repository and its model.
Carrying on with: the search field and its tests.
```

**Bad**

```text
I wasn't sure about the model, so I reused AddressModel.
Let me know if you want it changed.
```

The bad one tells you after the work is done. By then other code is built on the choice.

<a id="agent-after"></a>
## While you wait, and after

**Carry on with the parts that do not depend on the answer.** Say which they are.

**No answer is not a yes.** Leave that part undone and say so at the end.

**Write the decision down** in `agent/state/decisions.md`, with the reason and the date, so nobody asks again. If it would settle other cases too, [note it as a lesson](contribute.md#contribute-note).

**When you finish, list** the rules you applied where it was a close call, and anything you left open.

<a id="agent-claims"></a>
## Say who ran a check, on what, and when

State the result of a test, a lint or a build only with who ran it, on which commit, and when. If you did not run it, say who did. If nobody did, say that it is not checked.

Run a single failure once more before you report it. One test that fails once may be a test that depends on timing. Say which it is.

**Good**

```text
I ran the full check on 3f9c2e1 at 14:10. One test failed:
cart_total_test. It passed on a second run, so it may depend on timing.
```

**Bad**

```text
The checks fail on main.
```
