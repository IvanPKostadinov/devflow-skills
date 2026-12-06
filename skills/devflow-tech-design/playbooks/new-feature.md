# Playbook: new feature

Nothing exists yet. Plan it so it follows the patterns of the closest existing feature, and so users can find it once it's built.

## Investigate

1. **Find the closest existing feature** to copy the pattern from: a similar field, step or component in the same flow, or the same feature in another service or variant. Name it in the Approach, and follow its structure, naming, validation and tests.
2. **Find the entry point:** where users reach the feature (route, navigation, form step), and the feature gate it goes behind.
3. **List the new surfaces:** new contracts, persisted fields, API endpoints, database tables, messages or events, and the external platform API calls they need.
4. **Check platform support,** when the feature depends on an external platform: whether its API supports what the ticket asks for, and its limits (enums, value ranges, account eligibility).

## Questions to ask

When there's more than one reasonable approach, put 2–3 approaches in the step 8 form, each with its tradeoff in one line, and recommend one. Typical choices: reuse and extend an existing component or build a new one, and where validation lives (frontend, a shared validation package, backend).

Also ask when the ticket doesn't say which feature gate to use, or whether to create a new one.

## In the plan

- In the Approach, name the pattern you're following and the approach chosen (decision D<n>).
- Under "Rollout and observability", give the feature gate, who gets it first, and how to tell it works in production.
- Make the last Task, or its last Step, the one that makes the feature reachable (navigation, gate wiring), so earlier Tasks can merge without exposing half a feature.

## Optional documents

Recommend `product-current.md` to describe how to reach the feature once built, `platform-<platform>.md` when the feature depends on an external platform's API, and `code-flow.md` when it spans packages or services.
