# AGENTS.md

Agent skills for the stages of software development, for any project and coding agent. See `README.md` for usage.

- Skills live in `skills/devflow-<name>/SKILL.md`. People editing them run `./install.sh`, which links them into `~/.cursor/skills/`. Run the script again after adding a skill.
- Shared rules (config, naming, question format, git rules) live in `skills/devflow-workflow/conventions.md`. Other skills reference it relatively, as `../devflow-workflow/conventions.md`; don't duplicate its content.
- Keep the skills folder-agnostic and company-agnostic. Never hardcode a person's paths, a company's repos, tracker site, code host org, platforms or internal skills. Read paths and company specifics from `~/.config/devflow/config.yml` and the user's profile, and refer to other skills by relative path or by name.
- Write for any coding agent: name the action (ask the user, launch a subagent) and follow the mapping to each agent's tools in `conventions.md`, rather than naming one agent's tool.
- When adding or changing a skill, update `README.md` in the same change: the skills table and the "Repo layout" table.
- People can install only some skills. When a skill starts reading another skill's files or pointing to it, update the "Installed skills" table in `conventions.md` and the dependency table in the README.
- Keep everything scoped to these skills: no user-level hooks or rules, and nothing written into the user's repos except the Task's code changes. Approval rules belong in `conventions.md`.
- Keep each `SKILL.md` under 500 lines; move templates and long reference material into files next to it.
