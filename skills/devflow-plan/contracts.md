# Contracts, database and type sync

Reference for the plan's "Contracts, database and type sync" section. This file says what to look for; the project's commands come from elsewhere, in this order:

1. the changed repo's `AGENTS.md` (root, and in the changed packages), which wins when sources disagree;
2. the profile's *After a contract change* and *Database migrations* sections;
3. the helper skill for the `contracts-guide` role, when it resolves (see "Helper skills" in the conventions);
4. the repo's README and build scripts (`package.json`, `Makefile` or similar).

If none of them say how a contract is regenerated or synced, ask rather than guess. If a sync needs repos side by side (the profile's *Workspace* layout) and one is missing from `<workspace_root>`, tell the user before planning a sync Step.

## What counts as a contract

Anything another package or service depends on:

- **API request and response schemas:** a service's own OpenAPI, GraphQL or protobuf spec, or the clients generated from another service's spec.
- **Shared types:** types, models or validation schemas that one package exports and others import or copy.
- **Shared constants and enums**, including generated ones.
- **External platform API client models:** the request and response models for a platform the product integrates with.
- **Messages and events:** queue, stream or webhook payloads and their schemas.
- **Persisted formats:** saved documents, configuration or drafts that older and newer code both read.
- **Database schema.**

## Backwards compatibility

Services and frontends usually deploy independently, so a contract change must work with both the old and the new code while the deploys roll out:

- Add new fields as optional, or with a default.
- Deploy the producer before the consumer: the side that starts sending or accepting a field ships first.
- Remove or rename a field only in a later change, after every consumer stopped using it.
- Persisted data written before the change must still load, validate and be used. If it can't, plan a migration or a default.
- A migration must work with the code that's currently deployed, and its rollback must be safe. Get human confirmation for migrations that drop columns, rewrite large tables or can't be rolled back.

## Generated and copied files

- Never edit generated or copied files by hand: change the source, then run the command that regenerates or copies them. The profile's *After a contract change* lists the ones to watch for.
- Commit the regenerated output in the same change as the source, when the repo commits generated files. CI often fails otherwise.
- When a consumer repo holds a copy of the producer's types, the copy is made from the producer's Task branch, so it includes the change.
- Type-check every package that uses the changed types after the sync.

## What to write in the plan

- Each contract that changes: its kind, the file it's defined in, the change, and its consumers.
- Whether each change is backwards compatible, and if not, how the rollout keeps it safe.
- The regenerate and sync commands, in order, each with the Step that runs it.
- The migrations, how they're applied, and the generated files to commit.
- The deploy order across repos, or "Any order, no cross-repo contract change".
