# CI reference

How to read a failing check, for any project on GitHub. What's specific to this project (which tests run on a PR, where end-to-end tests run, the baseline runs, the labels that change checks, the owners) comes from the profile's *CI checks*. Without it, find those facts in the repo's `.github/workflows/` as the last section describes, and suggest adding *CI checks* to the profile.

## GitHub Actions

- **Ids:** take the run id from the check's `link` (`https://github.com/<owner>/<repo>/actions/runs/<run id>/...`). Take the job id from the run, not from the link, whose number isn't always the job id: `gh run view <run id> -R <owner>/<repo> --json jobs --jq '.jobs[] | {name, databaseId, conclusion}'`, matching the check's name. The job's `databaseId` is also its check run id.
- **Names:** a job from a reusable workflow shows as `<caller job name> / <job name>`, one level per call. Find the workflow file with `gh api repos/<owner>/<repo>/actions/runs/<run id> --jq .path`.
- **Annotations:** `gh api repos/<owner>/<repo>/check-runs/<job id>/annotations` gives the `::error::` lines, often with a file and line. Test runners that report to GitHub put their summary and each failed attempt's error here.
- **Logs:** `gh run view <run id> -R <owner>/<repo> --job <job id> --log-failed` for the failed steps, `--log` for the whole job. Step results: `gh run view <run id> -R <owner>/<repo> --json jobs --jq '.jobs[] | select(.databaseId==<job id>) | .steps'`.
- **Attempts:** `gh run view <run id> --json attempt`; an earlier attempt with `--attempt <n>`.
- **Artifacts:** list them with `gh api repos/<owner>/<repo>/actions/runs/<run id>/artifacts --jq '.artifacts[] | {name, expired}'`, then download one with `gh run download <run id> -R <owner>/<repo> -n <name> -D <dir>`. Their retention is set in the workflow (`retention-days`).
- **Base-branch runs:** `gh run list -R <owner>/<repo> --workflow <file>.yml --branch <base> --limit 10 --json databaseId,conclusion,headSha,createdAt,url,event`. Then the matching job: `gh run view <id> -R <owner>/<repo> --json jobs --jq '.jobs[] | select(.name == "<job name>") | {conclusion, databaseId, url}'`.
- **Other PRs:** the same command with `--event pull_request` instead of `--branch`, and `headBranch` in `--json`.
- **Owners:** the profile's *CI checks*, otherwise `CODEOWNERS` at the repo root, in `.github/` or in `docs/`.

## Other CI systems

A check whose link isn't `/actions/runs/` comes from another system (for example CircleCI, Buildkite, Jenkins, or a coverage or deploy service). `gh pr checks` gives only its state, description and link. Use the system's CLI when it's installed and logged in; otherwise give the user the link and work from what they paste.

## Infrastructure signs

These are unrelated to the PR, unless the PR changes what failed: a workflow file, a shared action, the lockfile, a `Dockerfile` or a Compose file.

- the checkout step failed;
- the package registry or proxy answered `401`, `403` or `5xx`;
- a Docker pull, login or build-cache error;
- an OIDC or cloud credential error;
- `The runner has received a shutdown signal`, `lost communication with the server`, `No space left on device`;
- an artifact upload or download error;
- `exceeded the maximum execution time` in a setup step, before any test ran;
- an end-to-end test that failed on a network error (`socket hang up`, `ECONNRESET`, `502`, `503`) from the environment it runs against.

## Test runners

Each runner has its own way of retrying and reporting. Read the runner's config in the repo to know which apply:

| Runner | Retries on CI | Flaky marker | Evidence |
|--------|---------------|--------------|----------|
| Playwright | `retries` in `playwright.config.*` | `N flaky` in the summary: passed on a retry, didn't fail the job | The HTML report (screenshots, traces, videos when configured), JUnit XML when a `junit` reporter is set, `error-context.md` in `test-results/` |
| Cypress | `retries` in `cypress.config.*` | `(attempt n of m)` in the log | Screenshots and videos folders, when uploaded |
| Jest | `jest.retryTimes()` in setup files | Retries in the log | JUnit XML when `jest-junit` is set |
| Vitest | `retry` in `vitest.config.*` | `retry` in the reporter output | JUnit or JSON reporter output |
| pytest | `--reruns` (`pytest-rerunfailures`) | `RERUN` in the output | `--junitxml` output |

When a runner retries, a failed job means the test failed on every attempt in that run. Compare the attempts' errors: different errors in the same test (a network error, then a timeout) point to the environment; the same assertion failing every time points to the code or the data.

## Finding the project's facts in the workflows

When the profile has no *CI checks*, look in each repo's `.github/workflows/`:

- **What runs on a PR:** workflows with `on: pull_request`, and the `paths` or change-detection steps that pick which packages or tests run.
- **Summary checks:** jobs that only look at `needs.<job>.result`, such as a merge-requirements gate.
- **Baseline runs:** workflows with `on: schedule` on the default branch, which run the same tests without any PR: `rg -l "schedule:" .github/workflows`.
- **Labels:** `rg -n "labels" .github/workflows` finds the labels that run more tests, or let a failing check pass. A workflow that reads labels at run time only sees a new label when it runs again: `pull_request` doesn't start on `labeled` unless its `types` list it.
- **Where end-to-end tests run:** the URL or environment they get (`BASE_URL`, a preview deploy, a Compose stack), and whose data and backend that is.
