---
name: devflow-roadmap
description: Use when the user runs /devflow-roadmap or $devflow-roadmap to create, import, change or check the project roadmap (a Google Doc, Confluence page or markdown file), covering goals, milestones, roadmap items, risks and product decisions, with stable IDs. Never changes Jira.
disable-model-invocation: true
---

# Maintain the roadmap

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<tickets_dir>` and the profile from, and defines the roadmap document, its IDs, the question format and the actions that need approval.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

The roadmap is the planning step of the lifecycle: why the product is built, what goes in, and in which order. This skill writes only the roadmap document and local drafts. It reads Jira but never changes it: `devflow-backlog` turns the roadmap into Epics, Stories and Sub-tasks.

## Choose the mode

| The user runs | Mode |
|---------------|------|
| `/devflow-roadmap create`, or any mode when no roadmap document exists yet | [Create](#create) a new roadmap, from scratch or from existing docs |
| `/devflow-roadmap import <files or links>` | [Create](#create), from the docs given |
| `/devflow-roadmap change <what changes>`, e.g. `change drop CSV import from M5` | [Change](#change) the plan |
| `/devflow-roadmap decisions <KEY, ticket folder or decision>` | [Decisions](#decisions): add product decisions to the roadmap |
| `/devflow-roadmap status` | [Status](#status): compare the roadmap with Jira |

With no arguments, find the roadmap document first (below). If it exists, ask with the question tool: `Show the status (Recommended)`, `Change the plan`, `Add product decisions`. If it doesn't, offer Create.

**Find the roadmap document** as "Roadmap document" in the conventions describes: a link in the request, then the profile's *Roadmap*. Read the whole document. If it doesn't follow [templates/roadmap.md](templates/roadmap.md) (no IDs, no milestone table), say so and offer to restructure it with Create's import path, keeping its content.

This skill has no Jira key of its own, so it doesn't rename the chat.

## Create

Track progress with this checklist:

```
- [ ] 1. Gather the sources
- [ ] 2. Draft the roadmap
- [ ] 3. Resolve open questions
- [ ] 4. Review the draft
- [ ] 5. Write the document
- [ ] 6. Hand off
```

### 1. Gather the sources

- **From scratch:** ask in plain chat for what the user already has: the product idea, users, goals, deadlines, what's in and out, and links to any notes. Read the repo's README and `AGENTS.md` (in `<workspace_root>`) for context when there's code already.
- **Import:** read every file and link the user gives, e.g. an implementation plan, a spec, a pitch deck's text, a Jira Epic list. List the sources in the chat with what you'll take from each.

Take only what belongs in a roadmap: goals, scope, constraints, milestones, user-visible capabilities, risks and product decisions. Leave how it's built (architecture, code rules, commands, data models) in the repos, and link the doc that holds it instead.

### 2. Draft the roadmap

Fill in [templates/roadmap.md](templates/roadmap.md):

- **IDs** in order, as the conventions define them. Every row gets one.
- **Goals:** each with a measure that tells whether it's met. A goal without one is an open question.
- **Milestones:** each one ships something a user, a tester or the team can see and judge, in the order it has to be built. Write the **Outcome** as what's true once it's done, never as a list of tasks.
- **Roadmap items:** one user-visible capability each, small enough to be one Story and to fit in a sprint. A purely technical item (CI, infrastructure, a migration) is fine when a milestone needs it; write its outcome the same way. 3 to 10 items per milestone; more means the milestone should be split.
- **Work that's already done:** keep it, with Status `Done` and no Jira key. `devflow-backlog` skips it.
- **Constraints:** every security, privacy, performance, accessibility or compliance requirement the sources mention, with the milestones it applies to.
- **Product decisions:** every decision the sources record that changes scope, user-visible behavior or priorities, as a PD entry with its source.

Anything the sources don't say stays a question for step 3, never a guess.

### 3. Resolve open questions

Ask the questions that change goals, scope, the milestone order or what an item means, in one question form following "Asking questions" in the conventions (recommended option first, research-agent option last). Don't ask about details `devflow-backlog` settles later, such as acceptance criteria.

Record each answer that's a product decision as a PD entry in the draft (**Decided by:** the user, unless they name someone else). There's no `decisions.md` for the roadmap: the document's "Product decisions" section is its decisions log.

### 4. Review the draft

Write the draft to `<tickets_dir>/_roadmap/<product-slug>-draft.md`, local only.

Launch one general subagent on the review model (see "Models" in the conventions) with the brief in [roadmap-reviewer-brief.md](roadmap-reviewer-brief.md), filled in with the absolute paths of the draft and the sources. Don't pass your own opinion of the draft. Without a general subagent, review it yourself against the brief, and say in the summary that the review wasn't independent.

Check each finding against the sources, fix the clear ones in the draft, and ask about the rest. Tell the user in two or three lines what the review found and what you changed.

### 5. Write the document

In the chat, show the goals, the milestone table and the number of roadmap items per milestone, and link the draft. Then ask with the question tool:
- `Create the document (Recommended)`
- `Change something first (I'll say what)`
- `Keep the local draft only`

Where the document goes:
- **The profile's *Roadmap* names a document:** write into it. If it isn't empty, show what's there and ask before replacing it.
- **It names only a folder,** or the user gave one: create the document there when your tool can create documents; otherwise ask the user to create an empty one there and paste its link.
- **Neither:** ask in plain chat where it should live: a Google Docs folder, a Confluence space, or a markdown file path.

Write it as "Roadmap document" in the conventions describes, then read it back and check that every section landed.

If the document's link isn't in the profile yet, offer to add it to the profile's *Roadmap* section (a local file: show the change and ask). Never edit or delete the source files of an import. In the summary, list the repo docs that could now point to the roadmap instead of repeating it; changing them goes through the user's normal commits.

### 6. Hand off

Summarize: the link to the document, the goals, the milestones and their status, and the open risks. If `devflow-backlog` is installed, end with the command for the first milestone that isn't `Done`, e.g. `/devflow-backlog M2`, and its recommended model: Deep, since the Stories are what every later chat builds on.

## Change

A change request names what changes in the plan: add, drop, move or reorder milestones or roadmap items, change scope, a goal or a constraint, or accept a proposed change.

Track progress with this checklist:

```
- [ ] 1. Understand the change
- [ ] 2. Work out the impact
- [ ] 3. Decide
- [ ] 4. Write the change
- [ ] 5. Hand off
```

### 1. Understand the change

Find every row the change touches. If the request is ambiguous (which milestone, drop or move), ask in plain chat before going further.

### 2. Work out the impact

1. For the touched milestones and items that have Jira keys, fetch their issues (`searchJiraIssuesUsingJql` with `key in (...)`, plus `parent in (<Epic keys>)` for their Stories) and note each status.
2. In the chat, show:
   - **The edits:** each row or section, before → after.
   - **The Jira impact:** issues to create, move to another Epic, close or re-scope. Flag Stories that are in progress or done, since work would be thrown away or redone.
   - **Knock-on effects:** milestones that depend on the changed one, goals or constraints no longer covered, risks that open or close.

**IDs never change and are never reused.** A dropped item keeps its row with Status `Dropped`. A moved item keeps its old row with Status `Moved to M<n>.<m>`, and gets a new row in its new milestone with `(was M<old>)` after its name and the same Jira key.

### 3. Decide

Ask with the question tool, explaining the recommendation in a line first:
- `Apply the change (Recommended)`
- `Add it to "Proposed changes" for <the document's owner> to approve`: recommend this one instead when the document names an owner and the user says they aren't the owner
- `Change it first (I'll say how)`
- `Cancel`

A change of scope, behavior users see or priorities is a product decision: draft its PD entry and show it with the edits. Accepting a proposed change moves it from "Proposed changes" into the plan.

### 4. Write the change

Re-read the document, apply exactly the edits shown, add the PD entry and a "Change log" row, and update **Last updated**. Then read it back and check the edits landed.

### 5. Hand off

If the change affects Jira and `devflow-backlog` is installed, end with `/devflow-backlog sync M<n>` for each affected milestone. This skill never changes Jira itself.

## Decisions

Adds product decisions to the roadmap: from a ticket's `decisions.md`, or one the user states.

1. **Find the decisions.**
   - A key, ticket folder or plan file: read `decisions.md` in `<tickets_dir>/<KEY>-<slug>/`, or in `<tickets_dir>/_archive/` when it was archived.
   - A decision the user states: draft it as one entry and skip to step 3.
2. **Pick the product decisions.** Take the entries with `Level: Product`. For entries without a level (older ones), decide it as "Decision levels" in the conventions describes and show your classification. Skip entries already in the roadmap: a PD entry whose **Source** names that `D<n>` and key, or an entry that says `Added to the roadmap`.
3. **Draft** a PD entry for each, with **Source** `D<n> in <KEY>`, and any roadmap edits the decision implies (e.g. an item's scope, a constraint). Show them in the chat.
4. **Ask** with the question tool and multi-select, one option per decision: `<PD draft title>`. Recommend all of them.
5. **Write** the chosen entries as "Roadmap document" in the conventions describes, with a "Change log" row. Then add `- **Added to the roadmap:** PD<n>, YYYY-MM-DD` under each one's entry in `decisions.md`, so it isn't added twice.

Code-level decisions belong in the repos (see "Decision levels" in the conventions). List them at the end, with the repo each belongs to, so they can go in with the ticket's changes. This skill never writes to the repos.

## Status

Read-only, unless the user approves the status updates in step 3.

1. **Fetch** every Jira key in the roadmap with `searchJiraIssuesUsingJql` (`key in (...)`), and each Epic's children (`parent in (<Epic keys>)`). Use their status categories: To Do, In Progress, Done.
2. **Report** in the chat:
   - one row per milestone: its status in the roadmap, its Stories done, in progress and to do, and whether the two agree;
   - roadmap items without a Jira key, in milestones that aren't `Planned`;
   - Stories under the Epics that aren't in the roadmap;
   - open risks, and proposed changes waiting for approval;
   - **Last updated**, when it's more than 30 days old.
3. **Offer** to bring the statuses in the roadmap up to date when they disagree with Jira: show the edits and ask. Writing them follows "Roadmap document" in the conventions. For Stories missing from the roadmap, or items missing from Jira, recommend `/devflow-backlog sync M<n>`.
