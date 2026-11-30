# Split of T<n>: <ORIGINAL-KEY> <original summary>

Split on YYYY-MM-DD (see decisions D<n>). Each section below is one new Jira issue: the summary is the title, and everything under "Description" goes into the issue description.

## <NEW-1>: <summary>

- **Issue type / parent:** <Task> under [<PARENT-KEY>](<jira_site>/browse/<PARENT-KEY>)
- **Copied from the original:** labels <…>, components <…>, sprint <…>, fix version <…>, assignee <…>
- **Story points:** <n / blank>

### Description

Part of [<PARENT-KEY>](<jira_site>/browse/<PARENT-KEY>). Split from [<ORIGINAL-KEY>](<jira_site>/browse/<ORIGINAL-KEY>) so each change can be merged and deployed on its own.

**Scope**
- <what this issue covers>
- Out of scope: <what the other new issues cover>

**Acceptance criteria**
- [ ] <criterion>
- [ ] Behind the `<feature gate>` feature gate; with it off, behavior is unchanged.

**Implementation notes**
- Repos: <`api`, `web` (`packages/<package>`)>
- <one or two lines on the approach, or the key files>

**Dependencies**
- <Blocked by <NEW-0>: must be merged first / must be deployed first; or none>

<!-- Repeat "## <NEW-n>" for every new issue. -->
