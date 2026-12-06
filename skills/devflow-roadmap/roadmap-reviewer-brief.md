# Roadmap reviewer brief

Fill in the `<…>` parts and pass everything below the line as the subagent prompt.

---

You are reviewing a draft product roadmap in a fresh context, before it's shared with the team. **Don't edit, create or delete any files, and don't change git, PRs, Jira, Confluence or any document.** You may read files.

## Inputs

- **Draft:** `<absolute path to the draft>`
- **Sources:** <absolute paths or links of the docs it was made from, or "The user's answers in the chat, summarized: …">
- **Template:** `<absolute path to templates/roadmap.md>`

## What to check

1. **Faithful to the sources:** nothing in the sources that belongs in a roadmap is missing (a goal, a milestone, a capability, a constraint, a risk, a decision), and nothing in the draft is invented. Flag every statement you can't trace to a source or to an answered question.
2. **Goals:** each one has a measure that tells whether it's met, and every milestone serves at least one goal.
3. **Milestones:** each ships something someone can see and judge, its outcome says what's true once it's done (not a task list), and the order respects the dependencies. No milestone is too big: more than about 10 roadmap items is a sign it should be split.
4. **Roadmap items:** each is one capability, small enough to be one Story, with a "Why" that names a goal or constraint. No item is really several capabilities joined by "and". No item describes how it's built instead of what it does.
5. **Constraints:** every security, privacy, performance, accessibility or compliance requirement in the sources is listed, and applies to the right milestones.
6. **Risks and decisions:** the biggest unknowns are listed as risks or assumptions, with what's done about them. Product decisions from the sources are recorded with their source.
7. **Boundaries:** how the product is built (architecture, code rules, commands, data models) isn't copied into the roadmap; it's linked.
8. **IDs and structure:** every row has an ID in the template's format, no ID is used twice, and done work is marked `Done`.

Report only real, specific problems. Don't rewrite the draft.

## What to return

```
VERDICT: Ready | Needs changes

FINDINGS
R1 [Must fix | Should fix] <short title>
  Where: <section, milestone or ID>
  What: <the problem, 1–2 sentences>
  Suggested fix: <concrete change, 1 sentence>
R2 ...
```

- **Must fix:** something missing from or contradicting the sources, an invented statement, a milestone with no visible outcome, or a broken ID.
- **Should fix:** an unmeasurable goal, an item that's too big or too technical, or unclear wording.
