---
name: devflow-tech-design
description: Use when the user runs /devflow-tech-design or $devflow-tech-design with a Jira link, key or ticket description. Checks the ticket, classifies the work, investigates the repos and writes a reviewed plan with Tasks and Steps, a Jira snapshot and a decisions log in the local tickets folder.
disable-model-invocation: true
---

# Technical design of a ticket

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the naming, the question format and the decisions log used below.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

Track progress with this checklist:

```
- [ ] 1. Get the ticket
- [ ] 2. Choose the ticket check
- [ ] 3. Classify the work
- [ ] 4. Set up the ticket folder
- [ ] 5. Write ticket-snapshot.md
- [ ] 6. Investigate the code
- [ ] 7. Check the ticket
- [ ] 8. Resolve open questions
- [ ] 9. Write the plan
- [ ] 10. Review the plan
- [ ] 11. Offer optional documents
- [ ] 12. Hand off
```

## 1. Get the ticket

The input is a Jira URL, a key (e.g. `PROJ-1234`), or a pasted description.

- **URL or key:** call `getJiraIssue` with `view: "evidence"`. Then:
  - Fetch child issues: `searchJiraIssuesUsingJql` with `parent = <KEY> ORDER BY rank ASC`. Fetch each child with `getJiraIssue`.
  - If the issue has comments, read them with `listJiraIssueComments`. Keep the ones that change scope or behavior.
  - Read the specs, designs and discussions linked from the ticket, its child issues and the relevant comments. Open only links that look like a spec, a design, data or a discussion about this ticket, and note the rest (dashboards, PRs) without opening them:
    - **Confluence:** `getConfluenceContent`.
    - **Google Docs and Sheets:** with a Google Docs or Drive tool your agent has (an MCP server or connector; in Cursor, search `GetDynamicTools` for `drive`), reading the file as text. For a long document or a Sheet with many tabs, read the parts the ticket refers to. A file that isn't found may belong to another Google account than the tool's.
    - **Figma:** with a Figma MCP if one is available (in Cursor, search `GetDynamicTools` for `figma`; elsewhere, check your tools), otherwise in the browser. Look at the linked frames, not the whole file, and note the screens, fields, states and copy they show.
    - **Slack and Microsoft Teams threads:** with a Slack or Teams tool your agent has (an MCP server or connector; in Cursor, search `GetDynamicTools` for `slack` or `teams`). Read the linked message and its replies, not the rest of the channel or chat, and keep only what changes scope or behavior, as with Jira comments.

    Only read them: never edit, comment on, share or move them, and never post, reply or react in a chat. If some can't be read (no tool, authentication needed, no access, a login), list them in one message and ask with the question tool: `Continue without them (Recommended)` or `I'll paste the content or screenshots`. If a tool only needs authentication, offer to authenticate it first. Never describe a document as read if you couldn't open it.
  - **Roadmap:** if the description starts with `Roadmap: <ID>` (written by `devflow-backlog`), fetch the Epic, and read that roadmap item as "Roadmap document" in the conventions describes: its milestone's outcome, the constraints that apply to it, and the product decisions that affect it. Copy them into `ticket-snapshot.md`. If the roadmap can't be read, say so and continue from Jira.
- **Pasted description:** ask in plain chat for the key, the title and the issue type if they aren't in the text. All file names depend on them.
- **Epic:** plan per Story instead. List the Epic's Stories and ask which one to plan.

Once you have the key and the title, rename the chat as "Chat title" in the conventions describes, with the action `Tech design`.

## 2. Choose the ticket check

Before planning, the ticket can be checked for gaps, contradictions and wrong assumptions, with suggestions for improving it (step 7). Decide which sources apply to this ticket:

- **Platform docs:** only when the ticket depends on the behavior of a platform listed in the profile's *External platforms*: fields, enums, limits, validation, API endpoints or the platform's own UI. Name the platform. Without that profile section, leave this source out.
- **Existing code:** always.
- **Figma design:** only when the ticket, a child issue or a relevant comment links a Figma file.

In the chat, say in a line or two which sources apply and why, and which were left out. Then ask with the question tool and multi-select, offering only the options that apply:

- `All of the above: <the sources that apply>`, only when platform docs or Figma apply
- `<Platform> docs (API and product help)`
- `Existing code`
- `Figma design`
- `General check only: clarity, completeness and testable acceptance criteria`
- `Skip the ticket check`

Recommend `All of the above` when it's offered, otherwise `Existing code`, and put the recommended option first. Every option except Skip includes the general check. This is a workflow choice: don't log it in `decisions.md`.

## 3. Classify the work

Decide the kind of work, as defined in the conventions, and read its playbook. The playbook changes how you investigate, which questions you ask and which plan sections you fill in:

| Kind | Typical signals | Playbook |
|------|-----------------|----------|
| **New feature** | "Add", "support", "introduce"; no code for the behavior exists yet | [playbooks/new-feature.md](playbooks/new-feature.md) |
| **Change** | The behavior exists and the ticket changes or extends it | [playbooks/change.md](playbooks/change.md) |
| **Bug** | Jira type Bug, or the ticket describes wrong behavior against an expected one | [playbooks/bug.md](playbooks/bug.md) |

- The kind is independent of the Jira issue type: a Story can be a new feature or a change. The file name still uses the Jira type suffix.
- A Story whose child issues are of different kinds gets a kind per Task. Read every playbook that applies.
- If the kind is clear, state it in one line and continue. If it's ambiguous, ask with the question tool, recommending the likelier kind. If the investigation later shows the kind was wrong, switch playbooks and tell the user.

## 4. Set up the ticket folder

Build the slug, the type suffix and the paths as described in the conventions.

If the folder already exists, ask with the question tool:
- `Update the existing plan with the latest Jira changes (Recommended)`
- `Expand it to a longer version`, only when the plan's header says Standard or Brief. Keep the Tasks, their Status and progress notes, and `decisions.md`.
- `Start over and replace the plan`
- `Cancel`

## 5. Write ticket-snapshot.md

Use [templates/ticket-snapshot.md](templates/ticket-snapshot.md). Copy the description and the acceptance criteria verbatim, summarize the relevant comments, and record what the linked specs, designs and discussions from step 1 add to the ticket. This snapshot is what later chats and review agents read, so keep everything that matters for implementation.

## 6. Investigate the code

Investigate only as deep as the plan needs: enough to name the repos, packages, files and the approach. Follow the playbook's "Investigate" section on top of the steps below.

1. Identify the candidate repos under `<workspace_root>`, using the profile's *Repos by role*, or each repo's README when there's no profile. If a repo the ticket needs isn't cloned there, tell the user.
2. Read the `AGENTS.md` of every repo you will touch.
3. For broad searches across repos, launch read-only search subagents in parallel, one per repo or question, at the Light tier (see "Tools across agents" and "Models" in the conventions).
4. Use the helper skills for the `domain-docs` and `contracts-guide` roles when they resolve (see "Helper skills" in the conventions): `domain-docs` for the product's domain and architecture, `contracts-guide` when a contract changes.
5. Check how similar features were built before (`git log --grep`, existing components) and follow the same pattern.
6. Work out the contract, database and type-sync impact using [contracts.md](contracts.md):
   - which API schemas, shared types, constants or messages change, and who consumes them;
   - whether migrations are needed, and whether they're safe to deploy and roll back (the profile's *Database migrations*);
   - which commands keep the producer's and the consumers' types aligned (the profile's *After a contract change*);
   - the order the repos must deploy in.

## 7. Check the ticket

Skip this step if the user chose `Skip the ticket check` in step 2.

Check the ticket, as copied in `ticket-snapshot.md`, against the sources chosen in step 2. The platform docs check can start during step 6, as a read-only general subagent at the Light tier. Tell it that it may not edit files or change git, PRs, Jira or Confluence.

- **General (always):**
  - the goal and who it's for are clear;
  - the acceptance criteria exist, are testable, and cover error, empty and edge states, and which variants of the feature are in scope (for example the platforms, levels or user roles the product has);
  - the description, acceptance criteria, child issues and comments don't contradict each other, and the child issues together cover the Story;
  - the scope edges are stated: what's out, the feature gate, existing saved data.
- **Existing code**, using what step 6 found:
  - whether the behavior already exists, fully or partly;
  - whether the ticket's names and assumptions match the code: field names, enum values, where validation lives, which service owns it;
  - places the ticket misses: sibling implementations, other flows using the same code, bulk operations, saved data.
- **Platform docs**, from the sources the profile's *External platforms* lists (see [templates/platform.md](templates/platform.md)), with the web tool, or the browser when a page needs JavaScript. Cite each source with the date read:
  - whether the field names, allowed values, limits, defaults and required fields match what the ticket states;
  - platform constraints the ticket misses: eligibility or allowlisting, dependencies between settings, deprecations, the API version.
- **Figma design:**
  - Start from the frames step 1 read. If step 1 couldn't open them, ask the user to log in in the browser tab or to paste screenshots of the frames. Never report the design as checked if you couldn't see it.
  - Check that every acceptance criterion has a design, and that the design shows nothing the ticket leaves out (fields, behavior, copy).
  - Check for missing states: loading, empty, error, disabled, validation messages, long values.

- **Task breakdown**, when the ticket has child issues (always checked, as part of the existing code check): using what step 6 found, whether each child can merge and deploy on its own, whether every acceptance criterion is delivered by a child (the **Delivers** field when `devflow-backlog` wrote them), and whether the order and dependencies match the code. Report a missing, overlapping, misordered or too-large child as a finding, with Jira-ready text for the change. A child that's too large is offered for a split in step 12.

Report only findings that change what gets built, or that an implementer would otherwise have to guess.

Write `ticket-review.md` with [templates/ticket-review.md](templates/ticket-review.md): the verdict, the findings with evidence and a suggestion each, and Jira-ready text for the improved ticket. On a re-run, rewrite it and note which earlier findings Jira now resolves.

In the chat, give the verdict and one line per `Blocks planning` or `Should fix` finding, with a link to the file. Don't ask about the findings here: those that leave a requirement open go into step 8. The suggested text is for the user to copy into Jira or send to the ticket's reporter. Never edit Jira yourself; if the user asks you to, follow "Actions that need approval" in the conventions.

## 8. Resolve open questions

Collect everything the ticket and the code leave open: ambiguous requirements, design choices, scope edges, the findings from step 7 that leave a requirement open, and the questions the playbook asks for. Don't ask questions you can answer from the code, the ticket or the docs.

Classify each question:
- **Plan-level:** the answer could change the scope, the acceptance criteria, a shared contract, how the work splits into Tasks, or the dependencies between them. Ask it now. The plan can't be handed off while one is open.
- **Task-level:** the answer stays inside one Task and can't change another Task. It can stay open: record it in the plan's "Open questions" table with the Step it blocks. The task chat asks it before that Step.

Ask the plan-level questions in one question form following the conventions (recommended option first, research-agent option last). Log every answer in `decisions.md` ([templates/decisions.md](templates/decisions.md)). For each finding from step 7, fill in "Handled in" in `ticket-review.md`.

## 9. Write the plan

Use [templates/plan.md](templates/plan.md), and fill in the sections the playbook asks for.

**Choose the length first.** The investigation is the same for every length; only the writing changes. Before writing, tell the user in the chat how big the work turned out to be (Tasks, repos, contract or database changes), and that shorter plans leave out the reasoning, so the task chats re-read more code and ask more questions. Then ask with the question tool, giving each option's rough length for this ticket:
- `Full: every section, detailed Steps (~<n> lines)`
- `Standard: the same structure, shorter explanations (~<n> lines)`
- `Brief: Tasks, Steps and checks only (~<n> lines)`

Recommend one:
- **Brief:** a single Task, a single repo, no contract or database change, clear acceptance criteria, and at most 3 Steps;
- **Full:** a contract or database change, 3 or more Tasks, or several repos;
- **Standard:** everything else.

Don't log the answer in `decisions.md`. Write the length in the plan's header (`Planned: YYYY-MM-DD · Standard`).

| Part of the plan | Full | Standard | Brief |
|------------------|------|----------|-------|
| Header, Acceptance coverage, Key decisions, Open questions, "Starting a task chat" | Yes | Yes | Yes |
| Summary | 2–4 sentences | 2–4 sentences, plus what's out of scope | 1–2 sentences |
| Root cause (bug) / Current behavior (change) | Every field | Cause and Evidence / Today and After, a line each | One line: the cause and where it is |
| Scope | Yes | In the Summary | Left out |
| Approach | Paragraphs or bullets | At most 8 bullets | Left out; the Steps name the files |
| Contracts, database and type sync | Every subsection | Only the parts that apply, the rest as one "None" line | The sync commands and the deploy order, or "None" |
| Rollout and observability | Every field | 1–2 lines | The feature gate only, or "None" |
| Tasks: Branch, Status, Outcome, Review focus, Depends on, progress notes | Yes | Yes | Yes |
| Steps | Full detail, with Files and Verify | A line or two each, with Files and Verify | One line each: what, Files, Verify |
| Risks | All | The top 3 | Only those that block or need a decision |
| Step 10, plan review | Yes | Yes | Only with a contract or database change |
| Step 11, optional documents | Offered, recommended per the playbook | Offered, none recommended | Skipped, unless the user asks |

The other skills read the parts every length keeps, so never drop them: the Tasks and their fields, the Steps with Files and Verify, Acceptance coverage, the sync commands and deploy order, Open questions and the task-chat prompts.

- **Tasks:** one per Jira child issue, in Jira rank order. A ticket without children is a single Task with its own key. When the children came from `devflow-backlog`, they're the starting point: take each one's Outcome, Delivers and Depends on into its Task, and change the breakdown only through a step 7 finding the user agreed to in step 8. Changing the issues in Jira stays the user's call: give them the text, or follow `devflow-split` for a split. For each Task, fill in:
  - the branch name and repos;
  - the **Outcome**: one sentence on what the merged change achieves;
  - the **Review focus**: what a reviewer should look at hardest;
  - **Depends on**, with the dependency type from the conventions: `T1 (merged)`, `T1 (deployed)` or `D3 (decision)`.

  Each Task must be mergeable and deployable on its own once its dependencies are met. Don't split work by coding phase (e.g. "types", then "logic", then "UI") when the pieces can't ship separately.
- **Steps:** break each Task into Steps. Each Step:
  - is a coherent change that leaves the code compiling;
  - names its main files;
  - says how to verify it: type-check, a specific test, or a method from the profile's *Verify methods*, such as a test environment or a UI check.

  Small Tasks get 1–2 Steps and large ones up to 5–6. If a Task needs more than 6 Steps, or would be easier to review as separate features, backend/frontend changes or packages, note it under "Risks". In step 12, offer to split it.
- **Tests:** writing new tests and updating existing ones is the last Step. The exception is when a test is the way to verify a Step, for example pure logic or a mapper. Then the test belongs to that Step.
- **Acceptance coverage:** copy the acceptance criteria from Jira, add any you derive and mark them `(derived)`. Map each one to the Task and Step that deliver it, and to how it's verified. A criterion without a Task is a gap: add a Step, or ask.
- **Contracts, database and type sync:** always fill in this section, writing "None" for the parts that don't apply.
  - Put each sync command into the Step that changes the contract, in its text or its Verify line. A contract change isn't done until the consumers' types are regenerated.
  - Order the Steps so the producer changes before the consumer (e.g. `api` before `web`).
  - List migrations that aren't safe to roll back, and contract changes that aren't backwards compatible, under "Risks".
- **Rollout and observability:** the feature gate, the release files from the profile's *Release files*, the rollout order and the rollback, and how to tell in production that it works (a log line, a metric, a repro). Write "None" for the parts that don't apply.

## 10. Review the plan

Skip this step for a Brief plan without a contract or database change.

Launch one general subagent on the review model (see "Models" in the conventions) with the brief in [plan-reviewer-brief.md](plan-reviewer-brief.md), filled in with the absolute paths of the plan, `ticket-snapshot.md`, `decisions.md` and `ticket-review.md` (if it exists), the profile (if there is one), the kind of work and the repo paths. Don't pass your own opinion of the plan. Without a general subagent, review the plan yourself against the brief, and say in the summary that the review wasn't independent.

When it returns:
1. Check each finding against the plan and the code. Drop the ones that are wrong.
2. Fix the clear ones in the plan straight away.
3. For findings that need a decision, ask with the question tool and log the answers in `decisions.md` (`during Plan review`).
4. Tell the user in two or three lines what the review found and what you changed.

## 11. Offer optional documents

Skip this step for a Brief plan, unless the user asks for a document. For a Standard plan, offer them without recommending any.

Decide which of the three documents would actually help with this ticket, and offer only those, in one question form with one Yes/No question per document (`Yes` / `No`). Mark the ones the playbook recommends with `(Recommended)` on `Yes`. Skip the step entirely if none would help.

| Document | Offer when | Template |
|----------|-----------|----------|
| `code-flow.md`: how the code flows today and what changes, with diagrams and how the packages collaborate | The change spans more than one package or service, or the flow isn't obvious from a couple of files | [templates/code-flow.md](templates/code-flow.md) |
| `platform-<platform>.md`: how the feature works on an external platform (its API and its own UI) | The profile lists the platform under *External platforms*, and the ticket depends on its behavior: fields, enums, limits, validation, API endpoints | [templates/platform.md](templates/platform.md) |
| `product-current.md`: how the feature works in the product today, or how to reach it once built | The ticket changes an existing user-facing feature, or adds a new one the user needs to find and test | [templates/product-current.md](templates/product-current.md) |

**Flow document:** in "Current flow", add short code excerpts under "Key code" for the few places that explain the flow or that the ticket changes. Copy them from the current code, not from memory, and mark the lines that will change with the Step that changes them.

**Platform document:**
- If the ticket doesn't name the platform, ask, with the platforms from the profile's *External platforms* as options.
- Start from the platform docs findings of step 7, if it checked them.
- Sources, in order of preference:
  1. The platform's official API docs and product help, as the profile lists them.
  2. How the repo that integrates with the platform already calls its API (the profile's *Repos by role*).
- Use the web tool. If a docs page needs JavaScript to render, use the browser. Cite every source.

**Product document:**
- Find the UI entry point in the frontend repo (routes, navigation, feature gates) and describe the click path.
- For a new feature, describe how to access it after implementation: the feature gate, the account or setup it needs, and the click path.

## 12. Hand off

1. If a Task is flagged as too large, ask: `Split T<n> now (Recommended)` or `Keep it as one Task`. If the user chooses to split, follow [the split skill](../devflow-split/SKILL.md) in this chat, then continue here.
2. Fill in the plan's "Starting a task chat" section with one ready-to-paste prompt per Task. Use the plan file's absolute path, with `<tickets_dir>` expanded. Give each Task its recommended model, chosen as "Models" in the conventions describes.
3. Reply with:
   - a short summary of the plan: the kind of work, the length, the Tasks and the number of Steps in each, and the open Task-level questions;
   - if the ticket was checked, its verdict and the number of suggested improvements, with a reminder that the suggested text in `ticket-review.md` is ready to copy into Jira;
   - for a Standard or Brief plan, one line saying that re-running `devflow-tech-design` on the ticket can expand it;
   - links to every file created;
   - the decisions logged with `Level: Product`, if any, and, if `devflow-roadmap` is installed, `/devflow-roadmap decisions <KEY>` to add them to the roadmap;
   - the prompt for the first Task whose dependencies are met and its recommended model, with a note to open a new chat, pick that model and paste the prompt.
4. Look at the plans of the other ticket folders in `<tickets_dir>`, reading only the local files. If any have every Task `Committed` or `Split`, add one line: "<n> other ticket folders may be finished; `devflow-close` can check them and delete or archive them."
5. Don't start implementing in this chat.
