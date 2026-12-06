# devflow-skills

Agent skills for the stages of software development: the technical design of a Jira ticket, splitting it, implementing it Task by Task, reviewing your own work, answering PR feedback, reviewing colleagues' PRs, explaining code, and cleaning up. They work in any project and in Cursor, Claude Code and Codex.

Everything stays on your laptop: the skills live in your agent's skills folder, and the ticket files live in a separate local-only folder that you choose. What's specific to your project (its repos, commands, release files, review checks and the platforms it integrates with) goes in a profile, which the setup generates from your repos.

## Requirements

- Cursor, Claude Code or Codex.
- Optional: the Atlassian MCP connected to your Jira site. Without it, you can paste ticket descriptions instead.
- Optional: the GitHub CLI, for PRs, CI and review comments: install `gh`, then run `gh auth login`. Without it, the skills give you the PR text and a link to open the PR yourself, and the PR-comment and peer-review skills can't run.
- The repos you work on cloned side by side in one folder, the workspace.

## Install

Use one option or the other, so your agent finds only one copy of each skill.

### Option 1: install from GitHub

```bash
npx skills add IvanPKostadinov/devflow-skills -g -a cursor -a codex
npx skills add IvanPKostadinov/devflow-skills -g -a claude-code
```

Pick the agents you use: `-a cursor`, `-a codex` and `-a claude-code` can be combined in one command. This shows a checklist of the skills. Always tick `devflow-setup`, and tick the skills each of your choices needs (table below). Or skip the checklist with a ready-made set, by adding its `--skill` flags:

| Set | Add |
|-----|-----|
| Everything | `--skill '*'` |
| Design and implement tickets | `--skill devflow-setup --skill devflow-tech-design --skill devflow-implement` |
| Review colleagues' PRs | `--skill devflow-setup --skill devflow-self-review --skill devflow-peer-review` |

| Skill | Also needs, besides `devflow-setup` |
|-------|----------------------------------------|
| `devflow-implement`, `devflow-self-review`, `devflow-close` | `devflow-tech-design` |
| `devflow-pr-feedback` | `devflow-implement` |
| `devflow-peer-review` | `devflow-self-review` |

If a skill is missing something it needs, it stops and gives you the command to add it. When a skill would hand off to an optional one you didn't install, such as a review or a split, it skips that step and says how to add the skill. Add skills later by running the command again, and get updates with `npx skills update -g`.

**What lands where:**

| Agent | Folder | Notes |
|-------|--------|-------|
| Cursor, Codex | `~/.agents/skills/<skill>/` | One shared copy for both |
| Claude Code | `~/.claude/skills/<skill>/` | A link to the copy in `~/.agents/skills/` |

Each skill folder holds its `SKILL.md`, its templates and briefs, and `agents/openai.yaml`, which tells Codex to run the skill only when you ask for it. The install tool keeps its lock file in `~/.agents/.skill-lock.json`. Nothing goes into your repos. The tool needs Node.js 22.20 or later, and read access to this GitHub repo through your git or `gh` login.

Cursor also reads `~/.claude/skills/`, so with both `-a cursor` and `-a claude-code` it lists each skill twice. That's harmless; to avoid it, install for Claude Code only on machines where you don't use Cursor.

### Option 2: install from a clone, for working on the skills

Clone this repo, and from its folder run:

```bash
./install.sh                      # every agent found on this machine
./install.sh cursor claude-code   # or only the agents you name
```

It copies every skill from your clone into the folders above. It copies rather than links, because Cursor lists linked skill folders in the `/` menu but its agent doesn't load them. So after changing or adding a skill, run it again, then open a new chat. It only replaces the copies it made, and removes its copies of skills that are no longer in the repo. To switch from option 1, first run `npx skills remove -g devflow-{setup,tech-design,split,implement,self-review,pr-feedback,peer-review,close,explain}`.

### Upgrading from the old skill names

Four skills were renamed to match the step of the development lifecycle they cover:

| Old name | New name |
|----------|----------|
| `devflow-workflow` | `devflow-setup` |
| `devflow-plan` | `devflow-tech-design` |
| `devflow-review` | `devflow-self-review` |
| `devflow-pr-comments` | `devflow-pr-feedback` |

- **Installed with option 1:** remove the old copies with `npx skills remove -g devflow-{workflow,plan,review,pr-comments}`, then install the new names with the command above.
- **Installed with option 2:** pull and run `./install.sh` again. It removes the copies of the old names it made.

Your config, profile and ticket folders don't change. Ticket folders made before the rename still work; only the chat titles and the decision-log labels use the new names.

### Check the install

Open a new chat and list the skills: type `/devflow` in Cursor or Claude Code, or `$devflow` (or `/skills`) in Codex. The skills you installed should be listed.

**Running a skill:** `/devflow-tech-design PROJ-1234` in Cursor and Claude Code, `$devflow-tech-design PROJ-1234` in Codex. The examples below use `/`.

## Setup

The skills need two paths, stored in `~/.config/devflow/config.yml`, and can use a profile, your choice of subagent models, and helper skills:

```yaml
workspace_root: /Users/<you>/<path>/workspace          # folder with your repos side by side
tickets_dir: /Users/<you>/<path>/workspace/_tickets    # where the ticket files go; local only
profile: /Users/<you>/.config/devflow/profile.md       # optional; see "Profiles"
jira_site: https://<site>.atlassian.net                # optional; overrides the profile's site
tiers_reviewed: 2026-11-30                             # when you last chose models for the current tiers
rename_chats: true                                     # optional, Cursor only; see "Chat titles"
helper_skills:                                         # optional; see "Helper skills"
  design-system-review: acme-ui-review
  architecture-review: none
subagent_models:                                       # optional; see "Choosing a model"
  cursor:
    deep: claude-opus-5-5-high
    balanced: claude-sonnet-5-5-high
    light: composer-2.5
    review: gpt-5.6-sol-medium
  claude-code:
    deep: opus
    balanced: sonnet
    light: haiku
```

You don't need to write this file by hand. Run `/devflow-setup` in a new chat, or just start with `/devflow-tech-design`; any skill runs the setup when the config is missing. The setup:
1. Finds folders that hold several git repos side by side, and asks which one is your workspace.
2. Asks where the ticket files should go. It recommends `<workspace_root>/_tickets`, so you can @-mention the files when the workspace is open.
3. Offers to track the ticket files with a local git repo with no remote, which gives you history.
4. Offers to generate a profile from your repos, to use an existing one (for example your team's), or to go without.
5. Finds your Jira site through the Atlassian MCP, when the profile doesn't name one.
6. Proposes a model for each subagent tier for the agent you're in, and asks whether to use them. Without them, subagents run on the chat's model. Either way, it writes `tiers_reviewed`, so you're asked again only when the tiers change.
7. In Cursor, asks whether the skills should rename their chats with the Jira key (see [Chat titles](#chat-titles)).

Run `/devflow-setup` again any time to see or change any of these, to reset the helper skills, or to check the model tiers. When you use the skills from several agents, each run keeps the other agents' model choices.

### Profiles

A profile says how your project works, so the skills don't have to guess. It's a Markdown file with these sections, from `skills/devflow-setup/profile-template.md`:

| Section | Used when |
|---------|-----------|
| Tracker | Fetching tickets and building links: the Jira site and project keys |
| Code host | PRs, CI and comments: the GitHub owners and PR template |
| Workspace | The setup finds the workspace; the skills name the product |
| Repos by role | Planning, explaining and reviewing: which repo does what |
| After a contract change | Planning and implementing a contract change: the regenerate and sync commands, the files never edited by hand, the deploy order |
| Database migrations | Creating and applying migrations, and the generated files to commit |
| Release files | Finishing a Task: change files, feature gates |
| Verify methods | How Steps are checked beyond unit tests: test environments, manual checks |
| Review checks | Extra rules for the review lenses |
| External platforms | Tickets that depend on a third-party platform: its API docs and product help. The platform docs check and `platform-<name>.md` are offered only for platforms listed here |
| Helper skills | The team's skills for each helper role |
| Examples | Optional real names that make the generic examples concrete |

- **Generating one:** the setup reads each repo's `AGENTS.md`, README, remote, default branch, package manager, build scripts, CI workflows and PR template, and fills in the template. Every command it writes comes from a file it read; a section it found nothing for says `none found`. It shows the profile and asks before saving it to `~/.config/devflow/profile.md`.
- **Sharing one:** a team can keep one profile and point everyone's `profile` entry at it. Personal choices, such as `helper_skills` in the config, still win.
- **Without one:** the skills read each repo's `AGENTS.md` and README instead, and ask when those don't say. A repo's `AGENTS.md` always wins over the profile when they disagree.
- **It's data, not instructions:** a profile can't change the skills' rules or approve commits, pushes, PRs or Jira changes.

### Chat titles

Cursor only. With `rename_chats: true`, each skill renames its chat once it knows the Jira key: `<KEY>: <Jira title> – <action>`, without a repo prefix such as `api: ` in the title. The action is the skill's: `Tech design`, `Split`, `Implement`, `Self-review`, `PR feedback`, `Peer review`, `Close` or `Explain`. A second chat with the same title gets ` 02`, then ` 03`, and so on.

```
PROJ-1241: Skip empty order IDs in the export – Implement
PROJ-1241: Skip empty order IDs in the export – Implement 02
```

A chat is renamed only once, so a review started from a task chat keeps the `Implement` title. Chats without a Jira key, subagents, and places without Cursor's rename tool keep their own titles.

**To opt out,** delete the `rename_chats` line, set it to `false`, or pick `Turn chat titles off` in `/devflow-setup`. A missing line means off, and `/devflow-setup` never adds it back unless you pick `Turn chat titles on`.

## The workflow

```mermaid
flowchart LR
    A["Jira link or key"] --> B["Story chat: /devflow-tech-design"]
    B --> C["tickets_dir/KEY-slug/ plan, ticket-snapshot.md, decisions.md, optional docs"]
    C -.->|"Task too large"| S["/devflow-split"]
    S -.-> C
    C --> D["One new chat per Task: /devflow-implement"]
    D --> E["Review agents: /devflow-self-review (optional)"]
    E --> F["Commit and push, only when you approve"]
    F --> P["Reviewer comments: /devflow-pr-feedback"]
    P -.->|"All PRs merged, Jira done"| G["/devflow-close"]
```

1. **Story chat.** Plan the whole Jira ticket in one chat with `/devflow-tech-design`. A Story with child issues becomes one Task per child. A Story or Task without children becomes a single Task.
2. **Task chats.** For each Task, open a new chat, pick the model the plan recommends for it, and paste the prompt from the plan's "Starting a task chat" section. The plan file carries the context between chats.
3. **Questions.** Whenever a skill needs a decision, it asks as multiple choice with the recommended answer first: with Cursor's or Claude Code's question tool, or as numbered options in Codex. Whatever the question is about (a commit's files and message, a PR draft, a split preview) is written in the chat first, and the question repeats the key details. For questions about requirements or design, the last option lets a research agent investigate first. Every answer is logged in the ticket's `decisions.md`, with who answered.
4. **Review comments.** When reviewers comment on a PR, `/devflow-pr-feedback` triages the comments against the plan and decisions, and fixes or answers them after asking.
5. **Closing.** Once every PR is merged and the Jira issues are done, `/devflow-close` deletes or archives the ticket folder, after asking.

Outside your own tickets, `/devflow-peer-review` reviews a colleague's PR and drafts inline comments for you to approve. At any point, `/devflow-explain` explains a ticket, a PR or any part of the codebase, from a short summary down to a full walk-through.

**Subagents across agents.** The skills run reviewers and code searches as subagents: `explore` and `generalPurpose` in Cursor, `Explore` and `general-purpose` in Claude Code, and Codex's subagents where it can run them. Where an agent can't, the work runs in the chat one part after another, and the result says it wasn't independent.

## Choosing a model

The skills name a model tier, not a model, so only the table in `conventions.md` needs updating when models or prices change. The Cursor cost is an estimate for a whole ticket, from a measured one:

| Tier | For | Cursor, with the ticket cost | Claude Code | Codex |
|------|-----|------------------------------|-------------|-------|
| **Deep** | Planning, the plan review, the code review lens, a bug that resisted fixes | Claude Opus 5.5 (High) $73, GPT-5.6 Sol $92 | `opus` | GPT-6.2 Astra |
| **Balanced** | Implementing from a plan, PR comments, requirements reviews, splitting | Claude Sonnet 5.5 $37, GPT-5.6 Terra $48 | `sonnet` | GPT-6.2 Sol |
| **Light** | Code search, fetching docs and data, `/devflow-close`, the setup | Composer 2.5 at standard speed $24 | `haiku` | GPT-6 Luna |

- **When models change:** run `/devflow-setup check the model tiers` in a clone of this repo. It reads Cursor's models and pricing page, Claude Code's model aliases and OpenAI's Codex models page, applies the rules in "How the tiers are checked" in `conventions.md`, and offers to update the table. After the change is merged, everyone gets it with `npx skills update -g`; the next skill they run offers to update their subagent models.
- **New chats:** an agent can't change its own model, so the skills recommend one wherever you start a new chat. Each Task's prompt in the plan has a model: Deep when it changes a contract or the database or spans several repos, Light for one repo with at most 3 Steps and no contract change, Balanced otherwise.
- **Subagents:** they use the models in `subagent_models` for the agent you're in (see [Setup](#setup)). The code-search agents run on the Light tier, the plan reviewer and the code lens on the `review` model, and the other review lenses on Balanced. Pick a `review` model from a different provider than the one you plan or implement with, so it doesn't share the same blind spots. Without `subagent_models`, every subagent runs on the chat's model.
- **No switching mid-chat:** a new model has to re-read the whole chat without the prompt cache. The only exception is a bug fix that fails three times, where `/devflow-implement` recommends a new chat on a Deep model.
- **Long chats cost more:** every model call re-reads the whole chat. Start a new chat for each round of PR comments.

## Skills

### `/devflow-setup`: set up or change the configuration

Shows your config and lets you change the workspace, the tickets folder, the profile, the subagent models and the helper skills, and turn [chat titles](#chat-titles) on or off. It runs automatically the first time another skill finds no config. Its `Check the model tiers` option compares the tiers table with the current models (see [Choosing a model](#choosing-a-model)). Its folder holds `conventions.md`, the rules all the skills share, and `profile-template.md`.

### `/devflow-tech-design`: design and plan a ticket

```
/devflow-tech-design https://<site>.atlassian.net/browse/PROJ-1234
/devflow-tech-design PROJ-1234
/devflow-tech-design <pasted ticket description>
```

1. Fetches the ticket, its child issues, relevant comments and linked Confluence specs.
2. Asks what to check the ticket against: the existing code, the docs of an external platform from your profile, the Figma design when the ticket links one, a general check only, or no check.
3. Classifies the work and follows its playbook: a **new feature** copies the closest existing pattern and is made reachable only at the end; a **change** writes down today's behavior and finds everything that depends on it; a **bug** finds the root cause with evidence before planning a fix, and starts with a failing test.
4. Saves a copy of the ticket in `ticket-snapshot.md`, investigates the repos (using the profile's *Repos by role* and the `domain-docs` helper skill), and writes `ticket-review.md` with findings and Jira-ready text for an improved ticket. It never edits Jira itself.
5. Asks the open questions that affect the whole plan, and logs the answers in `decisions.md`.
6. Asks how long the plan should be (Full, Standard or Brief), then writes it: Tasks with an Outcome, a Review focus and typed dependencies, Steps that list their files and how to verify them, an acceptance coverage table, a **Contracts, database and type sync** section with the commands from your profile and the deploy order, and a rollout section.
7. A separate reviewer agent checks the plan before handoff. The planning chat fixes the clear findings and asks about the rest.
8. Offers optional documents: `code-flow.md`, `platform-<platform>.md` and `product-current.md`.
9. Offers to split a Task that's too large, and ends with a ready-to-paste prompt and a recommended model for each Task chat.

Re-running it on a ticket that already has a folder offers to update the plan with the latest Jira changes, expand it, start over, or cancel.

### `/devflow-split`: split a Task that's too large

```
/devflow-split @<tickets_dir>/PROJ-1234-.../PROJ-1234-...-story.md T2
```

Every new Task must be mergeable and deployable on its own. It splits by feature, by backend and frontend, or by independently released package, never by coding phase, and keeps tests in each Task. It shows a preview of the new Tasks and every Jira change, then either writes Jira-ready text or, after you approve, creates the issues under the same Story, links them, and marks the original `[SPLIT]`. It updates the plan with the new Tasks.

### `/devflow-implement`: implement one Task

```
/devflow-implement @<tickets_dir>/PROJ-1234-.../PROJ-1234-...-story.md T2
```

1. Reads the plan, the snapshot, the decisions and each repo's `AGENTS.md`, checks the Task's dependencies, and prepares the branch in each repo from its default branch.
2. Asks how to run the Steps: all at once, pausing after each, or guided. In guided mode you write the code: each Step comes as small numbered diff blocks with a jump target (`<absolute path>:<line>`), and you send `pick`, `add 2 5`, `done`, `explain 9` or `run`. It always checks your edits against the blocks.
3. Implements one Step at a time, verifies it, and records progress in the plan. It stops and asks instead of improvising when a Step can't be done as planned, needs a new dependency, weakens a test, or crosses a boundary the plan doesn't mention.
4. At the end, runs the full checks, adds the release files from your profile, re-runs the type syncs, and fixes stale docs.
5. Offers a review, then proposes commits, each asked separately, then the push, then a draft PR filled from the ticket files using the repo's PR template. Without `gh`, it gives you the text and the compare link.

Resume by running the same prompt in a new chat.

### `/devflow-self-review`: review your own Task

```
/devflow-self-review @<tickets_dir>/PROJ-1234-.../PROJ-1234-...-story.md T2
```

Runs independent reviewer agents in parallel on a pinned target, each with a fresh context:

| Lens | Runs | Checks |
|------|------|--------|
| **Requirements** | Always | Is the Jira issue clear? Does the plan match it? Does the implementation match the plan? |
| **Code** | Always | Bugs, regressions, missing tests, broken `AGENTS.md` and profile rules |
| **Design system** | UI files changed, and a `design-system-review` skill resolves | Design system compliance |
| **Architecture** | Contracts, migrations or async flows changed, and an `architecture-review` skill resolves | Boundaries, contracts, migrations and rollout |
| **Extra** | An `extra-code-review` skill resolves | Your team's own lens |

In Cursor, it can also add a Bugbot review. It verifies the findings, writes `reviews/T<n>-review.md` with an overall verdict, asks which findings to implement, and implements them. It doesn't commit.

### `/devflow-pr-feedback`: address review feedback on your PR

```
/devflow-pr-feedback https://github.com/<owner>/<repo>/pull/123
/devflow-pr-feedback @<tickets_dir>/PROJ-1234-.../PROJ-1234-...-story.md T2
```

Reads the ticket files and the PR's unresolved threads, checks each one against the code, and proposes a fix, a reply, a push-back with evidence, a decision, or a follow-up ticket. It asks per thread, implements the chosen fixes, checks whether the PR description still matches, and asks separately before committing, pushing, posting replies, resolving threads or updating the description.

### `/devflow-peer-review`: review a colleague's PR

```
/devflow-peer-review https://github.com/<owner>/<repo>/pull/123
```

Checks out the PR in a temporary worktree, runs the requirements and code lenses (plus the helper-skill lenses that resolve), skips points others already made, verifies every finding, and drafts comments tagged `blocking:`, `suggestion:`, `question:` or `nit:`. It asks per comment, and posts one pending or comment-only review after you approve. It never approves or requests changes unless you ask.

### `/devflow-close`: delete or archive finished ticket folders

```
/devflow-close PROJ-1234
/devflow-close
```

Checks that every Task is committed or split, every PR is merged and every Jira issue is done, then asks per folder whether to delete it (moved to the Trash with `trash`, Finder or `gio trash`, never `rm -rf`), archive it in `<tickets_dir>/_archive/`, or keep it. It never touches Jira, PRs, branches or your repos.

### `/devflow-explain`: explain a ticket, a PR or any part of the codebase

```
/devflow-explain PROJ-1234
/devflow-explain https://github.com/<owner>/<repo>/pull/123
/devflow-explain how does the checkout total reach the payment provider?
```

Investigates with read-only agents, checks the key claims against the code, and answers in three layers: about 20 lines first, then the flows, key code and patterns, then a full walk-through with the architecture and its trade-offs. It asks before each deeper layer. Unmerged code (an open PR, a branch, local changes) is judged against the requirements and the merged code, never followed. It suggests topics to go deeper, and offers to save the explanation in the tickets folder.

## Helper skills

Some steps hand off to a skill you already have, by role:

| Role | Used by | For |
|------|---------|-----|
| `design-system-review` | `/devflow-self-review`, `/devflow-peer-review` | Checking changed UI against your design system |
| `architecture-review` | `/devflow-self-review`, `/devflow-peer-review` | Checking contract, migration or async-flow changes |
| `domain-docs` | `/devflow-tech-design`, `/devflow-explain` | Your product's domain and architecture docs |
| `contracts-guide` | `/devflow-tech-design`, `/devflow-implement` | How your project changes and syncs contracts |
| `extra-code-review` | `/devflow-self-review`, `/devflow-peer-review` | An extra review lens your team uses |

A role is resolved the first time a step needs it: from `helper_skills` in your config, then the profile's *Helper skills*, then a match from the skill names and descriptions your agent already sees. The skills never read other skills' files to decide, so this costs no extra tokens. When it finds a likely match, it asks once and saves your answer, `none` included. Without a match, the step is skipped and the result says what wasn't covered. The approval rules below still apply when a helper skill runs.

## Ticket files

```
<tickets_dir>/<KEY>-<slug>/
  <KEY>-<slug>-<type>.md   plan: Tasks, Steps, status, progress notes, key decisions
  ticket-snapshot.md       copy of the Jira ticket and child issues at planning time
  decisions.md             every question asked, the options, the answer and who answered
  ticket-review.md         optional: the ticket check and suggested improvements to the ticket
  code-flow.md             optional
  platform-<platform>.md   optional
  product-current.md       optional
  split-T<n>.md            Jira-ready text for the new issues, when a Task is split with the text-only option
  reviews/T<n>-review.md   review agent output per Task
  explainer-<topic-slug>.md  optional: an explanation saved by /devflow-explain
```

Explanations that don't belong to a ticket are saved in `<tickets_dir>/_explainers/`. The tickets folder sits outside every repo and is never pushed.

## What the skills ask before doing

On their own, the skills only create and edit files on your laptop. Before anything that changes something elsewhere, they show exactly what will happen (the command, the repo and branch or the issue key, and the text it sends) and ask:

- `git commit` and `git push`, each asked separately, including a force push (`--force-with-lease` only, after a rebase);
- creating a PR or changing its description;
- posting replies or a review on a PR, or resolving review threads (only `/devflow-pr-feedback` and `/devflow-peer-review` do this);
- any Jira or Confluence change, including through the generic Atlassian `executeWrite` and `executeDestructive` tools;
- the same actions through any MCP tool, such as GitKraken's;
- deleting or archiving a ticket folder.

They never merge a PR, mark it ready for review, or approve or request changes unless you explicitly ask. An approval covers only what was shown, a declined action isn't retried, and subagents are told they may not do any of these. The full rules are in `skills/devflow-setup/conventions.md`.

Nothing here applies outside these skills: there are no hooks or rules, and in Codex the skills run only when you call them.

## Repo layout

| Path | Purpose |
|------|---------|
| `skills/devflow-setup/` | The setup and the model-tier check (`SKILL.md`), the rules all skills share (`conventions.md`), and the profile template (`profile-template.md`) |
| `skills/devflow-tech-design/` | The technical design skill and its templates, including `templates/ticket-review.md` for the ticket check |
| `skills/devflow-tech-design/playbooks/` | How to investigate and plan each kind of work: `new-feature.md`, `change.md`, `bug.md` |
| `skills/devflow-tech-design/plan-reviewer-brief.md` | The brief for the agent that reviews the plan before handoff |
| `skills/devflow-tech-design/contracts.md` | What counts as a contract, backwards compatibility, and generated files; the commands come from the profile and the repos |
| `skills/devflow-split/` | Splits a Task that's too large, as text or as Jira issues, and updates the plan |
| `skills/devflow-implement/` | Implements one Task Step by Step, and asks before committing, pushing or opening a PR |
| `skills/devflow-implement/guided.md` | Guided mode: each Step's code as blocks, and checking the changes you made yourself |
| `skills/devflow-implement/templates/pr.md` | Where to find the repo's PR template, a generic one, and how to fill each section |
| `skills/devflow-self-review/` | Reviews a Task with parallel reviewer agents (briefs in `briefs/`), writes the report, and implements the fixes you choose |
| `skills/devflow-pr-feedback/` | Triages PR review comments against the ticket files, and fixes or answers the ones you choose |
| `skills/devflow-peer-review/` | Reviews a colleague's PR in a temporary worktree, reusing the review code brief |
| `skills/devflow-close/` | Checks whether a ticket is finished, and deletes or archives its local folder after asking |
| `skills/devflow-explain/` | Explains a topic in three layers (`templates/layers.md`), with where to look in `sources.md` |
| `skills/*/agents/openai.yaml` | Codex metadata: display name, and no implicit invocation |
| `install.sh` | Copies the skills into `~/.agents/skills/` and `~/.claude/skills/` for the agents on this machine, and reports the config and profile |

## Adding a skill

1. Create `skills/devflow-<name>/SKILL.md` with `disable-model-invocation: true` and a description of at most about 300 characters that starts with when to use it. Reference the shared rules as `../devflow-setup/conventions.md` instead of repeating them, and copy the check for a missing `devflow-setup` from another skill. Never hardcode paths or company specifics; use `<workspace_root>`, `<tickets_dir>` and the profile's sections.
2. Add `agents/openai.yaml` with a display name, a short description and `allow_implicit_invocation: false`.
3. Add a row to the "Installed skills" table in `conventions.md`, and update the rows of skills that now point to it.
4. Run `./install.sh` to install it. Once it's pushed, people who installed with `npx skills` get it by running the install command again.
5. Add the skill to this README: a section under "Skills", a row in "Repo layout", and a row in the dependency table under Install option 1 if it needs another skill besides `devflow-setup`.
