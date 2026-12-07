---
name: devflow-peer-review
description: Use when the user runs /devflow-peer-review or $devflow-peer-review with a colleague's PR link. Runs independent reviewer agents in a temporary worktree, verifies their findings, drafts tagged inline comments, asks per comment, and posts a comment-only or pending review after approval.
disable-model-invocation: true
---

# Review a colleague's PR

First read [conventions.md](../devflow-setup/conventions.md), in the `devflow-setup` skill folder next to this one. It explains where to read `<workspace_root>` and the profile from, and defines the question format and the actions that need approval.

If that file doesn't exist, the `devflow-setup` skill isn't installed: stop, and tell the user to install it with `npx skills add IvanPKostadinov/devflow-skills -g -a <agent> --skill devflow-setup` (`<agent>` is `cursor`, `claude-code` or `codex`, for the agent you run in), then start a new chat. If it exists, check the other skills this one needs, as its "Installed skills" section describes, read the profile, as its "Profile" section describes, then check whether the model tiers changed, as "When the tiers change" in its "Models" section describes.

The input is a PR URL, or a number with its repo (`web#123`). If it's missing, ask. Take `<owner>` and `<repo>` from the URL, or from the repo's remote (see "Code host" in the conventions). This skill needs `gh`; if `gh auth status` fails, say so and stop.

For your own work, use `devflow-self-review` before the PR, and `devflow-pr-feedback` to answer comments on your PR.

Track progress with this checklist:

```
- [ ] 1. Read the PR
- [ ] 2. Check out the head in a temporary worktree
- [ ] 3. Choose the lenses
- [ ] 4. Run the reviewers in parallel
- [ ] 5. Verify the findings and draft the comments
- [ ] 6. Ask per comment
- [ ] 7. Post the review, only when approved
- [ ] 8. Clean up and wrap up
```

## 1. Read the PR

Change nothing in this step.

1. Metadata, threads and comments:

   ```bash
   gh api graphql -F owner=<owner> -F repo=<repo> -F pr=<number> -f query='query($owner:String!,$repo:String!,$pr:Int!){repository(owner:$owner,name:$repo){pullRequest(number:$pr){url title body author{login} isDraft headRefName headRefOid baseRefName reviewThreads(first:100){nodes{isResolved path line comments(first:20){nodes{author{login} body}}}} comments(first:100){nodes{author{login} body}} reviews(first:50){nodes{author{login} state body commit{oid}}}}}}'
   ```

2. CI: `gh pr checks <number> -R <owner>/<repo>`.
3. **Your own PR:** if the author is you (`gh api user --jq .login`), stop and point to `devflow-self-review` and `devflow-pr-feedback`.
4. **Re-review:** if you already reviewed this PR, take the commit of your latest review (`reviews[].commit.oid`) and ask: `Review only the commits since my last review (Recommended)` or `Review the whole PR again`.
5. **Jira:** take the key from the title or the branch. Never guess one. Fetch the issue and its parent Story with `getJiraIssue` (`view: "evidence"`). No key, or Jira isn't reachable: say so; the requirements lens then checks the PR description only. With a key, rename the chat as "Chat title" in the conventions describes, with the action `Peer review`. Take the title from the Jira issue, or from the PR title when Jira isn't reachable.
6. **Points already made:** list the open points from unresolved threads and from other reviewers' comments and review bodies, with their file and line. Reviewers won't repeat them.

## 2. Check out the head in a temporary worktree

Leave the user's checkout of the repo as it is: its branch, its changes and its stash.

```bash
git -C <workspace_root>/<repo> fetch origin <baseRefName>
git -C <workspace_root>/<repo> fetch origin pull/<number>/head   # FETCH_HEAD is now the PR head
dir=$(mktemp -d "${TMPDIR:-/tmp}/peer-review-<repo>-<number>-XXXX")
git -C <workspace_root>/<repo> worktree add --detach "$dir" FETCH_HEAD
```

- Check that `git -C "$dir" rev-parse HEAD` equals `headRefOid`. If it doesn't, the PR moved: fetch again.
- Pin the base with `git -C "$dir" merge-base origin/<baseRefName> HEAD`, and the summary with `git -C "$dir" diff --stat <base>...HEAD`.
- If the repo isn't in `<workspace_root>`, ask before cloning it.

## 3. Choose the lenses

| Lens | Runs when | Brief |
|------|-----------|-------|
| **Requirements**: Jira and the PR description | Always | [briefs/peer.md](briefs/peer.md) + the shared rules + [briefs/requirements.md](briefs/requirements.md) |
| **Code**: correctness, regressions, tests, repo rules | Always | [briefs/peer.md](briefs/peer.md) + the shared rules + [the review-task code brief](../devflow-self-review/briefs/code.md) |
| **Design system** | The diff changes UI files | The helper skill for the `design-system-review` role, in review mode |
| **Architecture** | The diff changes contracts, migrations, jobs, queues or event streams | The helper skill for the `architecture-review` role |
| **Extra** | A skill resolves for the role | The helper skill for the `extra-code-review` role |

"The shared rules" are the "Rules for findings" and "What to return" sections of [the review-task shared brief](../devflow-self-review/briefs/shared.md). Resolve the helper-skill lenses as "Helper skills" in the conventions describes; a lens whose role doesn't resolve is skipped and named in the coverage. Add the profile's *Review checks* to the code lens's brief.

## 4. Run the reviewers in parallel

Launch one general subagent per lens, all in the same message: the code lens on the review model, and the other lenses at the Balanced tier (see "Models" in the conventions). Fill in [briefs/peer.md](briefs/peer.md) with the pinned target, the PR context, the CI summary and the points already made. For the requirements lens, paste the Jira text. Without general subagents, run the lenses one after another in this chat, each from its brief only, and say in the summary that they weren't independent.

For the helper-skill lenses, tell the subagent to read the helper skill at its full path and follow it in review mode on the worktree, and to return findings in the shared format. Every subagent is told it must not edit files, change git state, comment on the PR, or change Jira or Confluence.

Don't pass your own opinion of the PR, and don't share one lens's output with another.

## 5. Verify the findings and draft the comments

1. **Verify each finding** in the worktree, and drop the wrong ones. Drop findings already raised by someone else. Don't add findings of your own.
2. **Merge duplicates** that describe the same problem at the same place.
3. **Overall verdict**, as in [the review skill](../devflow-self-review/SKILL.md) step 4: `needs redesign`, `needs improvement`, `incomplete` or `pass`.
4. **Draft one comment per finding,** written to the author: kind, specific, with the reason and a suggested fix. Start it with a tag:

   | Finding | Tag |
   |---------|-----|
   | Must fix | `blocking:` |
   | Should fix | `suggestion:` |
   | Consider | `nit:` or `suggestion:` |
   | Impact starts with `Hypothesis:` | `question:`, asked as a question |

   - **Inline** when the finding points at a line in the diff, on the new side. GitHub only accepts inline comments on lines in the diff; anything else goes in the summary.
   - For a small, certain replacement, add a GitHub suggestion block (` ```suggestion `) with the exact new lines.
5. **Draft the summary,** the review's body: one or two sentences on the overall impression, the points that aren't inline, and what wasn't checked (the coverage), e.g. "CI was still running".

## 6. Ask per comment

Write the review in the chat first:
- the verdict and the lens verdicts, and the acceptance criteria checklist if Jira was found;
- each drafted comment with its finding ID, `path:line` or "summary", and its full text;
- the summary text.

Then ask with the question tool, one question per comment, naming the finding and its place, e.g. `F2 suggestion at src/x.ts:42: post it?`:
- `Post it inline (Recommended)`, or `Put it in the summary` when it can't be inline;
- `Change the wording`;
- `Drop it`.

With more than 8 comments, ask instead with one multiple-choice question listing them all, the blocking ones pre-recommended. After any wording change, show the new text and ask again.

## 7. Post the review, only when approved

1. Show the final review: the summary and every inline comment with its place. Then ask: `Create a pending review I'll check and submit on GitHub (Recommended)`, `Post it now as a comment-only review`, `Don't post`.
2. Re-read `headRefOid`. If the PR moved since step 2, say so: inline comments may land on outdated lines. Ask whether to post anyway or review the new commits.
3. Write the payload to a temporary file outside every repo and `<tickets_dir>`:

   ```json
   {
     "commit_id": "<headRefOid>",
     "body": "<summary>",
     "event": "COMMENT",
     "comments": [
       { "path": "src/x.ts", "line": 42, "side": "RIGHT", "body": "suggestion: ..." },
       { "path": "src/y.ts", "start_line": 10, "line": 14, "side": "RIGHT", "start_side": "RIGHT", "body": "blocking: ..." }
     ]
   }
   ```

   For a pending review, leave out `event`.
4. Post it with `gh api --method POST repos/<owner>/<repo>/pulls/<number>/reviews --input <file>`. If GitHub rejects a comment's line, move that comment into the summary, show the change, and ask again.
5. Give the review's link. For a pending review, say it's visible only to the user until they submit it on GitHub.

Never approve or request changes, unless the user explicitly asks for one. Then show the event and the text, and ask again. Never resolve threads, edit or delete others' comments, merge, or push to the PR's branch.

## 8. Clean up and wrap up

1. Remove the worktree, also when the review stopped early: `git -C <workspace_root>/<repo> worktree remove --force "$dir"`.
2. Summarize: the verdict, what was posted (or not) and where, what wasn't checked, and the points left for the author. If a check fails, suggest `devflow-pr-checks <PR link>` to find out whether the PR's changes caused it. Suggest running the skill again after the author pushes; it then offers to review only the new commits.
