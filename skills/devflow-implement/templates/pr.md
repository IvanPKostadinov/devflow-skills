# PR description

## 1. Use the repo's template when it has one

Look for it in this order, ignoring case:
1. `.github/pull_request_template.md`
2. `pull_request_template.md` at the repo root
3. `docs/pull_request_template.md`
4. `.github/PULL_REQUEST_TEMPLATE/*.md`: several templates. Pick the one that fits, or ask when it's unclear.

Keep its headings, order, wording and checklists exactly. Write the answer under each heading. Keep the template's HTML comments: GitHub hides them.

## 2. Otherwise, use the generic template

Include a section only when it has real content.

```markdown
## Summary

<2–4 sentences: what changes and why.>

Jira: [<KEY>](<jira_site>/browse/<KEY>)

## Changes

- <main change, by area>

## How it was tested

- <commands run and their results; manual checks the user confirmed>

## Deployment and rollback

<Only when there's a feature gate, a migration, a contract change, a deploy order, or a rollback that isn't safe.>

## Screenshots

<Only for UI changes.>

## Related PRs

<Only when the Task spans several repos.>
```

## 3. What goes into each section

Repo templates name their sections differently. Match each section by its topic:

| Topic | Typical headings | Fill from |
|-------|------------------|-----------|
| What and why | "Description of changes", "Why does this changeset exist", "Description", "Summary" | The Task's Outcome and the plan's Summary. Add bullets for the main changes when there's more than one. |
| Links | "Relevant links", "Jira" | The Task's Jira link, the parent Story's link, and the Task's PRs in other repos |
| How to test | "Tests", "How to test if this PR works", "Quality" | The progress notes' "Verified" lines: test commands, type-check, lint, test environment and UI checks, without the tree ids. For reproducing, add the click path from `product-current.md` or the API call. |
| Risks and caveats | "Concerns", "Caveats or corner cases", "Anything else" | The plan's Risks, contract changes that aren't backwards compatible, and the deploy order, e.g. "Deploy after <owner>/api#1234" |
| Rollout and rollback | "Can be rolled back safely", "Easy to reverse" | The plan's "Rollout and observability" and "Database changes": the feature gate, the migrations and whether rollback is safe |
| Feedback wanted | "Looking for feedback on any specific area" | The Task's Review focus |
| Screenshots | "Screenshots" | For UI changes, a placeholder and a reminder to the user to add before and after screenshots. For other changes, remove the section if the template allows it, or write "N/A". |

**Checklists:** tick a box only when the ticket files or a command you ran prove it. For example:
- tick "manually tested" or "tested in <test environment>" only for checks the user confirmed in the progress notes;
- tick "can be rolled back safely" only when the plan says so;
- leave coverage percentages, "meaningful tests" and other judgment calls unticked.

When you show the draft in chat, list the boxes you left unticked, so the user can tick them.

**Optional sections:** in a repo template, write "N/A" or "None" under an optional section that doesn't apply, rather than deleting the heading.
