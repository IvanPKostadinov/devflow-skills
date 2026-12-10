---
name: devflow-implement
description: Use when the user runs /devflow-implement or $devflow-implement with a plan file and a Task id such as T2. Implements the Task Step by Step (all at once, pausing, or guiding the user), verifies and records progress, offers a review, and asks before committing, pushing or opening a PR.
disable-model-invocation: true
---

# Implement a Task from a ticket plan

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the naming, the question format, the decisions log and the git rules used below.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

The input is a plan file and a Task id, e.g. `@<tickets_dir>/PROJ-1234-.../PROJ-1234-...-story.md T2`.

- No plan given: list the plan files under `<tickets_dir>` and ask which one.
- No Task given: ask which one, listing the Tasks that aren't Committed.

Track progress with this checklist:

```
- [ ] 1. Load the context
- [ ] 2. Prepare the branches
- [ ] 3. Choose how to run the Steps
- [ ] 4. Implement the Steps
- [ ] 5. Finish the Task
- [ ] 6. Offer a review
- [ ] 7. Commit and push, only when approved
```

## 1. Load the context

1. Read, from the ticket folder:
   - the plan: the whole file, so you know the Approach, Key decisions and Risks, not only your Task;
   - `ticket-snapshot.md` and `decisions.md`.

   Then rename the chat with the Task's key and title, as "Chat title" in the conventions describes, with the action `Implement`.
2. Read `code-flow.md`, `platform-*.md` and `product-current.md` when they exist and the Task touches what they describe.
3. Read the `AGENTS.md` of every repo the Task touches. Its rules on commands, change files, copy changes and conventions override this skill's defaults.
4. Check the Task's state:
   - **Depends on:** check each dependency by its type (see the conventions):
     - `(merged)`: the other Task's branch is merged into the default branch (`git branch -r --merged origin/<default>`, or `gh pr view <branch> --json state`).
     - `(deployed)`: ask the user; you can't see deploys.
     - `(decision)`: the decision is logged in `decisions.md`.
     - Plans written before these types existed name only the Task: treat it as `(merged)`.

     If a dependency isn't met, tell the user what's missing and ask whether to continue anyway.
   - Some Steps are already checked: resume from the first unchecked Step. Read the Task's progress notes and the current diff (`git status`, `git diff`) first. If the notes say guided mode, keep it, and follow "Resuming" in [guided.md](guided.md).
   - Status is Committed: say so and ask what's needed (follow-up changes, review only, or nothing).
   - The plan's "Open questions" table has open questions for this Task: note which Step each one blocks.
5. Before writing any code, give a short recap: the Task, its Outcome, its Steps, the repos and branches, the open questions, and anything from Risks that affects it. If the plan's "Starting a task chat" recommends a model tier for this Task and you aren't on that tier, say so in one line (a lower tier risks quality, a higher one costs more), and carry on.
6. If the Task's **Status** is `Split`, stop and point to the Tasks it was split into.
7. If the Task has more than 6 Steps, or combines independent features, backend and frontend changes, or separately released packages, ask: `Split it first (Recommended)` or `Implement it as one Task`. To split, follow [the split skill](../devflow-split/SKILL.md), then continue with the first new Task that isn't blocked.

Plans written by an older version of the planning skill may lack some sections (Outcome, Acceptance coverage, Open questions, Rollout and observability). Treat a missing section as empty; don't add it.

## 2. Prepare the branches

For each repo the Task touches, using the branch from the plan:

1. Run `git status`. If there are uncommitted changes that don't belong to this Task, stop and ask: `Stash them and continue`, `Continue on top of them`, or `Cancel`.
2. If the branch exists locally or on `origin`, check it out (and pull if it tracks a remote).
3. Otherwise `git fetch`, then create the branch from the default branch (see "Code host" in the conventions).
4. Report which branch each repo is on.

## 3. Choose how to run the Steps

Ask with the question tool:
- `Run all Steps, stopping only if I'm blocked or need a decision`
- `Pause after each Step so you can review before I continue`
- `Guide me: show the code for each Step, and I add it myself or pick blocks for you to add`

Recommend running all Steps when the Task has 1–3 Steps in a single repo, and pausing after each otherwise. Note the choice in the Task's progress notes, with the model this chat runs on (see "Models" in the conventions). In guided mode, read [guided.md](guided.md) now, and follow it wherever this skill changes code.

## 4. Implement the Steps

At the start, set the Task's **Status** in the plan to `In progress`. Then, for each Step:

1. **Answer what blocks it first.** If an open question in the plan blocks this Step, ask it now, following the question format. Log the answer in `decisions.md` and mark the question `Answered (D<n>)` in the plan.
2. **Implement only that Step.** Follow the existing patterns in the code and the repo's `AGENTS.md`. In guided mode, show the code as blocks and check the user's edits, following [guided.md](guided.md), instead of editing yourself.
   - If the Step changes a contract or the database, run the commands from the plan's "Contracts, database and type sync" section: regenerate types, copy shared files, run migrations.
   - Never edit generated or copied files by hand, such as those the profile's *After a contract change* lists, or `*.generated.ts`. When the `contracts-guide` helper role resolves (see "Helper skills" in the conventions), follow it for the contract change.
   - If you find a contract or database change the plan missed, add it to that section and tell the user.
   - Don't refactor unrelated code, but don't choose a brittle patch just to keep the diff small.
3. **Stop and ask** before going on, offering an updated Step as the recommended option, when:
   - the Step can't be done as planned (wrong assumption, missing piece);
   - it needs a new dependency (npm package, service, infrastructure);
   - it needs deleting an existing test, or weakening it (fewer assertions, skipped cases, looser matchers);
   - it changes a type, interface or contract beyond what the plan names;
   - it crosses a boundary the plan doesn't mention: another service, an API, auth, the database, a background job, the deploy order;
   - it touches noticeably more files or repos than the plan lists;
   - the ticket or the plan is ambiguous about the intended behavior.

   Log the answer in `decisions.md` (`during T<n> S<n>`), then update the Steps in the plan. If the remaining work has grown past 6 Steps, also offer to split the rest with [the split skill](../devflow-split/SKILL.md).
4. **Verify** with the Step's "Verify" line, plus type-check and lint for the packages you touched, following "Checks" in the conventions.
   - If verification fails, fix it (in guided mode, as a new block). If it still fails after two focused attempts, stop and report what's failing and what you tried.
   - **Bugs:** if the fix doesn't make the reproduction from S1 pass after the third attempt, stop. The root cause in the plan is probably wrong. Report what you tried, and offer to re-investigate with the plan skill's [bug playbook](../devflow-tech-design/playbooks/bug.md) before any further fix. If you aren't on the Deep tier, recommend doing that in a new chat on a Deep model; the plan and the progress notes carry the context.
   - Manual checks (test environments from the profile's *Verify methods*, UI checks, Figma behind a login): ask the user to do them or to take over the browser. Never mark them as passed yourself.
5. **Record progress in the plan** before moving on:
   - check the Step's box;
   - add a progress note: `- YYYY-MM-DD S<n>: <what was done>. Files: <main files>. Verified: <how, result>, at tree <id>. <anything surprising or left over>`
6. **Pause or continue:**
   - **Pause mode:** summarize the Step in two or three lines, then ask: `Continue with S<n+1>: <title>`, `Let me review first; I'll say when to continue`, `Change the remaining Steps`, `Run all remaining Steps without pausing`.
   - **Guided mode:** pause after every Step, as [guided.md](guided.md) describes.
   - **Run-all mode:** go on to the next Step. Stop anyway for questions, verification you can't fix, manual checks, and scope changes.

## 5. Finish the Task

1. Run the full checks for every package or service you touched: type-check, lint and tests, using the commands from the repo's `AGENTS.md`. Skip the ones that already passed at the current tree, as "Checks" in the conventions describes. After the last Step, that usually leaves only the tests the Steps didn't run, and the checks for packages a later Step changed again. Record the result as a progress note.
2. Check the release requirements in the profile's *Release files* and in each repo's `AGENTS.md` (for example a change file per changed package), and add anything missing.
3. Check the plan's "Contracts, database and type sync" section against the diff:
   - every sync command has been run;
   - generated files are up to date and staged where the repo expects them committed (the profile's *After a contract change* and *Database migrations* name them);
   - copied types match the producer's branch: re-run the sync command and confirm it produces no diff.
4. **Check for stale docs.** For each repo, look at the docs that describe what the diff changed: `AGENTS.md` (root and in the changed packages), the package `README.md`, and docs next to the changed code. Look for commands, scripts, paths, file names and documented behavior that are no longer true. Fix mechanical updates, such as a renamed path or script, as part of this Task. For anything that needs judgment, propose the edit and ask. Write "Docs: no updates needed" in the progress notes when nothing is stale.
5. **Record the code decisions.** For each entry in `decisions.md` with `Level: Code` that this Task settled, add it where the repo's `AGENTS.md` keeps decisions (e.g. a `DECISIONS.md` file or an ADR folder), as part of this Task's changes: one line or a short entry, with the reason. Propose the text and ask. If the repo has no such place, say so, and leave it in `decisions.md`.
6. Tick the acceptance criteria in the plan that this Task now satisfies, in the "Acceptance coverage" table (or the acceptance criteria list in older plans).
7. Set the Task's **Status** to `Done`.
8. Summarize: what changed per repo (`git diff --stat`), how it was verified, anything left for later, and the deploy order from the plan.

## 6. Offer a review

Ask: `Run a review agent on this Task (Recommended)` or `Skip the review`.

If yes, follow [the review skill](../devflow-self-review/SKILL.md), in the `devflow-self-review` folder next to this one. It runs independent reviewer agents in parallel, asks which improvements to implement, and fixes them in this chat. Then continue with the commit step. If review fixes changed code, re-run the checks from step 5 first, skipping those the review already ran after its last fix at the current tree.

## 7. Commit and push, only when approved

Never commit, push or open a PR without asking, and ask separately for each. Plan the commits as if the repo merges PRs with merge commits, so every commit on the branch could end up in the default branch's history.

1. **Plan the commits** for each repo, using only this Task's changes:
   - **One commit** for small or tightly coupled changes.
   - **Consider a split** when the repo's diff spans more than 2 Steps or about 10 files, or mixes generated or contract files with code. Ways to split:
     - **By Step:** one commit per plan Step. Usually the best split: each Step was planned to leave the code compiling, and the progress notes list its files.
     - **By concern:** contract and generated files (regenerated types, copied shared files), then logic, then UI.
     - **Logic, then tests:** offer it, but don't recommend it. It leaves commits that change behavior without tests, which makes `git bisect` and reverts harder. Recommend instead keeping each change's tests in its commit, with only cross-cutting test updates (fixtures, snapshots, shared test helpers) in a final commit.
   - **Every commit must build:** order them producer before consumer, and never leave a commit with type errors.
   - **Split by whole files** where possible. If one file's changes belong to two commits, stage part of it as a patch (`git diff <file>` → keep the hunks for this commit → `git apply --cached`). If the hunks can't be cleanly separated, keep that file in one commit and say so.
2. **Propose** the commits for each repo, written in the chat as a table, not only in your thinking:
   - the repo and branch;
   - one row per commit: the message on a single line (`<KEY>: <change>; <change>`), every file path, and the Steps it comes from.

   Then ask, repeating the repo, the number of files and the message in the question, e.g. `Commit 6 files in api as "<message>"?`:
   - for a split: `Commit as split (Recommended)`, `One commit instead`, `Change the split or the messages`, `Don't commit yet`;
   - for one commit: `Commit as proposed (Recommended)`, `Split into several commits`, `Change the message`, `Don't commit yet`.
3. **Commit**, in the proposed order:
   - Stage each commit's files by path, never with `git add -A`.
   - Never stage anything from `<tickets_dir>`.
   - Never bypass hooks with `--no-verify`. If a pre-commit hook fails, fix the cause, show what changed, and ask again.
   - In a split, type-check each commit except the last one on its own, for the touched packages. The working copy still holds the later commits' changes, so first set them aside with `git stash push --include-untracked`, run the type-check, then `git stash pop`. If the pop reports a problem, stop and tell the user; the changes are still in the stash. The last commit's tree is the one step 5 checked, so it needs no type-check. If a type-check fails, undo that commit with `git reset --soft HEAD~1`, move the missing files into it, and tell the user what changed in the split.
   - Commit only what was approved. If the staged files or a message no longer match the proposal (for example, a pre-commit hook reformatted files), show the difference and ask again.
4. **Record:** set the Task's **Status** to `Committed`, and add every commit's hash and message to the progress notes.
5. **Check the branch before pushing**, in each repo:
   - Never push the default branch.
   - Run `git fetch`, then `git rev-list --count HEAD..origin/<default>`. If the branch is behind, say by how many commits and ask: `Rebase onto origin/<default> and re-run the checks (Recommended)`, `Merge origin/<default> and re-run the checks`, `Push as it is`. After a rebase or merge, re-run the checks from "5. Finish the Task" before pushing, for the packages that both this Task and the incoming commits changed: note `git merge-base HEAD origin/<default>` before rebasing, and list the incoming files with `git diff --name-only <that merge-base> origin/<default>`. When they share none, re-run only the type-check of the touched packages, and say that CI runs the rest.
6. **Push:** ask separately, with the exact command written in the chat and in the question: `Push the branch` or `Don't push yet`. Push with `git push -u origin <branch>`. If a rebase rewrote a branch that's already on `origin`, the push needs `git push --force-with-lease origin <branch>`: say so and why in the question. Never use `--force`.
7. **PR:** after pushing, follow "Open the PR" below.
8. **Hand off:** end with the prompt for the next Task that isn't Committed and its recommended model, from the plan's "Starting a task chat" section. Remind the user to open it in a new chat. Mention that once reviewers comment on the PR, `devflow-pr-feedback <PR link>` triages and addresses the comments, in a new chat on the Balanced tier, and that if a check fails on the PR, `devflow-pr-checks <PR link>` finds out whether the change caused it, also in a new chat on the Balanced tier. If every Task is now `Committed` or `Split`, there's no next Task: say instead that once all PRs are merged and the Jira issues are done, `devflow-close <KEY>` can delete or archive the ticket folder, on the Light tier.

### Open the PR

1. **Choose the tool**, once per chat:
   - `gh`, when `gh auth status` succeeds;
   - otherwise the GitKraken MCP's `pull_request_create` tool, if it's available;
   - otherwise give the user the title and description to paste, and the code host's compare URL (see "Code host" in the conventions). Suggest installing `gh` and running `gh auth login` for next time.
2. **Check for an existing PR** with `gh pr view <branch> --json url,state,isDraft,body`. It fails when there's none.
   - **A PR exists:** don't create another one. Give its link, and say the push updated it. If the scope changed, offer to update its description: draft it as in point 3, show it, ask, then run `gh pr edit <branch> --body-file <file>`.
   - **No PR:** continue.
3. **Draft the title and description:**
   - Title: `<KEY>: <Task title>`, dropping any repo or package prefix from the Task title, as described under "PR title" in the conventions.
   - Description: follow [templates/pr.md](templates/pr.md). It uses the repo's own PR template when there is one (in `.github/`, the repo root or `docs/`), and a generic template otherwise. Both are filled from the ticket files.
   - Tick a checkbox only when the ticket files show it's true. Never tick "manually tested" for checks the user hasn't confirmed.
4. **Show the draft in chat**, as visible text before the question: the repo, base and head branch, the title, and the full description in a code block. Then ask, naming the repo and the title in the question: `Create the draft PR as written (Recommended)`, `Edit the description`, `Don't create the PR`. After an edit, show the new version and ask again.
5. **Create it** as a draft:
   - Write the description to a temporary file outside every repo and `<tickets_dir>` (`mktemp`), then run `gh pr create --draft --base <default> --head <branch> --title "<title>" --body-file <file>`.
   - **Several repos:** create the PRs in the plan's deploy order. Then add links between them with `gh pr edit --body-file`: say in the draft that you'll do this, so it's part of what the user approves.
6. **Record** each PR link in the Task's progress notes, and give the links in chat.
7. **Leave the rest to the user:** never merge the PR, mark it ready for review, comment on it or submit a review (`gh pr merge`, `ready`, `comment`, `review`, or the GitKraken equivalents). If the user explicitly asks for one, show the exact command and ask first.
