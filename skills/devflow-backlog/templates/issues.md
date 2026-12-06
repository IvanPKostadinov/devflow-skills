# Jira issue text

The summary and description for each issue type `devflow-backlog` creates. The first line of an Epic's or Story's description links it to the roadmap; leave it out when there's no roadmap. Write in Jira's own formatting: the Atlassian MCP accepts Markdown and converts it.

## Epic

- **Summary:** `<milestone name>`

```markdown
Roadmap: <M<n>> in [<roadmap title>](<roadmap link>)

**Outcome:** <what's true for users once it's done>
**Done when:** <milestone-level acceptance>
**Depends on:** <EPIC-KEY, or none>

**Constraints that apply**
- <NFR<n>: requirement>
```

## Story

- **Summary:** what the user can do, in a few words, e.g. `Add an expense in under 5 seconds`. No repo prefix.

```markdown
Roadmap: <M<n>.<m>> in [<roadmap title>](<roadmap link>)

**As** <who>, **I want** <capability>, **so that** <value>.

**Acceptance criteria**
- **AC1:** Given <context>, when <action>, then <observable result>.
- **AC2:** <error state: what the user sees when it fails>
- **AC3:** <empty or first-use state>
- **AC4:** <edge case or limit>
- **AC5:** <NFR<n> as it applies here, e.g. "nothing about the amount is logged">

**Out of scope**
- <what a reader might expect but this Story doesn't do, and where it's done instead>

**Notes**
- Design: <link, or "none needed: no UI">
- Depends on: <STORY-KEY (merged | deployed), or none>
- Open questions: <none, or the question and who answers it>
```

Number the acceptance criteria, so Sub-tasks can name the ones they deliver. Write each so a tester can check it without reading the code. Use Given/When/Then where it makes the criterion clearer, a plain sentence otherwise.

## Sub-task

- **Summary:** `<repo or package>: <change>`, e.g. `api: Store the monthly limit per period`. The repo prefix is dropped from PR titles (see "Naming" in the conventions).

```markdown
Part of <STORY-KEY>: <story summary>.

**Outcome:** <one sentence: what the merged change achieves>
**Delivers:** <AC1, AC3 of the Story>
**Repos:** <`api` (`packages/<package>`)>
**Approach:** <one or two lines: the existing pattern to follow, or the key files, from the code check>
**Depends on:** <SUBTASK-KEY (merged | deployed), or none>
**Verify:** <how a reviewer checks it beyond the unit tests, from the profile's *Verify methods*>
```

`devflow-tech-design` turns each Sub-task into Steps later; keep implementation detail out of here.

## Bug

- **Summary:** what's wrong, as the user sees it, e.g. `Home shows last month's total after the period changes`.

```markdown
Roadmap: <M<n>.<m>, when it breaks a roadmap item; otherwise leave this line out>

**Steps to reproduce**
1. <step>

**Expected:** <what should happen, and the source: the Story's AC, the spec or the docs>
**Actual:** <what happens>
**Where:** <app version, platform, environment, account type>
**How often:** <always | sometimes | once> · **Impact:** <who is affected and how badly>
**Evidence:** <screenshot, log line (no personal data), support ticket link>
**Likely area:** <`repo/path` from the code check, marked as a guess; or unknown>
```
