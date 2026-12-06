---
name: devflow-release
description: Use when the user runs /devflow-release or $devflow-release with a milestone ID, a Jira fix version or a list of keys. Collects what ships, runs a go/no-go check, writes release notes and the deploy and rollback checklist, and records the release in the roadmap. Never deploys.
disable-model-invocation: true
---

# Release

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the roadmap document, the question format, the decisions log and the actions that need approval.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

This is the release step of the lifecycle: what goes out, whether it's ready, what users and the team are told, and how it's deployed and rolled back. **This skill never deploys, and never changes production.** It prepares the release; people, or the project's pipeline, ship it.

The input is a milestone ID (`M<n>`), a Jira fix version, or a list of Story and Bug keys. Work in `<tickets_dir>/_releases/<version or M<n>>/`, with `release.md` ([templates/release.md](templates/release.md)) and `decisions.md` (`during Release`).

Track progress with this checklist:

```
- [ ] 1. Collect what ships
- [ ] 2. Check readiness
- [ ] 3. Decide go or no-go
- [ ] 4. Write the release notes
- [ ] 5. Prepare the deploy and rollback checklist
- [ ] 6. Mark the release
- [ ] 7. After the release
- [ ] 8. Hand off
```

## 1. Collect what ships

1. **The issues in scope:**
   - a milestone: its Epic's children, from the roadmap (see "Roadmap document" in the conventions) or `parent = <EPIC>`;
   - a fix version: `fixVersion = "<version>"`;
   - a list: the keys given, with their children.

   Rename the chat as "Chat title" in the conventions describes, with the action `Release`, when there's an Epic key.
2. **The code since the last release,** in each repo the issues touched: the last release tag (the profile's *Release process* names the tag format; otherwise `git describe --tags --abbrev=0 origin/<default>`), and `git log --oneline <tag>..origin/<default>`, after `git fetch --tags`.
3. **Match them:** each merged commit or PR to an issue by the key in its message or title, and each issue in scope to its merged code.

List in the chat: the issues in scope with their status, the merged changes that belong to no issue in scope (they ship anyway), and the issues in scope with no merged code.

## 2. Check readiness

Check each item, and write the result in `release.md` with its evidence:

| Check | Passes when | How |
|-------|-------------|-----|
| **Scope is done** | Every issue in scope is Done in Jira, or explicitly left out of this release | Jira status categories |
| **Verified** | Every Story has `verify.md` with `Accepted` or `Accepted with known issues` | The ticket folders, also in `_archive/` |
| **No blocking bugs** | No open bug at the project's two highest priorities is linked to the scope or found in its verification | `searchJiraIssuesUsingJql` on the Epic, the fix version and the linked issues |
| **CI is green** | The latest run on each repo's default branch passed | `gh run list -R <owner>/<repo> --branch <default> --limit 5` |
| **Migrations** | Every migration in scope is listed, safe to run on the deployed code, and has a rollback, or the plan says why not | The plans' "Contracts, database and type sync" and Risks |
| **Contracts and deploy order** | The order of repos is known, and producers deploy before consumers | The plans' deploy order, the profile's *After a contract change* |
| **Feature gates** | Each gate in scope has a decided state for this release: off, on, or rolled out gradually | The plans' "Rollout and observability", the profile's *Release files* |
| **Release files** | The changelog or change files the profile requires are there | The profile's *Release files* and *Release process* |
| **Monitoring** | It's known what to watch after the deploy, and what counts as a reason to roll back | The plans' "Rollout and observability" |
| **Open findings** | Deferred review findings and known issues are listed and accepted | `reviews/T<n>-review.md`, `verify.md` |

You can't see deploys or production: anything that depends on them is a question for the user, never a guess. A check you couldn't run is `Unknown`, with what's missing.

## 3. Decide go or no-go

Work out a recommendation from the checks:
- **Go:** every check passes.
- **Go with conditions:** only checks that can be met before or during the deploy fail, e.g. a gate to turn off, a known issue to accept. List the conditions.
- **No go:** a Story isn't done or verified, a blocking bug is open, CI is red, or a migration has no safe path.

Show the checks table and the recommendation, then ask: `Go (Recommended)` (or `Go with these conditions`), `No go`, `Take <issues> out of this release` (they'll need their gates off or their code reverted: say which), `Recheck after I fix something`. The release decision is a person's call: record who made it and why in `decisions.md`, with `Level: Product`.

On `No go`, list what must change and stop after step 8's summary.

## 4. Write the release notes

Write both into `release.md`:
- **For users:** what's new and what's fixed, in plain language, from the Stories' summaries and acceptance criteria. Group by what users can now do. Leave out internal work, gated features that stay off, and anything the repos' `AGENTS.md` copy rules forbid. No issue keys.
- **For the team:** every issue and PR in scope with links, migrations, gates and their states, contract changes, known issues, and the changes that shipped without an issue.

Show both, and ask: `Use these notes (Recommended)`, `Change them (I'll say how)`.

## 5. Prepare the deploy and rollback checklist

From the profile's *Release process* (environments, how to deploy, who approves, app store steps) and the plans, write the checklist into `release.md`, in order:
1. **Before:** e.g. back up the database, announce the window, set gates to their release state.
2. **Deploy,** per repo in the deploy order: the command or pipeline, the environment, and the check that it worked.
3. **Right after:** the smoke checks, from the verification cases that matter most.
4. **Watch:** what to watch, for how long, and the thresholds that mean roll back.
5. **Roll back:** per repo, how to undo it, in reverse order, and what can't be undone (a migration that drops data).

Commands come only from the profile, the repos' `AGENTS.md` and their CI or deploy files. When the project has no written deploy process, say so, write the checklist as questions to answer, and suggest adding *Release process* to the profile.

## 6. Mark the release

Ask in one question form, only for what applies; each is an action that needs approval, so show exactly what it will do:
1. **Tags:** `Create and push the tag <tag> in <repos> (Recommended)` or `No tags`. Use the profile's tag format, on the commit the deploy uses.
2. **GitHub release:** `Create a GitHub release with the team notes` (`gh release create <tag> -R <owner>/<repo> --notes-file <file>`) or `No`.
3. **Jira:** `Set the fix version <version> on the issues in scope`, and `Mark the version released` when it exists, or `No Jira changes`.

Commit, tag and push separately, as "Git rules" in the conventions say. Never push a default branch, and never merge.

## 7. After the release

When the user says the release is out (in this chat or a later one with the same input):
1. **Record it:** the date, the version, and the result of the smoke checks and the watch period, in `release.md`.
2. **Roadmap:** offer to set the milestone and its items to `Done` when everything in them shipped, and to add a "Change log" row, as "Roadmap document" in the conventions describes. Items left out stay as they are.
3. **Retrospective:** ask three questions in plain chat: what went well, what didn't, and what to change next time. Write the answers in `release.md`. Changes to the plan go to `/devflow-roadmap change`; changes to how the team works go into the profile or the repos' `AGENTS.md`, after asking.

## 8. Hand off

Summarize: the decision, what ships, the conditions, the links to `release.md` and to anything created (tags, GitHub releases, the Jira version). Then:
- for finished ticket folders, if `devflow-close` is installed, `/devflow-close`;
- for the next milestone that isn't in Jira yet, if `devflow-backlog` is installed, `/devflow-backlog M<n>`.
