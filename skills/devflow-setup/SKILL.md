---
name: devflow-setup
description: Use when the user runs /devflow-setup or $devflow-setup, or a devflow skill finds no config. Sets up the workspace, tickets folder, project profile, subagent models and chat titles; checks the model tiers; holds the rules the devflow ticket skills share.
disable-model-invocation: true
---

# devflow setup

The shared rules for these skills are in [conventions.md](conventions.md). This file covers the per-person configuration, stored in `~/.config/devflow/config.yml`, and the project profile.

## When the user runs `devflow-setup`

- **Config exists:** show its values, say whether each path exists, show the profile's title and which of its sections are filled in, and check each `subagent_models` slug for the agent you run in against your list of available subagent models. Show `helper_skills` as a role-to-skill list. In Cursor, show `Chat titles: on` when it has `rename_chats: true`, otherwise `Chat titles: off`. Then ask with the question tool (see "Tools across agents" in the conventions): `Keep as is (Recommended)`, `Change the workspace folder`, `Change the tickets folder`, `Generate or change the profile`, `Choose the subagent models`, `Reset the helper skills`, `Turn chat titles on` (or `Turn chat titles off` when on; Cursor only), `Check the model tiers`. When `subagent_models` has no entry for your agent or names an unavailable model, or `tiers_reviewed` is older than the "Tiers changed" date in the conventions, say so, and recommend `Choose the subagent models` instead. Each option runs the matching setup step below; `Reset the helper skills` removes `helper_skills`, so each role is resolved again.
  - **Chat titles:** never recommend turning them on, and never add `rename_chats` unless the user picks `Turn chat titles on`. A missing line means the user turned them off or removed the line on purpose. Turning them on writes `rename_chats: true`; turning them off removes the line.
- **No config:** run the setup below.
- **The user asks to check the model tiers** (e.g. `/devflow-setup check the model tiers`): follow "Check the model tiers" below, without the menu.

## Setup

1. **Find the workspace folder.** This is the folder that holds the project's repos side by side.
   - Look at the open workspace folders first.
   - Then search for folders that contain at least two git repos as direct children. Search under `$HOME` with a depth of at most 4, skipping `Library`, `node_modules` and hidden folders. If a profile was given already, prefer folders holding its *Workspace* repos.
2. **Confirm it** with the question tool: the found folders (the best match first, marked `(Recommended)`) plus `Another folder (I'll type the path)`. If nothing is found, ask for the path in plain chat.
3. **Choose the tickets folder** with the question tool:
   - `<workspace_root>/_tickets (Recommended)`: inside the workspace, so the files can be @-mentioned.
   - `~/devflow-tickets`
   - `Another folder (I'll type the path)`

   If `<workspace_root>` is itself a git repo, recommend `~/devflow-tickets` instead, so the ticket files can't end up in that repo.
4. **Ask** `Track the ticket files with a local git repo, no remote (Recommended)` or `No`.
5. **Create** the tickets folder (`mkdir -p`). If tracking was chosen and the folder isn't a git repo yet, run `git init` and add a `.gitignore` containing `.DS_Store`.
6. **Choose the profile** (see "Profile" in [conventions.md](conventions.md)) with the question tool:
   - `Generate one from my repos (Recommended)`: follow "Generate the profile" below.
   - `Use an existing profile file (I'll type the path)`: e.g. one the team shares. Check that it has `profile_version` in its frontmatter; if not, say it doesn't look like a profile and ask again.
   - `No profile`: the skills use each repo's `AGENTS.md` and README, and ask when those don't say.
7. **Find the Jira site,** when the profile has none: call `getAccessibleAtlassianResources`. One site: propose it. Several: ask which. None, or no Atlassian MCP: ask for the URL in plain chat, or `No Jira`; without Jira, the skills ask the user to paste tickets.
8. **Choose the subagent models** for the agent you run in. Subagents run on the chat's model unless the user chooses others; see "Models" in [conventions.md](conventions.md).
   - Propose one model per tier from the column for your agent. In Cursor, take for each tier the first model in the table that's in your list of available subagent models, and for `review` the first Deep model from a provider other than `deep`'s. In Claude Code, propose the aliases `opus`, `sonnet` and `haiku`. In Codex, propose the column's models with the slugs `/model` shows; if your subagents can't take a model, skip this step and say why.
   - Write the proposal in the chat as a table: the tier, the model, its slug, and what the skills use it for.
   - Ask with the question tool: `Use these models for subagents (Recommended)`, `Change some of them (I'll say which)`, or `Keep subagents on the chat's model`.
   - Leave out tiers that have no available model. If none of the tiers have one, skip the question and say why.
   - Whatever the answer, set `tiers_reviewed` to the "Tiers changed" date in the conventions, so the skills don't ask again until the tiers change.
9. **Ask about chat titles,** only in Cursor (where `rename_chat` exists), with an example from "Chat title" in [conventions.md](conventions.md): `Rename chats with the Jira key, e.g. "PROJ-1234: Create a new carousel component – Tech design" (Recommended)` or `Keep Cursor's own chat titles`. Say that deleting the `rename_chats` line from the config later turns it off, and that `devflow-setup` won't add it back unless asked.
10. **Write** `~/.config/devflow/config.yml`, using absolute paths. Keep the entries already there that this run didn't change, such as another agent's `subagent_models` or `helper_skills`. Add `profile` only when there's one, `jira_site` only when it differs from the profile's, `subagent_models` only when the user chose models, and `rename_chats` only when the user chose to rename chats:

   ```yaml
   workspace_root: /Users/<name>/<path>/workspace
   tickets_dir: /Users/<name>/<path>/workspace/_tickets
   profile: /Users/<name>/.config/devflow/profile.md
   jira_site: https://<site>.atlassian.net
   tiers_reviewed: <the "Tiers changed" date, YYYY-MM-DD>
   rename_chats: true
   subagent_models:
     <cursor | claude-code | codex>:
       deep: <slug>
       balanced: <slug>
       light: <slug>
       review: <slug>
   ```

11. **Confirm** the values to the user. If another skill triggered the setup, continue with its original request.

## Generate the profile

Fill in [profile-template.md](profile-template.md) from what the repos say. Only read: no installs, builds or git changes.

1. **List the repos:** the git repos directly in `<workspace_root>`. If there are more than 8, ask which ones the profile covers (multi-select).
2. **Read each repo:** its root `AGENTS.md` (and `CLAUDE.md` when there's no `AGENTS.md`), the first 200 lines of its README, `git remote get-url origin`, its default branch (see "Code host" in the conventions), its package manager and lockfile, the script names in its build file (`package.json`, `Makefile`, `pyproject.toml` or similar), the names of its CI workflows and, for *CI checks*, what their files say about summary jobs, which tests run on a PR, where end-to-end tests run, retries, uploaded test reports, scheduled runs and the labels they read, its PR template, and any changelog or change-file tooling. With more than 3 repos, read them in parallel with one read-only search subagent per repo at the Light tier, and have each return these facts in a fixed list.
3. **Fill in the template.** Every command and path must come from a file you read; name it in a comment when it isn't obvious. A section you found nothing for stays `none found`, never a guess. Fill *Helper skills* only from skills the docs name, and leave the rest `none`. Fill *Roadmap* only from a link the user gives, and *Backlog*'s hierarchy from the Jira project's issue types (`listJiraProjectIssueTypesMetadata` through `executeRead`) when Jira is connected; leave the rest `none found`. Delete the template's instruction comments.
4. **Show** the whole profile in the chat, and list the sections left `none found`.
5. **Ask** `Save it to ~/.config/devflow/profile.md (Recommended)`, `Change some sections first (I'll say which)`, or `Don't save it`. If that file exists already, show what would change, and offer `Save it as profile-<workspace folder name>.md` too. Save only after the user agrees.

## Check the model tiers

Checks whether the tiers table in "Models" in [conventions.md](conventions.md) is still current, following its "How the tiers are checked" rules exactly. This doesn't need the config, and runs the same for everyone.

1. **Read** the "Models" section: the table, the "Tiers changed" line and the rules.
2. **Fetch** the three source pages with the web tool. If one fails or its model tables are missing, say so, and check only the columns you could read. Never fill in prices or model names from memory.
3. **Apply the rules:** for each Cursor family, find its newest eligible model and its prices, and compute the ticket cost. Build the new table: the same tiers and families, models cheapest first, without the ones above a ceiling. Check the Claude Code aliases and the Codex recommendations as rule 9 says.
4. **Report** in the chat, with the date the pages were read:
   - one row per tier: the current models, the proposed models with their ticket cost, and why each change is made (new version, price change, above the ceiling, promotion ending, new recommendation);
   - the flagged models and the candidates from rule 8, each with its ticket cost;
   - or one line saying the table is current.
5. **Stop here** if nothing changed, or if this skill's folder isn't in a git clone of the devflow-skills repo (`git -C <this folder> remote get-url origin` doesn't name `devflow-skills`). An installed copy can't update the shared table: say the maintainers update it, and that the next skills update brings the change.
6. **Ask** `Update the tiers table (Recommended)` or `Leave it as it is`.
7. **Update** the clone:
   - in [conventions.md](conventions.md): the table, the "Tiers changed" line (today's date and what changed, in one sentence), and the example models and slugs in "Models" when they name a model that changed;
   - in the repo's `README.md`: the tiers table under "Choosing a model", and the example slugs under "Setup".

   Don't commit or push: that follows "Actions that need approval" in the conventions. Then offer to run the "Choose the subagent models" step of the setup, so the user's own subagent models follow.

### Scheduled check

The maintainers may set up a scheduled run of this check, e.g. a monthly Cursor Automation. It has no one to ask. When its prompt says it's the scheduled check:
- Follow steps 1 to 5. If nothing changed, end with the report and change nothing.
- Otherwise, skip step 6. Create the branch `model-tiers-YYYY-MM-DD` from the default branch, make the step 7 edits, and commit them as `Update the model tiers: <what changed>`.
- Push the branch and open a PR to the default branch. Use the same title as the commit, and the step 4 report as the description. End the description with: "After merging, people who installed with `npx skills` get it with `npx skills update -g`; their next chat offers to update their subagent models."
- If a PR from an earlier check is still open, update its branch instead of opening a second one.
- Never push the default branch, merge, change anything outside `skills/devflow-setup/conventions.md` and `README.md`, or touch another repo.
