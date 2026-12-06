# Playbook: change to an existing feature

The feature already works for users. Plan the change so everything the ticket doesn't mention keeps working.

## Investigate

1. **Pin down the current behavior** before designing the change: the entry point, the code path, the data it reads and writes, and what users see. Write it into the "Current behavior and what changes" section of the plan.
2. **Find everything that depends on what changes:**
   - callers of the changed functions and components;
   - consumers of the changed contracts, persisted fields and saved values, including other repos;
   - sibling implementations of the same feature in other services, variants or flows. Say whether the ticket covers them or leaves them out.
3. **Check existing data:** records, saved configurations and drafts created before the change. Will they still load, validate and work? Do they need a migration or a default value?
4. **Decide how the change ships:** behind an existing or new feature gate, or directly. A change to visible behavior usually needs a gate.

## Questions to ask

Ask when the ticket doesn't say:
- whether the sibling services, variants or flows get the same change;
- what happens to existing data and saved configurations;
- whether the change goes behind a feature gate.

## In the plan

- Fill in "Current behavior and what changes": before and after, in a few bullets each.
- List under "Risks" what could regress, and give each one a test or a manual check in a Step.
- The tests Step also covers the unchanged behavior next to the change (existing cases that must keep passing), not only the new cases.

## Optional documents

Recommend `product-current.md`, so the click path and today's behavior are written down before they change. Recommend `code-flow.md` when the change crosses packages or services.
