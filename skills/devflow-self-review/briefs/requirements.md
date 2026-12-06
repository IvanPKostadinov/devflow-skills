# Requirements lens brief

Append to [shared.md](shared.md). Fill in the `<…>` parts. Finding IDs: R1, R2, …

---

## Your lens: Jira, plan and implementation

Check whether the change does what the ticket and the plan say. Code quality, tests and conventions belong to another reviewer. Report them only when they make a requirement fail.

**Current Jira issue** (fetched just now):

<pasted description, acceptance criteria and status of the Task's issue and its parent Story>

**Differences between the snapshot and current Jira:** <list, or "none">

**Roadmap constraints that apply:** <the NFRs from the roadmap for the Story's milestone, or "none" / "no roadmap">

## What to check

1. **Jira:** is the issue clear and complete enough to implement? Note ambiguities, and anything that changed since the snapshot.
2. **Plan vs Jira:**
   - Does every acceptance criterion map to a Step (the "Acceptance coverage" table, or the Steps in older plans)?
   - Is anything in the plan out of the ticket's scope?
   - Do the decisions contradict the ticket?
   - Is the "Contracts, database and type sync" section complete?
3. **Implementation vs plan:**
   - Is every Step implemented as described, and does the change achieve the Task's Outcome?
   - Is anything missing, or changed without being in the plan?
   - Were the sync commands run, and are the generated files updated? Never accept hand-edited generated or copied files, such as those the project rules list, or `*.generated.ts`.
   - Are the feature gate, the release files the project rules list, and migrations handled?
   - For a bug: does the change fix the root cause in the plan, and does the reproduction from S1 now pass?

4. **Roadmap constraints:** each constraint listed above that this change touches still holds, e.g. no personal data in logs, an accessibility or performance requirement.

Review only this Task's acceptance criteria and the plan's shared constraints. Don't report criteria that the plan assigns to other Tasks as missing.

## Rules for this lens

- **No finding without a checkable requirement.** Each finding quotes the acceptance criterion, plan Step or decision it's checked against, on an extra line `Requirement: "<quote>" (<ticket-snapshot.md / plan T<n> S<n> / D<n>>)`.
- A vague or missing requirement isn't a code defect. Report it under the "Jira is clear" verdict instead.

## Extra lines to return

Add these before FINDINGS:

```
SUB-VERDICTS
- Jira is clear: Yes | Partly | No: <one line>
- Plan matches Jira: Yes | Partly | No: <one line>
- Implementation matches plan: Yes | Partly | No: <one line>
```

And these after COVERAGE:

```
JIRA DIFFERENCES
- <difference and its impact on the plan, or "none">
```
