# <KEY>: <Jira title>

| | |
|---|---|
| **Jira** | [<KEY>](<jira_site>/browse/<KEY>) · <Type> · <Status> |
| **Parent** | [<PARENT-KEY>](<jira_site>/browse/<PARENT-KEY>) <title>, or — |
| **Kind** | New feature / Change / Bug <!-- per Task when the Tasks differ --> |
| **Repos** | `web` (`packages/<package>`), `api`, … |
| **Planned** | YYYY-MM-DD · Full <!-- Full | Standard | Brief: see "Choose the length first" in the skill for what each keeps --> |
| **Files** | [ticket-snapshot.md](ticket-snapshot.md) · [decisions.md](decisions.md) · [ticket-review.md](ticket-review.md) · [code-flow.md](code-flow.md) · [platform-<platform>.md](platform-<platform>.md) · [product-current.md](product-current.md) (list only the files that exist) |

## Summary

<2–4 sentences: what changes for the user and why.>

## Root cause

<Bug only; delete for other kinds.>

- **Cause:** <what's wrong, at `repo/path/file.ts` `functionName`>
- **Evidence:** <code path, commit, log line or repro that shows it>
- **Confidence:** <High / Medium / Low>
- **Ruled out:** <other hypotheses and why>
- **Blast radius:** <sibling code with the same flaw, data already affected, or "None">

## Current behavior and what changes

<Change only; delete for other kinds.>

- **Today:** <how it works now, in a few bullets>
- **After:** <how it works after this ticket>
- **Unchanged and must keep working:** <behavior next to the change that could regress>

## Acceptance coverage

| Acceptance criterion | Delivered by | Verified by |
|----------------------|--------------|-------------|
| <criterion from Jira> | T1 S2 | <test name / UI check / test environment> |
| <criterion> (derived) | T2 S1 | <…> |

## Scope

- **In:** <…>
- **Out:** <…>

## Approach

<A few short paragraphs or bullets: where the change lives, which existing pattern it follows, important files (`repo/path/file.ts`, `functionName`), data contracts or persisted fields touched, feature gate.>

## Contracts, database and type sync

<Always fill this in. Write "None" for any part that doesn't apply, so it's clear it was checked.>

### Contract changes

| Contract | Source of truth | Change | Consumers |
|----------|-----------------|--------|-----------|
| <Order response (`OrderResponse`)> | `api/openapi/orders.yml` | <add optional `fieldName`> | <`web` via the generated API client> |

<Kinds of contract: API request/response, shared types, constants/enums, external platform API client models, messages and events, persisted formats. Say whether each change is backwards compatible.>

### Database changes

- **Migrations:** None, or `<repo>/migrations/<name>`: <what it does>
- **Works with the code currently deployed:** <Yes / No, and why>
- **Rollback:** <safe / not safe; not safe needs human confirmation>
- **Data backfill:** <None / what and how>
- **Generated files to commit:** <e.g. a schema dump or generated database types, from the profile's *Database migrations*>

### Type sync commands

<Run in this order, from the profile's *After a contract change* and the repos' `AGENTS.md`. Each command is also written into the Step that needs it.>

1. `api`: <regenerate command, e.g. `pnpm gen:api`> (T1 S2)
2. `web`: <sync command, e.g. `pnpm sync:types`>, with `api` on the Task branch (T1 S3)
3. <release file the sync needs, from the profile's *Release files*>

### Deploy order

- <e.g. merge `api` first, so it accepts the new optional field, then `web`. Or: "Any order, no cross-repo contract change.">

## Rollout and observability

- **Feature gate:** <existing `<gate>` / new `<gate>` / none, and why>
- **Release files:** <from the profile's *Release files*, or "None">
- **Rollout and rollback:** <who gets it first; how to turn it off or revert>
- **How to tell it works in production:** <log line, metric, repro on an account, or "None">

## Tasks

### T1: <KEY>: <Task title>

- **Jira:** [<KEY>](<jira_site>/browse/<KEY>)
- **Branch:** `<KEY>-<slug>` in `web`, `api`
- **Status:** Not started <!-- Not started | In progress | Done | Committed | Split (into T<n>, T<n>) -->
- **Outcome:** <one sentence: what the merged change achieves>
- **Review focus:** <what a reviewer should look at hardest>
- **Depends on:** — <!-- or T<n> (merged) | T<n> (deployed) | D<n> (decision) -->

#### Steps

- [ ] **S1: <what>.** Files: `repo/path/file.ts`. Verify: <type-check / test / test environment / UI check>.
- [ ] **S2: <what>.** Files: `…`. Verify: <…>.
- [ ] **S3: Add and update tests.** <Which spec files, which cases.> Verify: <test command>.

#### Progress notes

_Updated by the task chat after each Step: what was done, files changed, anything left or surprising._

<!-- Repeat "### T<n>" for every Task. -->

## Key decisions

- **D1:** <one-line decision> ([details](decisions.md#d1-short-question))

## Open questions

<Task-level questions only; plan-level questions are answered before handoff. Delete the table when there are none.>

| Question | Blocks | Who can answer | Status |
|----------|--------|----------------|--------|
| <question> | T2 S3 | <user / PM / designer / platform docs> | Open <!-- Open | Answered (D<n>) --> |

## Risks

- <risk, unknown, or "T2 needs more than 6 Steps; split it with devflow-split">

## Starting a task chat

Open a new chat, pick the Task's model in the model picker, and paste its prompt (in Codex, start it with `$devflow-implement` instead of `/devflow-implement`):

- **T1** · Model: <tier> (<its first model>): <reason, e.g. one repo, no contract change>
  ```
  /devflow-implement @<tickets_dir>/<KEY>-<slug>/<KEY>-<slug>-<type>.md T1
  ```
