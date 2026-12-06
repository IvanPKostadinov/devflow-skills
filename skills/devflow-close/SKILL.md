---
name: devflow-close
description: Use when the user runs /devflow-close or $devflow-close, with or without a Jira key. Checks whether planned tickets are finished (Tasks committed, PRs merged, Jira done), then asks whether to delete, archive or keep each local ticket folder. Never changes Jira, PRs or branches.
disable-model-invocation: true
---

# Close a finished ticket folder

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the naming, the question format and the actions that need approval.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

"Close" means the local ticket folder only. This skill never changes Jira, PRs, branches or the workspace repos.

The input is one of:
- a Jira key or URL, a ticket folder or a plan file: check that ticket;
- nothing: check every `<KEY>-<slug>/` folder directly under `<tickets_dir>`, skipping folders whose name starts with `_` (`_archive/`, `_explainers/`, `_roadmap/`, `_backlog/`).

Track progress with this checklist:

```
- [ ] 1. Read the plans
- [ ] 2. Check whether each ticket is finished
- [ ] 3. Report
- [ ] 4. Ask what to do with each folder
- [ ] 5. Delete, archive or keep
- [ ] 6. Wrap up
```

## 1. Read the plans

For each ticket folder, read the plan file (`<KEY>-<slug>-<type>.md`). For each Task, note its Jira key, branch, repos, Status, Depends on, and the PR links in its progress notes. A folder without a plan file can't be checked: report it as "Unknown: no plan".

When checking a single ticket, rename the chat with its key and title, as "Chat title" in the conventions describes, with the action `Close`. When checking every folder, don't rename.

## 2. Check whether each ticket is finished

A ticket is finished only when all three checks pass. Run them in this order. When checking every folder, stop at the first failing check for a folder and report it as not finished, so you don't call GitHub and Jira for work that's clearly in progress.

1. **Plan:** every Task's Status is `Committed` or `Split`.
2. **PRs merged:** for each Task that isn't `Split`, in each of its repos:
   - Run `gh pr view <PR link, or the branch> -R <owner>/<repo> --json state,mergedAt,url`.
   - `MERGED` passes. `OPEN` fails. `CLOSED` without a merge fails too: say so, since the work may have moved elsewhere.
   - No PR found: run `git -C <workspace_root>/<repo> fetch`, then look for the Task's commits on the default branch with `git -C <workspace_root>/<repo> log origin/<default> --oneline --grep "^<KEY>:"`. Found passes; not found is unknown.
   - `gh` is missing or not logged in: use the `git log` check, and mark what it can't confirm as unknown.
3. **Jira:** fetch the ticket and every Task's issue with `getJiraIssue`. Each must be in a done status category. A split original closed as "Won't Do" counts as done. If Jira isn't reachable, mark the check as unknown and say so.

Deploys can't be seen. If any Task has a `(deployed)` dependency, or the plan's "Rollout and observability" section depends on a deploy, note that the user should confirm it.

Also collect, without blocking:
- open questions still marked `Open` in the plan;
- findings marked `Deferred` in `reviews/T<n>-review.md`;
- a feature gate named in "Rollout and observability" that will need removing later (a separate ticket);
- the folder's size (`du -sh`) and number of files.

## 3. Report

Show one row per ticket:

| Ticket | Plan | PRs | Jira | Notes | Verdict |
|--------|------|-----|------|-------|---------|
| `PROJ-1234` | 3/3 Committed | 3/3 merged | Done | Gate `x` to remove later · 2.1 MB, 9 files | Finished |

The verdict is `Finished`, `Not finished` (say what's missing, e.g. "T3's PR is open") or `Unknown` (say which check couldn't run).

## 4. Ask what to do with each folder

Ask in one question form, one question per folder, naming the folder and its verdict:
- **Finished:** `Delete it: move it to the Trash (Recommended)`, `Archive it in <tickets_dir>/_archive/`, `Keep it`.
- **Not finished or unknown:** `Keep it (Recommended)`, `Archive it anyway`, `Delete it anyway`. Explain in the form's intro what's missing.

Before the form, say what deleting loses: the plan, the decisions log and the review reports. Archiving keeps them out of the way, for later "why did we build it like this?" questions. These are workflow confirmations: don't log them in `decisions.md`.

## 5. Delete, archive or keep

Before touching a folder, check that its resolved path is directly inside `<tickets_dir>` and matches `<KEY>-*`. Never touch anything else.

- **Delete:** move it to the Trash, so it can be restored, with the first of these that exists:
  - `trash "<folder>"`, when that command is installed;
  - on macOS, `osascript -e 'tell application "Finder" to delete POSIX file "<folder>"'`;
  - on Linux, `gio trash "<folder>"`.

  If none works, say so and offer to archive it instead. Never use `rm -rf` or `rm -r`.
- **Archive:** `mkdir -p "<tickets_dir>/_archive"`, then `mv "<folder>" "<tickets_dir>/_archive/"`. If the archive already has a folder with that name, ask before replacing it.
- **Keep:** do nothing.

If `<tickets_dir>` is a git repo, the deletion or move now shows as uncommitted changes there. Show `git -C <tickets_dir> status --short`, then ask: `Commit it in the tickets repo (Recommended)` or `Leave it uncommitted`. Commit only the affected paths, with the message `<KEY>: Delete ticket folder` or `<KEY>: Archive ticket folder`. This repo has no remote: never push it.

## 6. Wrap up

Summarize what was deleted, archived and kept, and how to undo it:
- deleted: restore it from the Trash (Put Back in Finder, or the file manager's Restore), or, if it was committed in the tickets repo, `git -C <tickets_dir> checkout <commit>^ -- <folder name>`;
- archived: move it back out of `_archive/`.

Repeat the notes worth acting on: a feature gate to remove, deferred review findings, unconfirmed deploys.
