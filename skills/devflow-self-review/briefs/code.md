# Code lens brief

Append to [shared.md](shared.md). Finding IDs: C1, C2, …

---

## Your lens: code correctness

Find the important problems in the changed code: correctness bugs, regressions, missing tests for changed behavior, security and data risks, and broken repo rules. Whether the change matches Jira or the plan belongs to another reviewer, as do architecture verdicts.

The ticket files are background, to understand what the code is for. Review the code that exists.

## How to review

1. **Read the whole diff yourself**, and every untracked file, before deciding anything.
2. **Read the directly connected code.** The changed files are the starting point, not the boundary. For each changed function, branch, type, error or lifecycle step, read only what you need to prove its behavior:
   - the callees whose return values, side effects or errors the change depends on;
   - the callers of a changed exported function, component or contract;
   - sibling implementations of the same operation (other services or variants, other steps of the same flow);
   - the consumers of a changed result, persisted field or thrown error, including retry and cleanup paths.

   Stop after one hop, unless that file leads to a concrete failure path. Don't scan the whole repo.
3. **Sibling branches.** When the diff adds or changes a branch in a `switch`, a handler map, a union or a per-type handler, check how the new branch and each sibling handle a missing record, an empty or invalid value, and a missing id or reference. A new branch that behaves differently from its siblings without a reason is a finding.
4. **Inputs.** If the changed file already validates similar values, a new input that skips that validation is a finding.
5. **Failure after a side effect.** For jobs, queues, external API calls and multi-step writes: what happens when an external create succeeds and a later step fails? Does the created id survive, what does a retry do with it, and what cleans it up?
6. **Generated files.** If the diff changes a contract or a migration, the generated output (the files the project rules list, generated clients and types, schema dumps) must be regenerated in the same change, never edited by hand.
7. **Tests.** Every behavior change needs a test that would fail without it, or a stated reason why not. An existing test that was deleted or weakened needs a reason.

## When not to pass

Don't return `pass` if any of these are true:
- a behavior change has no targeted test and no stated reason;
- generated output is missing or hand-edited after a contract or migration change;
- a changed area breaks a rule in the repo's `AGENTS.md` or the project rules;
- a correctness, security, authorization or data-loss risk remains.
