# Playbook: bug

Find the root cause before planning a fix. A plan that only treats the symptom is a failed plan.

## Investigate

1. **Structure the problem.** Write down, from Jira and the comments:
   - expected behavior and actual behavior;
   - how to reproduce it: account, data setup, click path or API call;
   - where it happens (production, staging, a test environment) and since when, if known.

   If you can't state the expected behavior or a way to reproduce it, ask before searching the code.
2. **Gather evidence only, without proposing fixes yet:**
   - the code path from the entry point (UI action, API route, job) to the failure;
   - recent changes on that path (`git log -p --since=<when it started> -- <paths>`, `git blame` on the suspect lines);
   - production logs and metrics through an observability MCP or tool, when the bug shows in production and one is connected;
   - similar past bugs (`git log --grep`, Jira search for the same component or error).
3. **Form 2–4 hypotheses** for the cause. For each, list the evidence for and against it, and try to refute it: what would you see if it were wrong? Pick the cause the evidence refutes least, and state your confidence (high, medium, low).
4. **Low confidence:** don't plan a fix yet. Ask the user for the missing evidence (a repro, logs, an account id), or offer a research agent to dig further.
5. **Check the blast radius:** other callers of the faulty code, the same pattern in sibling code (the same feature in other services or variants, sibling branches in the same `switch` or handler map), and data the bug may already have written wrong.

## Questions to ask

Add a question to the step 8 form with 2–3 fix options, for example:
- **Minimal fix:** the smallest change that removes the cause.
- **Proper fix:** also fixes the same flaw in the sibling code found in the blast radius.
- **Defensive fix:** the minimal fix plus validation or a guard that stops the bad state from recurring.

For each, give the tradeoff in one line: risk, size, what it leaves unfixed. Recommend one. If bad data already exists, also ask whether to clean it up, and how (a migration, a script, or a follow-up ticket).

## In the plan

- Fill in the "Root cause" section: cause, evidence, confidence, the hypotheses you ruled out and why, and the blast radius.
- **S1** reproduces the bug with a failing test, or with exact manual repro steps when a test isn't practical.
- **Then** the fix, followed by tests for the sibling paths found in the blast radius.
- Under "Rollout and observability", say how to confirm the fix in production (a log line, a metric, a repro on the affected account).

## Optional documents

Recommend `code-flow.md` when the faulty path crosses packages or services, and `platform-<platform>.md` when the bug depends on how an external platform's API behaves.
