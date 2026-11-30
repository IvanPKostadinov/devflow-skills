---
name: devflow-split
description: Use when the user runs /devflow-split or $devflow-split, or devflow-plan or devflow-implement offers a split. Splits a Task with too many Steps into Tasks that merge and deploy on their own, then writes their text or, after approval, creates them in Jira.
disable-model-invocation: true
---

# Split a Task into smaller Tasks

First read [conventions.md](../devflow-workflow/conventions.md), in the `devflow-workflow` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the naming, the question format, the decisions log and the Jira rules used below.

If that file doesn't exist, the `devflow-workflow` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-workflow` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

The input is a plan file and a Task id, e.g. `@<tickets_dir>/PROJ-1234-.../PROJ-1234-...-story.md T2`. When another skill sends you here, use the plan and Task from that chat. If either is missing, ask.

Track progress with this checklist:

```
- [ ] 1. Load the context
- [ ] 2. Find the possible splits
- [ ] 3. Choose the split
- [ ] 4. Preview and approve
- [ ] 5. Write the text or create the Jira issues
- [ ] 6. Handle the original Jira issue
- [ ] 7. Update the ticket files
- [ ] 8. Hand off
```

## 1. Load the context

1. Read the plan, `ticket-snapshot.md` and `decisions.md`.
2. Get the Task's Jira issue with `getJiraIssue` (`view: "evidence"`): project, issue type, parent, labels, components, sprint, fix version, assignee, story points, and existing links. Then rename the chat with the Task's key, as "Chat title" in the conventions describes, with the action `Split`.
3. **Check whether work has started:** look for the Task's branch in each repo (local and `origin`), for commits on it, and for an open PR (`gh pr list --head <branch>`). Also check the Task's Status and progress notes.

## 2. Find the possible splits

**The rule above all others:** every new Task must be mergeable and deployable on its own. It compiles, its tests pass, and it's safe in production, usually behind the feature gate.

Ways to split, in order of preference:

| Split by | Use when | Keep together |
|----------|----------|---------------|
| **Feature** | The Task contains several features that can each ship and be reviewed on their own | A contract change several features need goes into the first Task |
| **Backend / frontend** | The Task changes a backend service and the frontend | The frontend Task depends on the backend Task, usually `(deployed)`: record the dependency and the deploy order |
| **Package** | The Task touches 2 or more packages that release independently | Changes that must land together, e.g. a shared type, the sync that copies it into its consumers (the profile's *After a contract change*), then the code using them |

Ways can be combined, for example backend/frontend first, then the frontend part by feature.

Also:
- **Tests stay in each Task.** Never create a "tests" Task. Each new Task ends with its own tests Step, unless tests are already how its Steps are verified.
- **Database migrations or a large contract change** can be their own first Task, since they deploy first anyway.
- **Size:** aim for 2–5 Steps per new Task and usually no more than 4 new Tasks. Don't create one-Step Tasks unless the work is truly separate.
- **Reuse the existing Steps:** move them into the new Tasks and keep their text. Split a Step only when it spans two new Tasks.
- **Don't split by coding phase** (e.g. "types", then "logic", then "UI") when the pieces can't ship on their own.
- **Dependencies** between new Tasks use the types from the conventions: `(merged)` when the code must be merged first, `(deployed)` when it must be in production first. No cycles.
- **Acceptance criteria:** each of the original Task's criteria goes to exactly one new Task. Say which in the preview.

If no split satisfies the rule above, say so, explain why, and recommend keeping the Task as it is.

## 3. Choose the split

If only one way of splitting makes sense, skip this question.

Otherwise ask with the question tool, following the question format in the conventions. Each option names the way of splitting and the resulting Task titles, for example `By backend/frontend: "api: …" and "web: …"`. Include a combined option when it helps, and `Don't split`. Log the answer in `decisions.md` (`during Split T<n>`).

## 4. Preview and approve

Show the proposed split before changing anything:

| New Task | Jira summary | Outcome | Steps (from T<n>) | Acceptance criteria | Repos | Branch | Depends on |
|----------|--------------|---------|-------------------|---------------------|-------|--------|------------|
| T<m> | `<summary>` | <one sentence> | S1, S2 | <which ones> | `api` | `<KEY>-<slug>` once the key exists | — |

Below the table, list the exact Jira changes that approval would make:
- the new issues and their parent, issue type, labels, components, sprint, fix version and assignee (copied from the original);
- the links: original "split to" each new issue, plus "Blocks" between dependent new issues;
- the changes to the original issue (step 6).

**If work has started on the original** (branch, commits or PR), propose keeping the original issue as the first part instead: rename it to the narrower scope and create only the remaining issues. Its branch, PR and history then stay valid.

Then ask in one question form:
1. **The split:** `Approve and create the issues in Jira (Recommended)`, `Approve, but only give me the text`, `Change the split`, `Cancel`. If work has started, add `Approve, keeping the original as the first part`.
2. **Story points**, only if the original has an estimate: `Split the original <n> points across the new issues`, `Re-estimate each new issue now`, `Leave them blank for the team to estimate`.

Log the answers in `decisions.md`. On `Change the split`, ask what to change, then show the preview again.

## 5. Write the text or create the Jira issues

### Text only

1. Write `<ticket folder>/split-T<n>.md` using [templates/split.md](templates/split.md), with one section per new Task, ready to paste into Jira.
2. Show it in chat as well.
3. In the plan, use the placeholders `<NEW-1>`, `<NEW-2>`, … for the keys. Tell the user to paste the real keys in this chat once the issues exist, then fill them into the plan, `ticket-snapshot.md` and the branch names.

### Create in Jira

Jira changes only happen after the approval in step 4, and only the changes listed in its preview. Anything not listed needs a new question first: a different link type, an extra field, or a retry after a failure.

1. **Parent and issue type:**
   - The original has a parent (Story): create the new issues under the same parent with the original's issue type.
   - The original is the Story itself (a single-Task plan): create the new issues as its children. Use `listJiraProjectIssueTypesMetadata` (through `executeRead`) to pick a valid child type, and ask if it's unclear.
   - The original has no parent: create sibling issues without a parent, and rely on the links.
2. **Create the issues one at a time** with `createJiraIssue`:
   - Use the summary and the description from [templates/split.md](templates/split.md).
   - Copy the parent, labels, assignee and sprint (`assignToSprint` with the sprint id). Copy components, fix versions and story points through `additional_fields`.
   - Record each new key as soon as it's returned.
   - If a call fails, stop and report which issues already exist. Before any retry, search for the issue (`searchJiraIssuesUsingJql`, e.g. `parent = <PARENT> AND summary ~ "<summary>"`) so you don't create duplicates. If only the sprint assignment fails, the issue was still created.
3. **Link the issues** with `executeWrite` and the operation `createJiraIssueLink`:
   - From the original to each new issue: `linkType: "Work item split"`, `inwardIssue: <original>`, `outwardIssue: <new>`. This reads "<original> split to <new>".
   - Between dependent new issues: `linkType: "Blocks"`, `inwardIssue: <producer>`, `outwardIssue: <consumer>`.
   - If a link type is missing, check `listJiraIssueLinkTypes` (through `executeRead`), then ask before using `Relates` instead.

## 6. Handle the original Jira issue

Never delete the original issue.

**When the new issues replace the original:**
1. Rename it with `editJiraIssue`: prefix the summary with `[SPLIT] `.
2. Add a comment with `addOrEditJiraIssueComment`: `Split into <NEW-1>, <NEW-2>, … to keep each change independently mergeable. Kept for history; the work continues in the new issues.`
3. Ask:
   - `Close it with a "Won't Do" style status (Recommended)`, so the work isn't counted twice in the sprint;
   - `Leave it open, but clear its story points and move it out of the sprint`;
   - `Leave it as it is`.
4. To close it, list the transitions with `executeRead` and `listJiraIssueTransitions`. Pick the one that ends in a closed status with a "Won't Do" or similar resolution, and run it with `transitionJiraIssue`. If no transition clearly fits, show the user the available ones and ask.

**When the original is kept as the first part:** rename it to its narrower scope (no prefix). Add a comment listing the new issues that took over the rest of the scope. Update its description so it matches the narrower scope.

## 7. Update the ticket files

- **Plan:**
  - Set the original Task's **Status** to `Split` and point to the new Tasks, e.g. "Split into T4, T5 (D7)". When the original is kept as the first part, update its title, Steps and scope instead.
  - Add each new Task as a full Task section with the next free ids (T4, T5, …). Don't renumber existing Tasks: `decisions.md` and the progress notes refer to them.
  - Move the Steps into the new Tasks and renumber them S1, S2, … within each one. Fill in the Jira key, the branch name (from the new key and summary), the repos, the **Outcome**, the **Review focus** and **Depends on** with its type.
  - Update the "Contracts, database and type sync" section (which Task runs each command, deploy order), the "Acceptance coverage" table, the "Open questions" table, "Key decisions", and "Starting a task chat", giving each new Task its recommended model as "Models" in the conventions describes.
- **`ticket-snapshot.md`:** add a "Split (YYYY-MM-DD)" section listing the new issues and what happened to the original.
- **`decisions.md`:** make sure the split and the story point answers are logged, with who answered.

## 8. Hand off

Summarize the new Tasks, the Jira changes made (with links), and the deploy order. End with the prompt for the first new Task that isn't blocked and its recommended model, and a reminder to open it in a new chat.
