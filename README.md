# devflow-skills

Agent skills for the stages of software development, from a ticket to a merged PR: planning a ticket, splitting it into Tasks, implementing a Task, reviewing the changes, answering PR comments, reviewing a colleague's PR, and closing the ticket. They work with any project, and are meant for Cursor, Claude Code and Codex.

Everything stays on your laptop: the skills live in this repo, and the ticket files live in a local folder that you choose.

## Status

The skills are being ported from a company-specific version and generalized. Until then, `skills/` is empty.

Planned skills:

| Skill | For |
|-------|-----|
| `devflow-workflow` | Setup of the per-person config and profile, and the conventions all skills share |
| `devflow-plan` | Plan a ticket: investigate the code, check the ticket, write the plan with Tasks and Steps |
| `devflow-split` | Split a Task that's too large into smaller Tasks |
| `devflow-implement` | Implement one Task, Step by Step, and ask before committing, pushing or opening a PR |
| `devflow-review` | Review a Task with independent reviewer agents |
| `devflow-pr-comments` | Triage and answer review comments on your PR |
| `devflow-peer-review` | Review a colleague's PR and draft comments |
| `devflow-close` | Delete or archive a finished ticket's local folder |
| `devflow-explain` | Explain a ticket, a PR or any part of the codebase, in layers of increasing depth |

Later: `devflow-create-ticket`, to create tickets in Jira and other trackers.

## Install, for working on the skills

Clone this repo, and from its folder run:

```bash
./install.sh
```

It links every skill into `~/.cursor/skills/` from your clone, so your edits apply in the next new chat. Run it again after adding a skill. Installing with `npx skills` for several agents comes with the port.

## Repo layout

| Path | Purpose |
|------|---------|
| `skills/` | One folder per skill, each with a `SKILL.md` |
| `install.sh` | Links the skills into `~/.cursor/skills/`, and reports whether the config is set up |
