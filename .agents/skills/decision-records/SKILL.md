---
name: decision-records
description: Record a project's architecture decisions. Use when recording or editing an ADR.
---

# Decision Records

## File structure

ADRs live in `docs/adr/` and use sequential numbering: `0001-slug.md`, `0002-slug.md`, etc. For the next number, take the highest existing one and increment by one.

```
/
├── docs/
│   └── adr/
│       ├── 0001-event-sourced-orders.md
│       └── 0002-postgres-for-write-model.md
└── src/
```

Create `docs/adr/` lazily, when the first ADR is needed.

## Format

Every ADR starts with frontmatter:

- `status`: `proposed`, `accepted`, `deprecated`, or `superseded by ADR-NNNN`
- `title`: a short title of the decision
- `summary`: one sentence: what was decided

The body is 1-3 sentences: the context, what was decided, and why. That's it. An ADR can be a single paragraph. The value is in recording that a decision was made and why, not in filling out sections.

Add these sections only when they add genuine value. Most ADRs won't need them:

- **Considered Options**: only when the rejected alternatives are worth remembering
- **Consequences**: only when non-obvious downstream effects need to be called out

[ADR-FORMAT.md](assets/ADR-FORMAT.md) is an example.

## Listing the ADRs

There is no index file. To list the ADRs, with their status, title and summary, run the `list-adrs.sh` script in this skill's `scripts/` folder. It needs `jq`.

```
scripts/list-adrs.sh [--json] [docs/adr]
```

## Write ADRs sparingly

Write an ADR only when all three are true:

1. **Hard to reverse**: the cost of changing your mind later is meaningful
2. **Surprising without context**: a future reader will look at the code and wonder "why on earth did they do it this way?"
3. **The result of a real trade-off**: there were genuine alternatives and you picked one for specific reasons

If a decision is easy to reverse, skip it: you'll just reverse it. If it's not surprising, nobody will wonder why. If there was no real alternative, there's nothing to record beyond "we did the obvious thing."

### What qualifies

- **Architectural shape.** "We're using a monorepo." "The write model is event-sourced, the read model is projected into Postgres."
- **Integration patterns between contexts.** "Ordering and Billing communicate via domain events, not synchronous HTTP."
- **Technology choices that carry lock-in.** Database, message bus, auth provider, deployment target. Not every library: just the ones that would take a quarter to swap out.
- **Boundary and scope decisions.** "Customer data is owned by the Customer context; other contexts reference it by ID only." The explicit no-s are as valuable as the yes-s.
- **Deliberate deviations from the obvious path.** "We poll the partner API instead of using its webhooks, because its webhooks drop events." Anything where a reasonable reader would assume the opposite. These stop the next engineer from "fixing" something that was deliberate.
- **Constraints not visible in the code.** "We can't use AWS because of compliance requirements." "Response times must be under 200ms because of the partner API contract."
- **Rejected alternatives when the rejection is non-obvious.** If you considered GraphQL and picked REST for subtle reasons, record it; otherwise someone will suggest GraphQL again in six months.
