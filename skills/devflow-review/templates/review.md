# Review: T<n> <KEY> <Task title>

## Round 1 (YYYY-MM-DD)

**Overall: <pass / needs improvement / needs redesign / incomplete>**

**Reviewed:**

| Repo | Branch | Base | Head | Files |
|------|--------|------|------|-------|
| `<repo>` | `<branch>` | `<base sha>` | `<head sha>` + uncommitted | <n> |

### Lenses

| Lens | Verdict | Note |
|------|---------|------|
| Requirements | <verdict> | <one line> |
| Code | <verdict> | <one line> |
| Design system | <verdict / skipped: no UI files / skipped: no skill for design-system-review> | <one line> |
| Architecture | <verdict / skipped: …> | <one line> |
| Extra | <verdict / skipped: no skill for extra-code-review> | <one line> |
| Bugbot | <ran / not run> | <one line> |

**Requirements sub-verdicts:**
- Jira is clear: <Yes / Partly / No>: <one line>
- Plan matches Jira: <Yes / Partly / No>: <one line>
- Implementation matches plan: <Yes / Partly / No>: <one line>

### Findings

#### Must fix

- **F1: <short title>** · <Lens> · Status: Open <!-- Open | Fixed | Won't fix (<reason>) | Deferred (<where>) -->
  - **Where:** [`<repo/path/file.ts:line>`](<absolute path>)
  - **Requirement:** "<quote>" (<source>) <!-- Requirements lens only -->
  - **Evidence:** <what the code does>
  - **Impact:** <what breaks; prefix "Hypothesis:" when not proven>
  - **Suggested fix:** <change>

#### Should fix

- **F2: <short title>** · <Lens> · Status: Open
  - …

#### Consider

- **F3: <short title>** · <Lens> · Status: Open
  - …

### Coverage

- <what wasn't checked and why, or "Complete">

### Jira differences since planning

- <difference and impact, or "None">

### Outcome

- **Chosen by the user:** <F1, F2 / none> (decision D<n>)
- **Plan changes:** <none / what changed>
