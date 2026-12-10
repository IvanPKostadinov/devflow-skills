---
name: devflow-self-review
description: Use when the user runs /devflow-self-review or $devflow-self-review with a plan file and a Task id, or devflow-implement offers a review. Runs independent reviewer agents (requirements, code, and helper-skill lenses), writes a report, and implements the findings the user picks.
disable-model-invocation: true
---

# Self-review a Task

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the question format, the decisions log, the git rules and the helper skills used below.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

The input is a plan file and a Task id, e.g. `@<tickets_dir>/PROJ-1234-.../PROJ-1234-...-story.md T2`. When `devflow-implement` sends you here, use its plan and Task, and go back to its commit step when done. If either is missing, ask.

Track progress with this checklist:

```
- [ ] 1. Pin the review target
- [ ] 2. Choose the lenses
- [ ] 3. Run the reviewers in parallel
- [ ] 4. Check and combine the findings
- [ ] 5. Write the review report
- [ ] 6. Ask which improvements to implement
- [ ] 7. Implement the chosen improvements
- [ ] 8. Record the outcome
```

**Rounds:** each pass through steps 1–8 is one round. Run at most 3 rounds per Task. After the third, don't start another one: list the open findings and ask the user how to continue.

## 1. Pin the review target

1. Read the plan, `ticket-snapshot.md` and `decisions.md` from the ticket folder.
2. Fetch the Task's Jira issue now with `getJiraIssue` (`view: "evidence"`), plus its parent Story if it has one. If the Story's description starts with `Roadmap: <ID>`, read the constraints that apply to its milestone from the roadmap document (see "Roadmap document" in the conventions), for the requirements lens; if it can't be read, say so. Note any differences from `ticket-snapshot.md` (changed description, acceptance criteria, status), because the plan was written from that snapshot. If Jira isn't reachable, use `ticket-snapshot.md` and say so. Then rename the chat with the Task's key, as "Chat title" in the conventions describes, with the action `Self-review`.
3. For each repo in the Task, pin exactly what will be reviewed:
   - the base: `git merge-base origin/<default> HEAD`, with the default branch from "Code host" in the conventions;
   - the head: `git rev-parse HEAD`, plus the uncommitted and untracked changes on top of it;
   - the summary: `git diff --stat <base>`, and untracked files from `git status --porcelain`;
   - the tree id, computed as "Checks" in the conventions describes, and the checks the Task's progress notes record as passed at that tree.

   If there are no changes in any repo, say so and stop.

Every reviewer gets this same target and must not change it. If the code changes during the review, start a new round.

## 2. Choose the lenses

| Lens | Runs when | How |
|------|-----------|-----|
| **Requirements**: Jira, plan vs Jira, implementation vs plan | Always | [briefs/shared.md](briefs/shared.md) + [briefs/requirements.md](briefs/requirements.md) |
| **Code**: correctness, regressions, tests, repo rules | Always | [briefs/shared.md](briefs/shared.md) + [briefs/code.md](briefs/code.md) |
| **Design system**: design system components, tokens, icons, accessibility | The diff changes UI files (components, styles) | The helper skill for the `design-system-review` role, in review mode |
| **Architecture**: boundaries, contracts, migrations, async flows, rollout | The plan's contracts or database sections aren't "None", or the diff touches jobs, queues or event streams | The helper skill for the `architecture-review` role |
| **Extra** | A skill resolves for the role | The helper skill for the `extra-code-review` role |

- Resolve the helper-skill lenses as "Helper skills" in the conventions describes. A lens whose role doesn't resolve is skipped and named in the report's coverage.
- In Cursor, if the user asks for it, or the diff is large or risky, also offer a Bugbot review of the same changes (`bugbot` subagent, `Diff: branch changes`, one per repo). Its findings get the ID prefix `B`. Other agents skip this without mentioning it.

## 3. Run the reviewers in parallel

Launch one general subagent per lens, all in the same message so they run in parallel. Run the code lens on the review model and the other lenses at the Balanced tier (see "Models" in the conventions). Without general subagents, run the lenses one after another in this chat, each from its brief only, and say in the report that they weren't independent.

- **Requirements and code:** the prompt is [briefs/shared.md](briefs/shared.md) filled in with the pinned target, the absolute paths of the ticket files and the profile's project rules, followed by the lens brief. For requirements, paste the current Jira text and the differences from step 1, because the subagent may not have Jira access.
- **Helper-skill lenses:** tell the subagent to read the helper skill at its full path and follow it in review mode. Pass it the pinned target table from [briefs/shared.md](briefs/shared.md), the rules for findings, and the return format, so its findings come back in the same shape. Tell it that it must not edit files, commit, push, change a PR, or change Jira or Confluence, even if the helper skill allows it. Finding IDs: `D` for design system, `A` for architecture, `X` for extra.

Don't pass your own opinion of the implementation, and don't share one lens's output with another. The point is independent looks.

## 4. Check and combine the findings

1. **Verify each finding:** open the referenced code or text, and drop the ones that are wrong. Mark the ones you're unsure of `(needs check)`. Don't add findings of your own.
2. **Duplicates:** merge findings only when they describe the same problem at the same place. Keep related findings from different lenses separate, with their lens.
3. **Renumber** the remaining findings F1, F2, … by severity, keeping the lens next to each (`Requirements`, `Code`, `Design system`, `Architecture`, `Extra`, `Bugbot`).
4. **Overall verdict**, from the lens verdicts:
   - `needs redesign` if any lens says so;
   - otherwise `needs improvement` if any lens says so;
   - otherwise `incomplete` if a lens that should have run was skipped, failed or returned `incomplete`;
   - otherwise `pass`.

   An incomplete lens is never a pass. Say what was missing and what would make it checkable.

## 5. Write the review report

Write `<ticket folder>/reviews/T<n>-review.md` using [templates/review.md](templates/review.md): the pinned target, the overall verdict, one row per lens, the requirements sub-verdicts, the findings, the coverage and the Jira differences.

If the file already exists from an earlier review, add a new `## Round <n>` section instead of overwriting it.

## 6. Ask which improvements to implement

Summarize in chat: the overall verdict, the verdict per lens, then the findings grouped by severity, with one line each.

Then ask with the question tool, using multi-select:
- one option per finding: `F1 (Must fix, Code): <short title>`, … Put the Must fix findings first, and mark them `(Recommended)` together;
- `All Must fix and Should fix findings`;
- `None for now`.

If the plan doesn't match Jira, ask a separate question: `Update the plan to match Jira (Recommended)`, `Keep the plan; Jira is out of date`, `Let a research agent investigate first`. Log the answer in `decisions.md` (`during Self-review T<n>`). Never edit Jira from this skill.

If a lens says `needs redesign`, recommend going back to planning for this Task instead of patching it.

## 7. Implement the chosen improvements

For the chosen findings, work the way `devflow-implement` does:
- one finding at a time, following the repo's `AGENTS.md`;
- verify each fix (type-check, lint, relevant tests), following "Checks" in the conventions, and record the result with its tree id in the "Review fixes" note;
- for contract or database changes, run the plan's sync commands.

If `devflow-implement` sent you here and the Task's progress notes say guided mode, don't edit the code yourself: show each fix as blocks and check the user's edits, following [its guided.md](../devflow-implement/guided.md).

Then:
- **Progress notes:** add a "Review fixes" entry to the Task's progress notes: `- YYYY-MM-DD Review round <n>: fixed F1, F3. Files: … Verified: …`.
- **Plan updates:** if the plan was updated to match Jira, change the affected Steps and acceptance criteria. New work that's too large for a quick fix becomes new Steps, unchecked, with a note to the user.
- **Re-review:** if the fixes were substantial and fewer than 3 rounds have run, offer another round. It pins a new target and runs every lens again on the whole change, not only on the fixes.

Don't commit. Committing stays with `devflow-implement` and needs the user's approval.

## 8. Record the outcome

- In the review report, set each finding's status: `Fixed`, `Won't fix (<reason>)` or `Deferred (<where: new Step, follow-up ticket>)`.
- In `decisions.md`, log which findings were chosen and what was decided about the plan versus Jira, with who answered.
- Reply with a short summary, and a link to the review report.
- If `devflow-implement` sent you here, continue with its commit step. Otherwise remind the user that committing goes through `devflow-implement`, or happens by hand.
