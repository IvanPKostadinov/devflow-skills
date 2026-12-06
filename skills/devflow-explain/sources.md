# Where to look

Starting points for the investigation in step 3. Repo names mean folders under `<workspace_root>`. Repos change: if a path doesn't exist, search for it rather than trusting a doc, and say what you found. A repo's `AGENTS.md`, `ARCHITECTURE.md` and `docs/` win over the profile.

## Read first in every repo you touch

`AGENTS.md`, `ARCHITECTURE.md`, `README.md`, `docs/` and any ADRs. They often state the reasoning behind the design, which Layer 2 and Layer 3 need.

## Repos by role

Take the repos and what each one does from the profile's *Repos by role*. Without a profile, list the git repos in `<workspace_root>` and read the first lines of each README to tell the frontend, the backend services, the shared packages and the infrastructure apart. If `devflow-tech-design` is installed, `../devflow-tech-design/contracts.md` says what counts as a contract; the profile's *After a contract change* says how this project syncs types.

When the flow crosses into a repo that isn't cloned under `<workspace_root>`, say so and explain that hop from its API spec or docs.

## Per kind of topic

- **Product feature:** start from the field or screen in the frontend; follow the form state to the request; then the service that receives it, its contract, its storage, and any call to an external platform. Find how errors get back to the UI.
- **Data pipeline:** start from where the data is shown, then find what reads it, where it's stored, and the job or consumer that fetches or computes it.
- **CI:** start from the PR's checks (`gh pr checks`), then the workflow file behind each check, the jobs and steps, the shared actions they call, and the scripts those run. Note what triggers each workflow (`on:`), what runs in parallel, what's cached, and what blocks a merge.
- **Environments and deploys:** start from the command the developer runs, then the scripts or CLI behind it, the manifests or config it applies, and what ends up running. The profile's *Verify methods* names the test environments.

## Documentation skills and tools

Use these when they're available; carry on without them otherwise, and don't authenticate a tool unasked.

| Skill or tool | For |
|---------------|-----|
| The helper skill for the `domain-docs` role (see "Helper skills" in the conventions) | the product's domain and architecture docs |
| The helper skill for the `contracts-guide` role | how contracts are defined and synced |
| Atlassian MCP (`searchConfluence`, `getConfluenceContent`) | design docs, specs and runbooks on Confluence |
| A service catalog or observability MCP, when one is connected | who owns a service, how services depend on each other, what runs in production |

## Official docs

- **External platforms:** the API docs and product help the profile's *External platforms* lists.
- **Tools:** the official docs of the tool the topic is about, for example [GitHub Actions](https://docs.github.com/en/actions) and its [workflow syntax](https://docs.github.com/en/actions/writing-workflows/workflow-syntax-for-github-actions), or the [Kubernetes docs](https://kubernetes.io/docs/home/).

Prefer the official docs over blog posts, note the API version they describe, and add the date read.
