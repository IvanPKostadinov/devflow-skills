# Code flow: <KEY> <title>

How the relevant part of the product works today, and what this ticket changes in that flow.

## Packages and services involved

| Repo / package | Role in this flow |
|----------------|-------------------|
| `web/packages/<package>` | <e.g. renders the order form, validates fields> |
| `api` | <e.g. stores the order, calls the payment platform> |
| `worker` | <e.g. sends the confirmation once the payment settles> |

## Current flow

<2–4 sentences walking through the flow.>

```mermaid
sequenceDiagram
    participant U as User
    participant FE as web (<package>)
    participant BE as api
    participant WK as worker
    participant EXT as Platform API
    U->>FE: <action>
    FE->>BE: <request>
    BE->>WK: <job / event>
    WK->>EXT: <endpoint>
```

### Key code

<Only the code that explains the flow or that this ticket changes. Use 2–5 excerpts in flow order, each one 15 lines at most.
- Trim the irrelevant parts with `// ...`.
- Mark the lines this ticket changes with a trailing `// ← T<n> S<n>` comment.
- Above each excerpt, give the path, the function or component name, and one sentence on its role and why it matters here.
- Don't paste whole files, imports or types that add nothing.>

**`repo/path/file.ts`: `functionName`.** <Its role in the flow and why it matters for this ticket.>

```ts
export const functionName = (input: Input): Output => {
  // ...
  if (!input.value) {
    throw new Error('Missing value'); // ← T2 S3
  }
  return mapValue(input.value);
};
```

<Other relevant files without an excerpt:>
- `repo/path/other.ts`: `otherFunction`, <role in the flow>

## What changes

<Short bullets: what each package does differently after this ticket.>

```mermaid
flowchart LR
    A["web: <change>"] --> B["api: <change or unchanged>"]
    B --> C["worker: <change>"]
    classDef changed fill:#ffe9a8,stroke:#c79a00
    class A,C changed
```

## Contracts touched

- <Where each changed contract sits in the flow above. The full list, migrations and sync commands are in the plan's "Contracts, database and type sync" section.>

## Steps mapped to the flow

| Step | Where in the flow |
|------|-------------------|
| T1 S1 | <web form field> |
