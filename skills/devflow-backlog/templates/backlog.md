# Backlog: <M<n> or EPIC-KEY> <milestone or Epic name>

Drafted YYYY-MM-DD from [<roadmap title>](<roadmap link>), <M<n>> · Mode: <Milestone | Refine | Sync | Intake> · Jira project: <PROJ>

The local draft of what `devflow-backlog` creates or changes in Jira. The descriptions follow `templates/issues.md`. Jira keys replace `<NEW-n>` once the issues exist.

## Epic: <EPIC-KEY | NEW-1> <milestone name>

<Epic description, or "Exists already; unchanged">

## Stories

| # | Roadmap | Story | Key | Depends on | Ready | Refined |
|---|---------|-------|-----|------------|-------|---------|
| 1 | M<n>.1 | <summary> | <NEW-2> | — | Yes | Yes: 3 Sub-tasks |
| 2 | M<n>.2 | <summary> | <NEW-3> | #1 (deployed) | No: <what's missing> | Later |

### 1. <summary>

<Story description, as Jira will show it>

**Sub-tasks**

| # | Sub-task | Key | Delivers | Repos | Depends on |
|---|----------|-----|----------|-------|------------|
| 1.1 | `api: <change>` | <NEW-5> | AC1, AC2 | `api` | — |
| 1.2 | `mobile: <change>` | <NEW-6> | AC3–AC5 | `mobile` | 1.1 (deployed) |

<Sub-task descriptions>

<!-- Repeat "### <n>." for every Story. -->

## Jira changes

<The exact changes approved in the preview: issues to create with their type, parent and fields; links; edits, moves and closes. After they run, each line gets its result: the key, or the error.>

## Roadmap changes

<The roadmap edits approved in the preview, before → after, and whether they were written.>
