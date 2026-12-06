# Verify: <KEY> <Story summary>

**Verdict: <Accepted | Accepted with known issues | Not accepted | In progress>** · Signed off by <name>, YYYY-MM-DD

- **Environment:** <local | the test environment's name and URL> · **Build:** <commit, version or preview link>
- **Tasks verified:** <T1 PROJ-1235 (merged), T2 PROJ-1236 (merged)>; not merged: <none>
- **Results:** <n> Pass · <n> Fail · <n> Blocked · <n> Not run

## Cases

| # | Covers | Case | How | Result | Evidence |
|---|--------|------|-----|--------|----------|
| V1 | AC1 | <main path> | Automated: `<test name>` | Pass | <command and the passing line> |
| V2 | AC1 | <error state> | Agent | Fail | <what happened> |
| V3 | NFR2 | <constraint check> | Manual | Pass | <the user's note> |
| V4 | Regression | <neighbouring flow> | Manual | Not run | <why> |

### V2: <case title>

- **Preconditions and test data:** <account, data, feature gate state>
- **Steps:**
  1. <step>
- **Expected:** <observable result, quoting the criterion>
- **Actual:** <filled in when run>

<!-- One "### V<n>" section per case that isn't fully described by its table row. -->

## Exploratory charter

- <what to try, and for how long>
- **Notes:** <what the session found>

## Failures

| Case | What happens | Decision | Follow-up |
|------|--------------|----------|-----------|
| V2 | <summary> | <Fix in T<n> \| Bug \| Known issue \| Criterion is wrong> (D<n>) | <prompt, bug key or new wording> |
