# Roadmap: <product or project name>

<!--
The project plan, for people first: why we build, what, and in which order.
Jira holds the work and its status; the repos hold how it's built. Don't copy either here: link them.
Every item has a stable ID that never changes and is never reused, even when the item is dropped or moved:
G<n> goals, NFR<n> constraints, M<n> milestones, M<n>.<m> roadmap items, R<n> risks, PD<n> product decisions.
devflow-backlog turns each milestone into an Epic and each roadmap item into a Story, and writes the keys in the "Jira" fields.
Delete these comments when done.
-->

- **Owner:** <who approves changes to this plan>
- **Jira project:** <PROJ> · **Repos:** <api, web>
- **Last updated:** YYYY-MM-DD

## Goals

| ID | Goal | How we know it's met |
|----|------|----------------------|
| G1 | <the outcome for users or the business> | <a measure, e.g. "10 pilot users use it weekly for a month"> |

## Scope

- **In:** <what this plan covers>
- **Out:** <what it deliberately doesn't, so nobody builds it by accident>

## Constraints and non-functional requirements

| ID | Requirement | Applies to |
|----|-------------|------------|
| NFR1 | <security, privacy, performance, accessibility, compliance or platform requirement> | <All, or M3, M5> |

## Milestones

| ID | Milestone | Outcome | Target | Status | Jira |
|----|-----------|---------|--------|--------|------|
| M1 | <name> | <one sentence: what's true once it's done> | <date, sprint or order> | <Planned \| Ready \| In progress \| Done \| Dropped> | <EPIC-KEY> |

<!-- Status: Planned = not yet in Jira or not refined; Ready = its Stories meet the Definition of Ready; In progress; Done = every Story done; Dropped = kept for history. -->

### M1: <milestone name>

- **Outcome:** <what's true for users once it's done>
- **Depends on:** <M0, or none>
- **Done when:** <milestone-level acceptance, e.g. "the founders use it daily for two weeks">
- **Jira:** <EPIC-KEY>

| ID | Roadmap item | Why | Status | Jira |
|----|--------------|-----|--------|------|
| M1.1 | <one user-visible capability, small enough to be one Story> | <G1, NFR2> | <Planned \| In Jira \| Done \| Dropped \| Moved to M<n>> | <STORY-KEY> |

<!-- Repeat "### M<n>" for every milestone. -->

## Risks and assumptions

| ID | Risk or assumption | Impact | What we do about it | Status |
|----|--------------------|--------|---------------------|--------|
| R1 | <what could go wrong, or what we assume is true> | <High \| Medium \| Low> | <mitigation, or how we'll test the assumption> | <Open \| Closed> |

## Product decisions

<!-- Decisions that change scope, behavior users see, priorities or the order of milestones. Code and architecture decisions live in the repos. Newest at the bottom. -->

### PD1: <short decision>

- **Date:** YYYY-MM-DD · **Decided by:** <name or role>
- **Decision:** <what was decided>
- **Why:** <one or two sentences>
- **Affects:** <M2.3, NFR1>
- **Source:** <meeting, or "D4 in PROJ-1234">

## Proposed changes

<!-- Changes waiting for the owner's approval. Each one moves into the plan, and into the change log, once approved; or is deleted when rejected. -->

## Change log

| Date | Change | Why |
|------|--------|-----|
| YYYY-MM-DD | Created | — |
