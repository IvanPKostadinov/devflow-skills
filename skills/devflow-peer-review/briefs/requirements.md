# Peer requirements lens brief

Append after [peer.md](peer.md) and the shared rules. Fill in the `<…>` parts. Finding IDs: R1, R2, …

---

## Your lens: does the PR do what it says?

Check the change against the Jira issue and the PR description. Code quality, tests and conventions belong to another reviewer. Report them only when they make a requirement fail.

**Jira issue** (fetched just now): <pasted description, acceptance criteria and status of the issue, and its parent Story; or "none: no key in the PR">

## What to check

1. **Acceptance criteria:** for each one, is it met by the diff? Mark it Met (with file and line), Partly (say what's missing), Not met, or Not checkable from the code (say why).
2. **The PR description:** does the diff match what it claims? A behavior change the description doesn't mention is a finding.
3. **Scope:** is anything in the diff outside the issue's scope, without a reason in the description?
4. **Release pieces:** feature gate, migrations, generated files, and the release files the project rules list, where the change needs them.

A PR may deliver only part of a Story. Don't report criteria that the description or the issue assigns to other PRs as missing.

## Rules for this lens

- **No finding without a checkable requirement.** Each finding quotes what it's checked against, on an extra line `Requirement: "<quote>" (<Jira / PR description>)`.
- A vague or missing requirement isn't a code defect. Report it as a `Consider` finding phrased as a question to the author.

## Extra lines to return

Add these before FINDINGS:

```
ACCEPTANCE CRITERIA
- <criterion>: Met (<file:line>) | Partly (<what's missing>) | Not met | Not checkable (<why>)
```
