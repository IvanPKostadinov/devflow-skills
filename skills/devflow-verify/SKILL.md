---
name: devflow-verify
description: Use when the user runs /devflow-verify or $devflow-verify with a Story or Bug key, once its code is merged or deployed to a test environment. Writes a test plan from the acceptance criteria and constraints, runs what can be automated, guides the manual checks, and records the acceptance verdict.
disable-model-invocation: true
---

# Verify a Story

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<workspace_root>`, `<tickets_dir>` and the profile from, and defines the naming, the question format, the decisions log and the actions that need approval.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

This is the testing step of the lifecycle: does the Story, as built and merged, do what its acceptance criteria and the constraints say, without breaking what was there? Unit tests and code review happen per Task in `devflow-implement` and `devflow-self-review`; this checks the whole Story, the way a tester or the product owner would.

The input is a Story or Bug key, a ticket folder or a plan file. Track progress with this checklist:

```
- [ ] 1. Load the Story
- [ ] 2. Check it's ready to verify
- [ ] 3. Write the test plan
- [ ] 4. Choose what to run
- [ ] 5. Run the checks
- [ ] 6. Handle the failures
- [ ] 7. Record the verdict
- [ ] 8. Hand off
```

## 1. Load the Story

1. Fetch the issue with `getJiraIssue` (`view: "evidence"`), its children, its comments (`listJiraIssueComments`, keeping those that change scope) and its Epic. Rename the chat as "Chat title" in the conventions describes, with the action `Verify`.
2. Read the ticket folder when there is one (`<tickets_dir>/<KEY>-<slug>/`, or in `_archive/`): the plan (Acceptance coverage, Rollout and observability, Risks), `ticket-snapshot.md`, `decisions.md`, `code-flow.md` and `product-current.md` when they exist, and the review reports. Without a folder, create it for `verify.md` and `decisions.md`, and work from Jira.
3. If the description starts with `Roadmap: <ID>`, read the constraints that apply to its milestone from the roadmap document (see "Roadmap document" in the conventions).
4. Read the profile's *Verify methods*: the local setup, the test environments, the automated end-to-end tests, the test data and the manual checks. Without it, use the repos' `AGENTS.md` and README, and ask where the change can be tested.

## 2. Check it's ready to verify

For each Task (child issue, or the Story itself):
- its PR is merged (`gh pr view <link or branch> -R <owner>/<repo> --json state,mergedAt`), or the user says which unmerged branch or preview to verify;
- it's deployed to the environment you'll test in. You can't see deploys: ask once, naming the environment from the profile, unless the user said so already.

If a Task isn't merged, say which, and ask: `Verify what's there now, and mark the rest Not run (Recommended)`, `Wait until everything is merged`.

## 3. Write the test plan

Write `<ticket folder>/verify.md` with [templates/verify.md](templates/verify.md):

- **One or more cases per acceptance criterion:** the main path, and the error, empty and edge states the criterion implies. Each case has its preconditions and test data, its steps, and the expected result, written so a person who hasn't seen the code can run it.
- **Constraints:** a case for each roadmap constraint (NFR) the Story touches, e.g. nothing personal in the logs, the screen works with a screen reader, a response within its time limit.
- **Regression:** the flows next to the change that could break: other callers of the changed code (`code-flow.md`, the "Change" playbook's dependents in the plan), saved data from before the change, and the feature gate off.
- **How each case runs:**
  - `Automated`: an existing test already covers it. Find it with a read-only search subagent at the Light tier in the repos' test folders, and name the test.
  - `Agent`: you can run it, e.g. an end-to-end suite, an API call or a browser check against a local or test environment the profile names.
  - `Manual`: a person must run it, e.g. on a phone, with a real account, or a judgment call on the design.
- **Exploratory charter:** one or two lines on what a person should try for 15 to 30 minutes beyond the cases, e.g. "fast repeated taps while offline".

In the chat, give the number of cases per criterion and per way of running, and link `verify.md`.

## 4. Choose what to run

Ask in one question form:
1. **Which checks to run now** (multi-select): `Automated and agent checks (Recommended)`, `The manual checks, with me`, `The exploratory charter, with me`.
2. **The environment**, when the profile names more than one: the environments, the one after the test deploy recommended.

These are workflow choices: don't log them in `decisions.md`.

## 5. Run the checks

**Never against production,** and never with real people's data. Use only the environments and test accounts the profile's *Verify methods* names. Don't type passwords, tokens or card numbers: if a check needs a login, ask the user to log in, or use the test credentials the repo's own seed or example files define. If a check would change shared test data in a way others notice (deleting accounts, sending emails or notifications to real addresses), ask first.

- **Automated:** run the named tests, or the repo's test command scoped to them, with the commands from `AGENTS.md`.
- **Agent:** run the end-to-end suite the profile names, or the API or browser checks, one case at a time. Keep the evidence: the command and the relevant lines of its output, or a screenshot path.
- **Manual and exploratory:** walk the user through one case at a time: the preconditions, the steps and the expected result. Then ask `Pass`, `Fail (I'll describe it)`, `Blocked (I'll say why)` or `Skip`.

Record each result in `verify.md` as it comes in: `Pass`, `Fail`, `Blocked` or `Not run`, with the evidence or the user's description.

## 6. Handle the failures

For each `Fail`, show what was expected and what happened, and decide with the user, in one question form, one question per failure:
- `Fix it in this Story (Recommended)`, when it breaks an acceptance criterion: name the Task whose code it is, and, if `devflow-implement` is installed, give the prompt to fix it there in a new chat (`/devflow-implement <plan> T<n>` with the failure described).
- `Log it as a bug`, when it's outside the criteria or not worth blocking the Story for: if `devflow-backlog` is installed, give `/devflow-backlog intake` with the failure as the report, for a new chat; otherwise write the bug text in the chat.
- `Accept it as a known issue`: it ships as it is; say why.
- `The criterion is wrong`: the behavior is right and the criterion should change. Draft the new wording for Jira, and log it as a product decision.

Log every answer in `decisions.md` (`during Verify`, with its level from "Decision levels" in the conventions).

## 7. Record the verdict

Work out the verdict and write it at the top of `verify.md`:
- **Accepted:** every case for an acceptance criterion passed, and no constraint failed.
- **Accepted with known issues:** the only failures were accepted as known issues or logged as bugs; list them.
- **Not accepted:** an acceptance criterion or a constraint fails, or its cases weren't run.

Acceptance is a person's call: ask `Record "<verdict>", signed off by me (Recommended)`, `Record it, to be signed off by <someone else>`, `Change the verdict (I'll say why)`. Write who signed off, and when.

Then ask whether to add the verdict to the Story in Jira, as a comment with the counts and the known issues (`addOrEditJiraIssueComment`). Show the exact text first. Never transition the issue: moving it to Done is the team's step, unless the user explicitly asks.

## 8. Hand off

Summarize: the verdict, the counts per result, the failures and what happens to each, and the evidence that's missing. Then:
- **Not accepted:** the fixes to make, with their prompts.
- **Accepted:** if `devflow-release` is installed, say the Story is ready to go out with its milestone or version (`/devflow-release M<n>`). If `devflow-close` is installed and every Task is merged, suggest `/devflow-close <KEY>` once the Story is done in Jira.
