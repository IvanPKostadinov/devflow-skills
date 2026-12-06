---
name: devflow-backlog
description: Use when the user runs /devflow-backlog or $devflow-backlog with a milestone ID, Epic or Story key, "sync" or a bug report. Turns the roadmap into Jira Epics, Stories with testable acceptance criteria and, wave by wave, Sub-tasks; keeps Jira and the roadmap in sync; takes in bugs.
disable-model-invocation: true
---

# Build the backlog

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the roadmap document, the Jira hierarchy, the question format, the decisions log and the actions that need approval.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

This skill covers the requirements step of the lifecycle and the breakdown into Tasks: what each Story must do, and which independently shippable changes deliver it. How each change is built is `devflow-tech-design`'s job, one Story at a time.

**Wave by wave.** Create the Epic and all its Stories for a milestone at once, but Sub-tasks only for the Stories the team is about to build. Sub-tasks written months ahead go stale, because they depend on the code as it is when the work starts.

## Choose the mode

| The user runs | Mode |
|---------------|------|
| `/devflow-backlog M<n>`, or an Epic key | [Milestone](#milestone): the Epic and its Stories, then Sub-tasks for the first wave |
| `/devflow-backlog refine <Story keys, an Epic key or roadmap IDs>` | [Refine](#refine): Sub-tasks for the next wave of Stories |
| `/devflow-backlog sync`, optionally with `M<n>` | [Sync](#sync): compare the roadmap with Jira and fix the differences |
| `/devflow-backlog intake <bug report, feedback or link>` | [Intake](#intake): a new Bug or Story, after checking for duplicates |

With no arguments, read the roadmap and ask with the question tool which milestone to work on, recommending the first one that isn't `Done` and has no Epic yet. Without a roadmap, Milestone mode also takes a pasted list of capabilities, and says once that `/devflow-roadmap create` would keep them in one place.

Every mode first loads the context:

1. **The roadmap,** as "Roadmap document" in the conventions describes, when there is one: the milestone's section, the goals and constraints it serves, and the product decisions that affect it.
2. **The profile's *Backlog*:** the hierarchy and issue type names, required fields, labels, estimates and the Definition of Ready. Without it, use the defaults in "Jira hierarchy" in the conventions.
3. **The Jira project's issue types** with `executeRead` and `listJiraProjectIssueTypesMetadata`, to confirm the names in the hierarchy exist. If they don't, show what does and ask which to use.
4. **What's in Jira already:** the Epic named in the roadmap, or one found with `searchJiraIssuesUsingJql` (`project = <PROJ> AND issuetype = Epic AND summary ~ "<milestone name>"`), and its children (`parent = <EPIC>`). Never create something that exists: work on what's there.

Once you know the Epic's key (or a single Story's), rename the chat as "Chat title" in the conventions describes, with the action `Backlog`.

Work in a local folder: `<tickets_dir>/_backlog/<M<n> or EPIC-KEY>-<slug>/`, with `backlog.md` ([templates/backlog.md](templates/backlog.md)) for the draft and `decisions.md` for the questions asked (format in the conventions, `during Backlog`). Create it when the mode first writes something. Intake keeps no folder unless the user asks for the text only.

## Milestone

Track progress with this checklist:

```
- [ ] 1. Load the context
- [ ] 2. Check the code and Jira
- [ ] 3. Draft the Epic and Stories
- [ ] 4. Check the Definition of Ready
- [ ] 5. Resolve open questions
- [ ] 6. Choose the first wave
- [ ] 7. Refine the first wave
- [ ] 8. Review
- [ ] 9. Preview and approve
- [ ] 10. Create in Jira
- [ ] 11. Update the roadmap
- [ ] 12. Hand off
```

### 1. Load the context

As in "Choose the mode" above. If the milestone is `Done` or `Dropped`, say so and stop.

### 2. Check the code and Jira

Only as deep as the Stories need, which is much less than a technical design:
- **The code:** for each roadmap item, whether the capability exists already, fully or partly, and the names the code uses for it. Launch read-only search subagents at the Light tier, one per repo or item group, using the profile's *Repos by role*. Tell them they may not edit files or change git, PRs, Jira or Confluence.
- **Jira:** Stories, Bugs or Tasks that already cover an item, with `searchJiraIssuesUsingJql` on the item's key terms (`project = <PROJ> AND text ~ "<terms>" AND statusCategory != Done`).

An item that's already built becomes a question in step 5 (`Mark it Done in the roadmap` or `Write a Story for what's missing`), never a duplicate Story.

### 3. Draft the Epic and Stories

Use [templates/issues.md](templates/issues.md), and write the draft into `backlog.md`.

- **Epic:** one per milestone, from its outcome, "done when" and constraints.
- **Stories:** one per roadmap item, in the roadmap's order. When an item is clearly two Stories (two users, two flows, two releases), draft both with the same roadmap ID and suggest splitting the item with `/devflow-roadmap change`.
- **Each Story** is independent where it can be, worth something on its own, small enough for a sprint, and testable. Its acceptance criteria are numbered, observable without reading the code, and cover the error, empty and edge states. Each constraint (NFR) that applies to the milestone becomes an acceptance criterion where the Story touches it.
- **Dependencies between Stories** use the types from the conventions, `(merged)` or `(deployed)`, and become "Blocks" links.
- **Required fields** and labels from the profile's *Backlog*. Leave estimates blank unless the profile says who estimates and how.

### 4. Check the Definition of Ready

Check each Story against the profile's *Definition of Ready*, or the default in "Jira hierarchy" in the conventions. Mark it `Ready` or `Not ready: <what's missing>` in `backlog.md`. A gap the user can close goes into step 5. A Story that stays not ready is still created, with the gap under "Open questions" in its description, and is left out of the first wave.

### 5. Resolve open questions

Collect what the roadmap, the code and Jira leave open: unclear behavior, missing error or edge states, scope edges between Stories, items that exist already. Don't ask what you can answer from the roadmap, the code or the docs.

Ask in one question form, following "Asking questions" in the conventions (recommended option first, research-agent option last). Log each answer in `decisions.md`, with its level from "Decision levels" in the conventions, and update the draft. Product decisions also go into the roadmap's "Product decisions", as part of the roadmap edits in step 9.

### 6. Choose the first wave

Recommend the Stories to refine now: those with no unmet dependency, in roadmap order, as many as the team takes on next (usually one sprint; ask when you can't tell). Ask with the question tool and multi-select, one option per ready Story, the recommended ones marked. Add `None now: create the Stories only`.

### 7. Refine the first wave

Run [Refine](#refine) steps 2 to 5 for the chosen Stories, adding their Sub-tasks to `backlog.md`.

### 8. Review

Launch one general subagent on the review model (see "Models" in the conventions) with the brief in [backlog-reviewer-brief.md](backlog-reviewer-brief.md), filled in with the absolute paths of `backlog.md`, `decisions.md`, the roadmap (or its milestone section, saved next to the draft as `roadmap-<M<n>>.md` when the roadmap isn't a local file), the profile and the repos. Don't pass your own opinion of the draft. Without a general subagent, review it yourself against the brief, and say in the summary that the review wasn't independent.

Check each finding against the draft and the code, fix the clear ones, and ask about the rest (logged in `decisions.md`, `during Backlog review`). Tell the user in two or three lines what the review found and what you changed.

### 9. Preview and approve

Show in the chat, before changing anything:

| # | Type | Summary | Parent | Roadmap | Depends on | Ready |
|---|------|---------|--------|---------|------------|-------|
| NEW-1 | Epic | <milestone name> | — | M<n> | — | — |
| NEW-2 | Story | <summary> | NEW-1 | M<n>.1 | — | Yes |
| NEW-5 | Sub-task | `api: <change>` | NEW-2 | — | — | — |

Link `backlog.md` for the full descriptions. Below the table, list:
- **The Jira changes:** each issue with its type, parent and fields (labels, components, fix version, estimates), the "Blocks" links, and any edits to issues that exist already.
- **The roadmap edits:** the Jira keys in the "Jira" fields, item Status `In Jira`, milestone Status `Ready` when every Story is ready, and the PD entries from step 5. Before → after.

Then ask in one question form:
1. **Jira:** `Create the issues in Jira (Recommended)`, `Only give me the text`, `Change something (I'll say what)`, `Cancel`.
2. **Roadmap:** `Write the keys and statuses into the roadmap (Recommended)`, `Leave the roadmap as it is`. Only when there is a roadmap.

On `Change something`, ask what, update the draft and show the preview again. These are workflow confirmations: don't log them in `decisions.md`.

### 10. Create in Jira

Jira changes only happen after the approval in step 9, and only the ones its preview listed. Anything else needs a new question first: another field, another link type, or a retry after a failure.

1. **Create the issues one at a time,** parents first (Epic, then its Stories, then each Story's Sub-tasks), with `createJiraIssue`:
   - the summary and description from `backlog.md`, the issue type from the profile's hierarchy, and the parent key;
   - labels, components and fix versions through `additional_fields`;
   - record each new key in `backlog.md` as soon as it's returned, replacing `<NEW-n>` everywhere.
2. **If a call fails,** stop and report what exists already. Before any retry, search for the issue (`parent = <PARENT> AND summary ~ "<summary>"`) so you don't create a duplicate.
3. **Link** dependent issues with `executeWrite` and the operation `createJiraIssueLink`: `linkType: "Blocks"`, `inwardIssue: <the one that must come first>`, `outwardIssue: <the one that waits>`. If the link type is missing, check `listJiraIssueLinkTypes` (through `executeRead`) and ask before using another.
4. **Text only:** keep `backlog.md` as the deliverable, show the Epic and the first Story in the chat as a sample, and tell the user to paste the keys here once the issues exist, so the roadmap can be updated.

### 11. Update the roadmap

If the user approved the roadmap edits, write them as "Roadmap document" in the conventions describes, then read them back. Record the result under "Roadmap changes" in `backlog.md`.

### 12. Hand off

Summarize: the Epic and Story links, which Stories are refined and ready, which aren't and why, and the dependencies that set the order. Then, if `devflow-tech-design` is installed, give the command for each refined Story whose dependencies are met, e.g. `/devflow-tech-design PROJ-1234`, with its recommended model, Deep, and a reminder to start each in a new chat. Say that the remaining Stories get their Sub-tasks with `/devflow-backlog refine <keys>` when their wave comes.

## Refine

Turns Stories into Sub-tasks: changes that can each merge and deploy on their own.

Track progress with this checklist:

```
- [ ] 1. Load the Stories
- [ ] 2. Check the code
- [ ] 3. Draft the Sub-tasks
- [ ] 4. Check coverage and readiness
- [ ] 5. Resolve open questions
- [ ] 6. Review, preview and create
- [ ] 7. Hand off
```

### 1. Load the Stories

Resolve the input to Stories: Story keys as given, an Epic's Stories without Sub-tasks (ask which, multi-select), or roadmap IDs through their keys in the roadmap. Fetch each with `getJiraIssue` (`view: "evidence"`), its children, its comments (`listJiraIssueComments`, keeping those that change scope) and its Epic. Read its roadmap item when there is one. A Story with Sub-tasks already is skipped unless the user asks to redo it.

Use the Milestone folder of the Story's Epic, adding a "Refine" section to `backlog.md`, or create one named after the Epic.

### 2. Check the code

Find out enough to cut each Story into shippable changes, no more: which repos and packages change, the existing pattern to follow, and whether a contract, the database or a shared type changes. Read the `AGENTS.md` of each repo involved, and use the profile's *Repos by role*. Launch read-only search subagents at the Light tier in parallel, one per Story or repo, and tell them they may not edit files or change git, PRs, Jira or Confluence.

### 3. Draft the Sub-tasks

Use the Sub-task text in [templates/issues.md](templates/issues.md). The rules:

- **Each Sub-task can merge and deploy on its own,** once its dependencies are met: it compiles, its tests pass, and it's safe in production, usually behind the feature gate from the profile's *Release files*.
- **Split by** repo or released package, backend before frontend, or by feature within one repo. **Never by coding phase** ("types", then "logic", then "UI") when the pieces can't ship on their own, and never a separate "tests" Sub-task: each one includes its tests.
- **Contract or database changes** go first, as their own Sub-task when they deploy first anyway. The producer comes before its consumers, with a `(deployed)` dependency when the consumer needs it in production.
- **Size:** 1 to 5 Sub-tasks per Story. More means the Story is too big: suggest splitting it, and the roadmap item with it.
- **Summary** as `<repo>: <change>`; the **Approach** names the pattern or key files found in step 2, nothing more. The Steps come later, from `devflow-tech-design`.

### 4. Check coverage and readiness

- Every acceptance criterion of the Story is delivered by at least one Sub-task (the **Delivers** field). A criterion without one is a gap: add a Sub-task, or ask.
- The Story meets the Definition of Ready with its Sub-tasks (see step 4 of Milestone).

### 5. Resolve open questions

As in Milestone step 5, for the questions the code check raised.

### 6. Review, preview and create

Follow Milestone steps 8 to 11, with only the Sub-tasks (and any Story edits the questions led to) in the preview. A Story edit, such as a new acceptance criterion, is shown before → after and asked with the rest.

### 7. Hand off

As Milestone step 12.

## Sync

Keeps Jira and the roadmap telling the same story. The roadmap owns scope and order; Jira owns the detail and the status (see "Roadmap document" in the conventions).

1. **Load** the roadmap and, for each milestone in scope (the one given, or every milestone that isn't `Planned` or `Done`), its Epic and the Epic's children.
2. **Compare,** and list each difference with the change it calls for:

   | Difference | Proposed change |
   |------------|-----------------|
   | Roadmap item without a Story, in a milestone with an Epic | Draft the Story (Milestone steps 2 to 5 for that item) |
   | Item `Dropped`, its Story open | Close the Story with a "Won't Do" style status and a comment naming the roadmap change |
   | Item `Moved to M<n>.<m>` | Move the Story under the new milestone's Epic (`editJiraIssue`, parent) |
   | Item renamed, or its scope changed in the roadmap | Update the Story's summary or description; show before → after |
   | Story under the Epic with no roadmap item | Leave it (bugs and technical work often stay Jira-only), or add it to the roadmap with `/devflow-roadmap change` |
   | Milestone `Dropped`, its Epic open | Close the Epic and its open Stories, as above |
   | Statuses disagree | Update the roadmap's statuses from Jira |

   Never rewrite a Story's acceptance criteria from the roadmap: the roadmap only names the capability. Never delete an issue.
3. **Ask** with the question tool and multi-select, one option per difference, recommending the changes that follow from an approved roadmap change. Show the exact Jira changes and roadmap edits for the chosen ones, as in Milestone step 9, and ask for approval.
4. **Apply** them as Milestone steps 10 and 11 describe. To close an issue, list the transitions with `executeRead` and `listJiraIssueTransitions`, pick the one that ends in a closed status with a "Won't Do" style resolution, and run it with `transitionJiraIssue`, after adding the comment with `addOrEditJiraIssueComment`. If no transition clearly fits, show the ones available and ask.
5. **Summarize** what changed in Jira and in the roadmap, and what was left as it is.

## Intake

Turns a bug report or a piece of feedback into one Jira issue.

1. **Understand it.** Read what the user gave: the text, a support ticket, a screenshot, a link. For a bug, you need the steps, the expected and the actual behavior, and where it happens. Ask in plain chat only for what's missing and can't be found.
2. **Look for duplicates** with `searchJiraIssuesUsingJql` on its key terms, open issues and those resolved in the last 90 days. Show the likely ones. If one matches, offer to add the new details there as a comment instead (`addOrEditJiraIssueComment`, after approval).
3. **Classify and place it:**
   - **Bug:** the product does something wrong against an expected behavior (a Story's acceptance criterion, the spec, the docs).
   - **Small improvement** inside an existing roadmap item: a Story under that item's Epic.
   - **New capability or scope change:** stop here and recommend `/devflow-roadmap change` first, since the roadmap decides scope.
   - **Technical work** (a dependency upgrade, tech debt): the project's task type, under the Epic it serves or none.
4. **Check the code lightly** for a bug: the likely area only, with a read-only search subagent at the Light tier. Mark it as a guess. Finding the root cause is the bug playbook's job in `devflow-tech-design`.
5. **Draft** it with [templates/issues.md](templates/issues.md). Suggest a priority with a one-line reason, using the project's priority names; the user decides.
6. **Preview and approve:** the issue type, summary, description, parent, priority, labels and links, then `Create it in Jira (Recommended)`, `Only give me the text`, `Change something`, `Cancel`. For the text only, write `<tickets_dir>/_backlog/intake-<slug>.md`.
7. **Create** it as Milestone step 10 describes, then rename the chat with its key.
8. **Hand off:** the link, and for a bug, if `devflow-tech-design` is installed, `/devflow-tech-design <KEY>` with its recommended model.
