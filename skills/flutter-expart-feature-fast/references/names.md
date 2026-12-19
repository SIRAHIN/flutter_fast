# Names

Code is read far more than it is written, and it is read by its names.

_Builds on [Information hiding](information-hiding.md)._

<a id="naming-idea"></a>
## The idea

A name should say why a thing exists, what it does and how it is used. If it needs a comment, it has not done that yet. And the words should be the ones the business uses, in talk, in the design and in the code, so nobody has to translate.

<a id="naming-origin"></a>
## Where it comes from

Two books. The *Meaningful Names* chapter of [*Clean Code*](https://www.oreilly.com/library/view/clean-code-a/9780136083238/chapter02.xhtml), 2008, by Tim Ottinger in Robert Martin's book, asks for names that show intent. Eric Evans's *Domain-Driven Design*, 2003, asks for one shared language and calls it the ubiquitous language.

<a id="naming-picture"></a>
## A way to picture it

> A fuse box where one switch is marked "misc". Everyone who comes after has to turn it off to find out.

<a id="naming-stack"></a>
## In your Flutter stack

- **Glossary:** keep the business's words in one file at the root of the repo, `CONTEXT.md`.
- **Layers:** the suffix says where a class belongs.
- **Review:** ask about a name before you ask about the code. A vague name is often the first sign that a class does two jobs.
- **Agents:** an agent picks files by name and copies the names it finds, so one odd name becomes ten.

**Good**

```dart
DeliveryAddressesRepository
DeliveryAddressModel
getDeliveryAddresses()
```

**Bad**

```dart
DeliveryRepository
DeliveryInfoDataModel
DeliveryHelper
```

<a id="naming-rules"></a>
## Do and don't

- [DO name a thing for what it holds, does or returns.](naming.md#name-for-meaning)
- [DO use the business's own words, and one word for each idea.](naming.md#name-domain-words)
- [DO end a class with the suffix for its layer.](naming.md#name-layer-suffix)
- [DO start a repository method with a verb, and use one verb for one act.](naming.md#name-verb-first)
- [DON'T use filler words: `Data`, `Info`, `Manager`, `Helper`, `Util`, `Common`, `Custom`.](naming.md#name-no-filler)

<a id="naming-limit"></a>
## Where it stops

The full rules, with tables for suffixes and verbs, are on [the naming page](naming.md).
