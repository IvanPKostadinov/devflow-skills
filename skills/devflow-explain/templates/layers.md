# The three layers

The shape and length of each layer. Each layer builds on the one before and doesn't repeat it. Replace the `<…>` placeholders, and drop a section that doesn't apply with one line: "Not applicable: <why>".

Follow "Writing style for generated documents" in [conventions.md](../../devflow-workflow/conventions.md): reference code as `repo/path/file.ts` with the function or component name, follow its Mermaid rules, and link external sources with the date read. Mark anything you couldn't verify as unverified.

The line counts are guides, not limits. Layer 1 being short matters most: the user chooses whether to read more.

## Layer 1: the short version (about 20 lines)

```markdown
## <Topic>

<One or two sentences: what it is and what it does for the user.>

**What the user does**
- **In the product:** <where it is and what the user does there, in one line>
- **On <platform>:** <what the user sees there as a result, in one line; only when an external platform is involved>

**How the data gets there**

<One flowchart LR of at most 7 nodes: the user, the packages and services in order, and storage or the external platform.>

**Main pattern:** <one line naming the main pattern or design choice, e.g. "the frontend saves a draft order; `api` validates it and a `worker` job charges the payment provider later">

**Proposed change** (<PR link | branch `<name>` | your local changes>): **<On track | Partly off track | Off track | Can't tell>**. <One line: the main reason.>
```

Leave out the "Proposed change" line when there's no unmerged code.

Example diagram (the shape, not a verified flow):

```mermaid
flowchart LR
    User --> FE["web: checkout"]
    FE --> API["api: orders"]
    API --> Worker["worker: charge"]
    Worker --> Ext["Payment provider API"]
    Ext --> Dashboard["Provider dashboard"]
```

For infrastructure topics, "What the user does" is what the developer does and sees, e.g. "pushes a branch; the checks appear on the PR".

## Layer 2: the flows, the key code and the patterns (about 60 to 120 lines)

```markdown
## User experience

**In the product:** <the click path, e.g. the product → Orders → New order → Payment step → Discount section>
- <what the user sees and can do: the options, the defaults, the validation messages, the feature gate if any>

**On <platform>:** <where the same thing appears in the platform's own UI, and what it looks like after the product sends it; only when an external platform is involved>
- <differences from the product worth knowing, e.g. a setting the product hides or fixes>

## Data flow

<Two to four sentences walking through the flow.>

<One sequenceDiagram: the user, each package or service, storage, and any external API.>

| Repo / package | Role in this flow | Boundary it hands off through |
|----------------|-------------------|-------------------------------|
| `web/packages/<package>` | <e.g. renders the field, validates it> | <e.g. the order saved through the `api` REST endpoint> |

## Key code

<2 to 4 excerpts in flow order, at most 15 lines each. Above each: `repo/path/file.ts:line`, the function or component name, and one sentence on its role. Trim the irrelevant parts with `// ...`.>

## Architecture and patterns

- **<Pattern or decision>:** <where it shows up in this flow, and why it was built that way>
```

When there's unmerged code, add:

```markdown
## Proposed change: <On track | Partly off track | Off track | Can't tell>

**Source:** <PR link and head commit | branch `<name>` in `<repo>` | your local changes in `<repo>`>. Not merged, so judged, not followed.

**What it does:** <2 or 3 bullets, hop by hop>

**Where it goes off track**

| Where | What the code does | What the right solution is | Evidence |
|-------|--------------------|----------------------------|----------|
| `repo/path/file.ts:line` | <…> | <…> | <the requirement, merged code or doc it contradicts> |

**What it gets right:** <one or two bullets>

**Open questions:** <concerns you couldn't prove, phrased as questions>
```

The code excerpts in "Key code" come from the merged code. Show unmerged code only inside "Proposed change".

Pick 3 to 5 patterns that this flow actually shows, e.g. a mapper or adapter layer per integration, schema-first contracts with generated types, asynchronous work through jobs or a queue, validation on both the frontend and the backend, feature gates. Say why each was chosen, from the code, the docs or the ADRs. If the reason isn't written down anywhere, say it's inferred.

## Layer 3: the full walk-through (the longest)

There's no fixed length, but every part must earn its place. Use these sections, in order:

```markdown
## Hop by hop

### <n>. <Package or service>: <what happens here>
- **Where:** `repo/path/file.ts`: `functionName`
- **In → out:** <the data's shape coming in and going out>
- **Contract:** <the type, schema or message on the boundary, and where it's defined>
- **Validation and errors:** <what's checked here, and what the user sees when it fails>

<Repeat for every hop, from the user's click to what the platform shows.>

## One value, end to end

<Follow one concrete value through every boundary, with the real field names and shapes from the code. The rows below only illustrate the format:>

| Boundary | Shape |
|----------|-------|
| UI form state | `discount: "10"` |
| API request (`api`) | `{ discountPercent: 10, discountType: "PERCENT" }` |
| Stored row | `orders.discount_percent = 10` |
| What the user sees | <e.g. "10% off" on the order summary> |

## Diagrams

<The ones that help, e.g.:
- a flowchart of how the packages depend on each other (who imports or calls whom, and the shared types);
- a sequenceDiagram of the error path: how a rejection from a downstream service or external API gets back to the user;
- a stateDiagram-v2 when the entity has a lifecycle (draft, in review, publishing, published, failed).>

## Key code, in depth

<More excerpts than Layer 2, at most 15 lines each, covering the hops Layer 2 skipped: the mapping, the validation, the error handling.>

## Architecture and system design

- **Why it's built this way:** <the main decisions and the reasoning behind them>
- **Trade-offs and alternatives:** <what was gained, what it costs, and what else could have been done>
- **Failure modes:** <what happens when a downstream service or external API is down, a contract changes, a retry runs twice>
- **Observability:** <the logs, metrics and alerts that show this flow working in production>
- **Rollout:** <the feature gate, the deploy order across services, backwards compatibility>

## On <platform>

<Only when an external platform is involved.>

- **API:** `<METHOD> /<path>`: <the fields used, allowed values, limits, the API version>
- **In the platform's UI:** <behavior, limits, eligibility>
- **Gotchas:** <differences between the API and the UI, deprecated or allowlisted features>

## Edge cases

- <empty or missing values, other variants of the feature, old saved data, permissions>

## Proposed change, in depth

<Only when there's unmerged code.>
- **The right solution:** <how it should be built: the packages and files, the pattern to copy and where it's used today, the contract changes, the edge cases, the tests>
- **Hop by hop:** <for each hop the change touches: what it does, whether that's right, and why, with the evidence>
- **Missing:** <requirements, edge cases, variants, error handling or tests it doesn't cover>
- **Risks if merged as is:** <what breaks or misleads users, for whom, and how likely>
- **What to change:** <the concrete changes that would bring it on track, most important first>
- **Open questions:** <concerns you couldn't prove>

Differences that are just another valid way of doing the same thing aren't faults; mention them only when the trade-off is worth knowing.

## Glossary

- **<Term>:** <one-line meaning in this context, e.g. a domain term the code uses>

## Sources

- `repo/path/file.ts`, read at `origin/<default>` commit `<sha>`
- <the unmerged code judged: the PR and its head commit, the branch, or local changes>
- [<page title>](<url>), read YYYY-MM-DD
```

## Deeper topics

After Layer 3, list 3 to 5 topics in each group, each with one line on what the user would learn:

```markdown
## Where to go deeper

**In this codebase**
- <topic>: <what it explains>

**Software engineering**
- <topic>: <the pattern or principle, and where this flow uses it>

**<Platform>**
- <topic>: <what it explains about the platform>
```
