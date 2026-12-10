---
name: domain-modeling
description: Build and sharpen a project's domain model. Use when discussing codebase terminology, or writing or editing a GLOSSARY.md.
---

# Domain Modeling

Actively build and sharpen the project's domain model as you design. This is the active discipline: challenging terms, inventing edge-case scenarios, and writing terms into the glossary the moment they crystallise. (Merely reading `GLOSSARY.md` for vocabulary is not this skill: that's a one-line habit any skill can do. This skill is for when you're changing the model, not just consuming it.)

## Terms

A term can be several words: *Order Line*, *Partial Cancellation* and *Billing Period* are each one term. When you mention a term, write it capitalised and in italics, as here.

## File structure

Most repos have a single context:

```
/
├── GLOSSARY.md
└── src/
```

If the repo has multiple contexts, a `GLOSSARY-MAP.md` points to where each one lives. The repo's AGENTS.md says where the map is; if it doesn't, look for it at the repository root:

```
/
├── GLOSSARY-MAP.md
└── src/
    ├── ordering/
    │   └── GLOSSARY.md
    └── billing/
        └── GLOSSARY.md
```

Read the map to find the contexts, and work in the one the current topic belongs to; if that is unclear, ask your requester.

Create files lazily: only when you have something to write. If no `GLOSSARY.md` exists, ask for help on establishing a domain language for the context. Do not work without a `GLOSSARY.md`.

## Format

A `GLOSSARY.md` names its context, says in one or two sentences what the context is and why it exists, and defines each term under `## Language`. [assets/GLOSSARY-FORMAT.md](assets/GLOSSARY-FORMAT.md) is an example.

- **Be opinionated.** When multiple terms exist for the same concept, pick the best one.
- **Keep definitions tight.** One or two sentences max. Define what it IS, not what it does.
- **Only include terms specific to this project's context.** General programming concepts (timeouts, error types, utility patterns) don't belong even if the project uses them extensively. Before adding a term, ask: is this a concept unique to this context, or a general programming concept? Only the former belongs.
- **Group terms under subheadings** when natural clusters emerge. If all terms belong to a single cohesive area, a flat list is fine.
- **Sort terms alphabetically** within each group.
- **Keep it free of implementation details.** Do not treat `GLOSSARY.md` as a spec, a scratch pad, or a repository for implementation decisions. It is a glossary and nothing else.

A `GLOSSARY-MAP.md` lists the contexts, where each one's glossary lives, and how the contexts relate to each other. [assets/GLOSSARY-MAP-FORMAT.md](assets/GLOSSARY-MAP-FORMAT.md) is an example.

## While you work

### Challenge against the glossary

When an issue, spec or answer uses a term that conflicts with `GLOSSARY.md`, settle it from the glossary or ask your requester: "Issue #12 uses *Cancellation* for X, but the glossary defines it as Y. Which is meant?"

### Sharpen fuzzy language

When a term is vague or overloaded, propose a precise canonical term to your requester: "Issue #12 says *Account*: the *Customer* or the *User*? Those are different things."

### Discuss concrete scenarios

Stress-test domain relationships with specific scenarios that probe edge cases. Where a scenario shows the boundary between two concepts is unclear, ask your requester.

### Cross-reference with code

When an issue or spec says how something works, check whether the code agrees. If it doesn't, report it to your requester: "The code cancels entire *Orders*, but Issue #12 says *Partial Cancellation* is possible. Which is right?"

### Update GLOSSARY.md inline

When a term is resolved, update `GLOSSARY.md` right there. Don't batch these up: capture them as they happen.
