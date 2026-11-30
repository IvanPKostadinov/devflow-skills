---
name: devflow-explain
description: Use when the user runs /devflow-explain or $devflow-explain with a Jira key, PR, ticket folder or question. Explains the topic in three layers of increasing depth (user flow, data flow, code, architecture), asking before each, and judges unmerged code as a proposal. Read-only.
disable-model-invocation: true
---

# Explain a topic

First read [conventions.md](../devflow-workflow/conventions.md), in the `devflow-workflow` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the naming, the question format and the writing style.

If that file doesn't exist, the `devflow-workflow` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-workflow` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

This skill only reads. It never edits the workspace repos, checks out branches, or changes git, PRs, Jira or Confluence. The one exception is `git fetch`, which only updates remote refs. The only files it writes are the saved explanation in step 8 and its link in the ticket's plan, and only after the user agrees to save.

The input is one of:
- a Jira key or URL (`PROJ-1234`);
- a GitHub PR URL, or a number with its repo (`web#123`);
- a ticket folder or plan file under `<tickets_dir>`;
- a free topic: any question about how something in the product or the codebase works ("how does the checkout total reach the payment provider?", "how does CI run for `api`?").

If it's missing, ask what to explain.

## Unmerged code is a proposal, not the truth

Code that isn't merged into the default branch may be wrong. This covers an open PR's diff, commits on a feature branch, and the user's uncommitted local changes. Never explain the topic by following that code.
- **Explain the topic from what's settled:** the merged code on the default branch, the requirements (the Jira ticket and its acceptance criteria), and the platform's docs. Never describe unmerged code as how the product works.
- **Explain the proposed change separately,** labelled as a proposal, with its source (the PR link, the branch, or "your local changes").
- **Judge it critically.** Look actively for where it goes wrong:
  - Does it meet every requirement, and only those?
  - Does it follow how the same thing is done elsewhere in the code: the sibling field, service or variant?
  - Does it match the external API's fields, values and limits, when there is one?
  - Does it put the logic in the right package or service?
  - Does it keep contracts backwards compatible?
  - Does it handle errors, empty values, old saved data and the sibling variants?
  - Does it test the right things?
- **Give a verdict:** `On track`, `Partly off track`, `Off track` or `Can't tell`. For each place it goes off track, say what the code does, what the right solution looks like, and the evidence: the requirement, the merged code or the doc it contradicts.
- **Stay honest.** Back every criticism with evidence. Label a concern you can't prove as a question, not a finding. Say what the change gets right, too.

A plan in the ticket folder records what was intended, not what's right. Where it conflicts with the requirements or the merged code, judge it the same way.

Use [templates/layers.md](templates/layers.md) for the shape and length of each layer, and [sources.md](sources.md) for where to look.

Track progress with this checklist:

```
- [ ] 1. Resolve the input
- [ ] 2. Classify the topic and pick the sections
- [ ] 3. Investigate
- [ ] 4. Verify the key claims
- [ ] 5. Layer 1: the short version
- [ ] 6. Layer 2: the flows, the key code and the patterns
- [ ] 7. Layer 3: the full walk-through, then deeper topics
- [ ] 8. Offer to save, and wrap up
```

## 1. Resolve the input

Turn the input into one topic, stated in one line, plus the evidence it comes with.

- **Jira key or URL:** fetch it with `getJiraIssue` (`view: "evidence"`), its parent and child issues, and the Confluence pages it links (`getConfluenceContent`). If `<tickets_dir>/<KEY>-*/` exists, also read it as below. The topic is what the ticket changes or adds, explained as the flow it touches.
- **PR URL:** read it without checking anything out:

  ```bash
  gh pr view <number> -R <owner>/<repo> --json title,body,headRefName,baseRefName,files,url
  gh pr diff <number> -R <owner>/<repo>
  gh pr checks <number> -R <owner>/<repo>
  ```

  Take the Jira key from the title or branch and fetch it as above. The topic is the flow the diff touches, or the CI itself when the question is about the checks. If `gh` is missing or not logged in, ask the user to paste the diff or describe the change.
- **Ticket folder or plan file:** read the plan, `ticket-snapshot.md`, `decisions.md`, and any `code-flow.md`, `platform-*.md` and `product-current.md`. These are earlier investigations: reuse them, spot-check that the code they cite still matches, and investigate only what they leave open.
- **Free topic:** restate it in one line. If it's too broad to explain end to end ("how does the product work?"), or the scope is genuinely ambiguous (which part of the product, which service, which repo's CI), ask one question with 3 or 4 concrete scopes, the recommended one first. Don't ask what the code can answer.

When the input gives a Jira key (a ticket, a PR with a key in its title or branch, or a ticket folder), rename the chat as "Chat title" in the conventions describes, with the action `Explain`. A free topic keeps the chat's own title.

**Find the unmerged code.** For a PR, it's the diff. For a Jira ticket or a ticket folder, look for work already written:
- PRs: `gh search prs <KEY> --owner <owner> --json repository,number,state,url`, plus the PR links in the plan's progress notes. Read open and unmerged PRs as above.
- Local branches: `git -C <workspace_root>/<repo> branch --list '*<KEY>*'` in each workspace repo, plus the branches named in the plan.
- Local changes: in the repos the topic touches, the checked-out branch (`git -C <repo> rev-parse --abbrev-ref HEAD`), commits not on the default branch (`git -C <repo> log --oneline origin/<default>..HEAD`), and uncommitted changes (`git -C <repo> status --short`).

Run `git -C <repo> fetch` first, so `origin/<default>` is current; it only updates remote refs, never your checkout. For a free topic, run the local checks in the repos the investigation touches. If any repo isn't on its default branch, or has local changes, note it for step 3. That code isn't settled either, even when the topic has no ticket.

Say the topic in the chat before investigating, and list the unmerged code you found with its source, so the user can redirect early.

## 2. Classify the topic and pick the sections

Classify the topic, because it decides which sections apply:

| Kind | Examples | User flow in the product | User flow on the platform | Data flow ends at |
|------|----------|--------------------------|---------------------------|-------------------|
| **Product feature** | a form field, a wizard step, a checkout, a preview | Yes | Only when an external platform from the profile is involved: its own UI | storage, or the external API and what the platform shows |
| **Data pipeline** | reporting, syncs, imports, search indexes | Usually: where the data appears | Sometimes: where the platform shows the same data | storage and the UI that reads it |
| **Infrastructure and tooling** | GitHub CI, test environments, Kubernetes deploys, queues, feature gates | The developer's experience: what they run and see | Yes: the GitHub Actions UI, `kubectl`, the project's CLIs | the deployed or checked result |

A topic can mix kinds; use the sections of each. A section that doesn't apply gets one line, "Not applicable: <why>", instead of being forced.

## 3. Investigate

Investigate enough for Layers 1 and 2 before writing anything. Layer 3 may need a second, deeper round (step 7).

Launch read-only subagents in parallel, only the ones that apply. Give each the topic, the evidence from step 1, `<workspace_root>`, and the starting points from [sources.md](sources.md). Tell every subagent:
- it may only read: no file edits, no branch checkouts, and no changes to git, PRs, Jira or Confluence;
- to cite every claim as `repo/path/file.ts:line` with the function or component name, or as a doc URL with the date read;
- to say what it couldn't find or isn't sure of, instead of guessing;
- which repos have unmerged code (step 1), and that in those repos it must read the merged code: `git -C <repo> show origin/<default>:<path>` and `git -C <repo> grep <pattern> origin/<default>`, never the working tree, and cite the code it read as `origin/<default>`.

The subagents run at the Light tier unless their line names another one (see "Models" in the conventions):
- **User flow and frontend** (read-only search subagent, medium thoroughness): where the user finds the feature in the product (the click path, the component that renders it, its feature gate), and how the value moves through the frontend packages: form state, validation, mapping into the request, and the API call.
- **Backend and external APIs** (read-only search subagent, medium thoroughness): which service receives the data, the contract and types on each boundary (API specs, shared types, messages or events), where it's stored, how it's mapped to an external platform's API request when there is one, and how errors come back to the user.
- **The platform itself** (general subagent), only when an external platform is involved: how the feature works in the platform's own UI and API, from the official docs in [sources.md](sources.md). For infrastructure topics, this is the tool's own docs (GitHub Actions, Kubernetes, the queue).

For infrastructure topics, replace the first two with one read-only search subagent that follows the config: the workflow files, scripts, Helm or Kubernetes manifests, and what each job or step does.

When step 1 found unmerged code, add two more:
- **The right solution** (general subagent, Deep tier): from the requirements, the merged code and the platform docs, sketch how the change should be built. Cover the packages and files, the closest existing pattern to copy, the contract changes, the edge cases and the tests. Don't give it the diff, the branch names or the plan's Steps, so it isn't anchored by them.
- **The proposed change** (read-only search subagent, Balanced tier): what the unmerged code does, hop by hop, citing the diff's files and lines. It flags what looks wrong or missing, with evidence.

Without subagents, do these investigations yourself in the chat, one after another, keeping the right-solution sketch written down before you read the unmerged code.

The other subagents describe the settled flow; these two give you what you need to judge the proposal in step 4.

Also use, when they're available, the documentation skills and tools listed in [sources.md](sources.md), including the helper skill for the `domain-docs` role. If one is missing or needs authentication, carry on without it, and don't authenticate it unasked.

## 4. Verify the key claims

Subagents can be wrong. Before writing a layer, open the cited lines for every claim that layer states as fact, and check that they say what the subagent claimed. Fix what's wrong. Label anything you couldn't confirm as unverified, e.g. "(unverified: the subagent's reading of `api/src/...`)". Never present a guess as a fact.

When there's unmerged code, compare the proposed change with the right solution and the requirements yourself. Decide the verdict as "Unmerged code is a proposal, not the truth" describes. Where the sketch and the code differ, don't assume either is right: check which one the requirements, the merged code and the docs support. Some differences are just another valid way of doing the same thing; don't count those as going off track. Open the cited lines for every point you'll raise.

## 5. Layer 1: the short version

Write Layer 1 as [templates/layers.md](templates/layers.md) describes: about 20 lines, with at most one small diagram. Lead with what the thing is and does; no preamble. When there's unmerged code, end with its verdict line.

Then ask with the question tool. These are workflow questions: no research-agent option, and nothing goes in `decisions.md`.
- `Go deeper: the flows, the key code and the patterns (Recommended)`
- `Go deeper on one part only`, naming the parts that apply, e.g. `the user flow in the product and on <platform>`, `the data flow through the packages`, `the architecture and patterns`, `the proposed change and where it goes off track`
- `That's enough`

If the user picks one part, write only that part at Layer 2 depth, then ask the Layer 2 question below. If they stop, go to step 8.

## 6. Layer 2: the flows, the key code and the patterns

Write Layer 2 as the template describes: the user experience, the end-to-end data flow with a sequence diagram and a table of the packages, 2 to 4 short code excerpts from the merged code, and 3 to 5 bullets on the architecture and patterns. When there's unmerged code, add the "Proposed change" section. Don't repeat Layer 1; build on it.

Then ask:
- `Go deeper: the full walk-through and the architecture reasoning (Recommended)`
- `Go deeper on one part only`, naming the parts
- `Suggest topics to explore next`
- `That's enough`

## 7. Layer 3: the full walk-through, then deeper topics

Layer 3 is the longest. If Layer 3 needs facts the first round didn't gather (error paths, the database schema, platform limits, the deploy order), run a second round of read-only subagents for just those gaps, with the same rules, and verify their claims as in step 4.

Write Layer 3 as the template describes: every hop, one concrete value traced through every boundary, more diagrams, the architecture and system design with its trade-offs, the platform's details, edge cases, a glossary and sources. When there's unmerged code, add the full review of the proposed change.

Then suggest where to go deeper, in three groups of 3 to 5 topics each. Make each topic specific to what was just explained, never generic:
- **In this codebase:** a related code path, a sibling service's or variant's version of the same feature, the contract or type sync behind it, how it's tested, how it's rolled out.
- **Software engineering:** a pattern or principle the flow uses or breaks, e.g. the adapter or mapper layer, schema-first contracts, the outbox pattern, idempotent retries, backwards-compatible contracts, feature gates.
- **The platform:** an external platform from the profile, or a tool such as GitHub or Kubernetes: the API behind the feature, its limits, how its UI differs from its API, a related platform feature.

List them in the chat, then ask one multi-select question with the same topics, plus `None, I'm done`. For each picked topic, start again at step 1 with that topic, reusing what's already known, and begin at Layer 1. When several are picked, go through them one at a time and say which is next.

When it fits, add a next step from another skill, only if it's installed (check as `conventions.md` describes):
- a Jira ticket without a ticket folder: `devflow-plan <KEY>` to plan it;
- someone else's PR: `devflow-peer-review <PR URL>` to review it.

## 8. Offer to save, and wrap up

When the user stops, at any layer, offer to save what was delivered. Ask with the question tool:
- if the topic belongs to a ticket with a folder: `Save it in the ticket folder as <tickets_dir>/<KEY>-<slug>/explainer-<topic-slug>.md (Recommended)`;
- otherwise: `Save it as <tickets_dir>/_explainers/<topic-slug>.md`;
- `Don't save it`.

Write the absolute path in the option. `<topic-slug>` follows the slug rule in `conventions.md`, applied to the one-line topic, cut to at most 40 characters.

When saving:
- If the file exists, ask whether to replace it, add the new layers to it, or save under a new name.
- Start the file with the topic, the input, the date, and the commit each repo was read at (`git -C <workspace_root>/<repo> rev-parse --short origin/<default>`), plus the unmerged code that was judged (the PR and its head commit, the branch, or local changes), so a later reader knows how old it is.
- Save the layers as delivered, with their headings, followed by the deeper topics that were suggested.
- Create `<tickets_dir>/_explainers/` if needed.
- When it's saved in a ticket folder that has a plan file (`<KEY>-<slug>-<type>.md`), add a link to it at the end of the plan's **Files** row, after a ` · `, e.g. `[explainer-<topic-slug>.md](explainer-<topic-slug>.md)`. Change nothing else in the plan, and don't add the link twice. If the plan has no Files row, leave the plan alone.
- Never write anywhere else.

The saved explanation is a record for the user. The other skills don't read it, so it never overrides the plan, `decisions.md` or Jira.

End with one line on what was explained, and the saved path if any.
