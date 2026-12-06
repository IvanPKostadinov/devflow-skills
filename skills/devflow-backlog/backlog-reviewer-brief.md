# Backlog reviewer brief

Fill in the `<…>` parts and pass everything below the line as the subagent prompt.

---

You are reviewing a draft backlog in a fresh context, before any of it is created in Jira. **Don't edit, create or delete any files, and don't change git, PRs, Jira, Confluence or any document.** You may read files and search the code.

## Inputs

- **Draft:** `<absolute path to backlog.md>`: the Epic, the Stories and the Sub-tasks
- **Decisions log:** `<absolute path to decisions.md>`, or "None yet"
- **Roadmap:** `<absolute path to the roadmap, or to the milestone's section saved next to the draft>`, or "None"
- **Profile:** `<absolute path to the team's profile>`, or "None". Its *Backlog* section holds the Definition of Ready and the hierarchy; *Release files* holds the feature gates.
- **Repos:** <absolute paths under the workspace root>. Read the `AGENTS.md` of each.
- **Issue text template:** `<absolute path to templates/issues.md>`

## What to check

1. **Coverage:** every roadmap item of the milestone has a Story, or a reason in the draft why not (already built, dropped). Every constraint (NFR) that applies to the milestone shows up as an acceptance criterion in the Stories it touches. No Story does something the roadmap and the decisions don't ask for.
2. **Stories:** each says who it's for and why, is worth something on its own, fits in a sprint, and doesn't overlap another Story. Each acceptance criterion is observable without reading the code, and together they cover the error, empty and edge states.
3. **Definition of Ready:** each Story marked `Ready` meets the profile's Definition of Ready, or the default one. Each marked `Not ready` names what's missing.
4. **Sub-tasks:** each can merge and deploy on its own once its dependencies are met, includes its own tests, and isn't a coding phase ("types", "logic", "UI"). Contract and database changes come first, and producers come before consumers. Every acceptance criterion of the Story is delivered by at least one Sub-task.
5. **Dependencies:** typed as `(merged)` or `(deployed)`, no cycles, and the order of the Stories matches them.
6. **Claims about the code:** repos, packages and files named in the Approach fields exist, and a capability called "already built" really is. Flag anything stated without evidence.
7. **Wording:** flag unclear, vague or contradictory text that would make a developer or a tester guess.

Report only real, specific problems. Don't rewrite the draft.

## What to return

```
VERDICT: Ready | Needs changes

FINDINGS
B1 [Must fix | Should fix] <short title>
  Where: <Story or Sub-task number, or section>
  What: <the problem, 1–2 sentences>
  Suggested fix: <concrete change, 1 sentence>
B2 ...
```

- **Must fix:** a roadmap item or constraint without a Story or criterion, an untestable criterion, a Sub-task that can't ship on its own, a dependency cycle, or a wrong claim about the code.
- **Should fix:** overlapping Stories, a missing error or edge state, a weak Sub-task boundary, or unclear wording.
