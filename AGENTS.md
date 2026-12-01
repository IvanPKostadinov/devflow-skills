# AGENTS.md

Agent skills for the stages of software development, for any project and coding agent. See `README.md` for usage.

- Skills live in `skills/devflow-<name>/SKILL.md`. People editing them run `./install.sh`, which copies them into `~/.agents/skills/` (Cursor, Codex) and `~/.claude/skills/` (Claude Code) for the agents on the machine. It copies because Cursor's agent doesn't load linked skill folders, so run the script again after changing or adding a skill.
- Shared rules (config, profile, tools across agents, helper skills, naming, question format, models, git rules) live in `skills/devflow-workflow/conventions.md`. Other skills reference it relatively, as `../devflow-workflow/conventions.md`; don't duplicate its content.
- Keep the skills folder-agnostic and company-agnostic. Never hardcode a person's paths, a company's repos, tracker site, code host org, platforms, commands or internal skills, not even as examples: use `PROJ-1234` and generic repos such as `api` and `web`. No company's names may enter this repo's history, so check a change with `rg -i` for the company's terms before committing.
- **Profile:** project specifics come from the user's profile (template: `skills/devflow-workflow/profile-template.md`). A skill step that needs one names the profile section it applies, e.g. "the profile's *After a contract change*", and falls back to the repo's `AGENTS.md`. When you add a section, bump `profile_version` only if older skills would misread profiles that have it, and update the "Profiles" table in the README.
- **Helper skills:** hand off to another skill only through a role in the "Helper skills" table in `conventions.md`, never by naming a specific skill. A new role needs a row there, in the profile template and in the README.
- Write for any coding agent: name the kind of tool (the question tool, a read-only search subagent, a general subagent, the web tool) from "Tools across agents" in `conventions.md`, rather than one agent's tool. Mark Cursor-only features as such, with a silent skip elsewhere.
- Each skill keeps `disable-model-invocation: true`, a description of at most about 300 characters that starts with when to use it, and `agents/openai.yaml` with `allow_implicit_invocation: false`.
- When adding or changing a skill, update `README.md` in the same change: the skill's section and the "Repo layout" table.
- People can install only some skills. When a skill starts reading another skill's files or pointing to it, update the "Installed skills" table in `conventions.md` and the dependency table in the README.
- Keep everything scoped to these skills: no user-level hooks or rules, and nothing written into the user's repos except the Task's code changes. Approval rules belong in `conventions.md`.
- Keep each `SKILL.md` under 500 lines; move templates and long reference material into files next to it.
