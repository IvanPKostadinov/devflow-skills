# Release: <version or M<n>> <name>

**Decision: <Go | Go with conditions | No go>** by <name>, YYYY-MM-DD (D<n>) · **Released:** <YYYY-MM-DD, or not yet>

- **Scope:** <M<n> / fix version / keys> · **Repos:** <api (v1.4.0), web (v2.1.0)>
- **Since:** <last tag per repo>

## What ships

| Issue | Type | Summary | Merged code | Verified | Status |
|-------|------|---------|-------------|----------|--------|
| [PROJ-1234](<jira_site>/browse/PROJ-1234) | Story | <summary> | <PR links> | Accepted | Done |

**Merged without an issue in scope:** <commits or PRs, or none>
**Left out of this release:** <issues, and how they're kept out: gate off or reverted>

## Readiness

| Check | Result | Evidence |
|-------|--------|----------|
| Scope is done | Pass \| Fail \| Unknown | <…> |
| Verified | | |
| No blocking bugs | | |
| CI is green | | |
| Migrations | | |
| Contracts and deploy order | | |
| Feature gates | | |
| Release files | | |
| Monitoring | | |
| Open findings | | |

**Conditions:** <what must be true before or during the deploy, or none>

## Release notes for users

<What's new and what's fixed, in plain language. No issue keys.>

## Release notes for the team

- **Issues and PRs:** <links>
- **Migrations:** <name, safe to roll back or not>
- **Feature gates:** <gate: off | on | gradual>
- **Contract changes:** <what, and the deploy order>
- **Known issues:** <from the verifications and reviews>

## Deploy and rollback checklist

**Before**
- [ ] <step>

**Deploy** (in this order)
- [ ] `<repo>`: <command or pipeline>, to <environment>; check: <how you know it worked>

**Right after**
- [ ] <smoke check>

**Watch** for <how long>
- <signal>: roll back when <threshold>

**Roll back** (reverse order)
- [ ] `<repo>`: <how>; can't be undone: <what, or nothing>

## After the release

- **Smoke checks:** <results>
- **Watch period:** <what was seen>

## Retrospective

- **Went well:** <…>
- **Didn't go well:** <…>
- **Change next time:** <…, and where it was recorded>
