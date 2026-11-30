# Guided mode

In guided mode the user writes the code. For each Step you show the changes as numbered blocks. The user types them in, or picks blocks for you to add. Everything else in [SKILL.md](SKILL.md) still applies: blocking questions, the stop-and-ask rules, never hand-editing generated files, verification limits, and progress notes.

Guided mode always pauses after each Step.

## 1. Show the Step's blocks

Write in the chat, before any question:

1. **What and why:** two or three lines on what the Step changes and why.
2. **The blocks**, numbered across the whole Step (`Block 1`, `Block 2`, …). Each block has, in this order:
   1. **Heading:** `### Block <n>: <path>, <lines>, <where>`.
      - The path is relative to `<workspace_root>`, shortened in the middle when long (`api/.../handlers/getOrder.ts`). Write `same file` instead when the previous block was in the same file.
      - `<lines>` are the lines this block replaces, numbered as in the file now, like the jump target: `line 75` or `lines 75-92`. For a block that only adds code, write `after line <n>`; for a new file, `new file`. Don't count the unchanged context lines.
      - "Where" names the function, component or neighbouring code.
   2. **Jump target:** a fenced block with no language tag holding only `<absolute path>:<line>`. Nothing else goes in it, so its Copy button copies exactly the path and line, which the editor's quick-open accepts to jump to that line. Use the absolute path: a relative one only matches when that repo is the open workspace.
      - `<line>` is the first changed line. For a pure insertion, it's the line the new code goes after.
      - For a new file, use the absolute path alone, and say the file doesn't exist yet.
   3. **Note:** one or two sentences on what this block changes and why it's needed. Don't walk through the code, which is right below, or repeat the Step's "What and why". Mention links between blocks when they matter ("Add this together with Block 1", "Blocks 11 and 12 use this").
   4. **The change:** one fenced block tagged `<language> diff`, with the file's language tag (`ts diff`, `tsx diff`, `py diff`, `yaml diff`, `sql diff`). Every line starts with one character:
      - `+` for an added line, including an added blank line;
      - `-` for a removed line, with its text exactly as in the file;
      - a space for an unchanged line. Show 2 to 6 unchanged lines around the change, enough to recognise the spot.

      Keep the code's own indentation after that first character. A new file is all `+` lines.
3. **Keep blocks small:** one function, one hunk, one import group. Don't put two files in one block.
4. **Order them so the code compiles early:** producer before consumer, types before their users. Say when the code won't compile until a later block is in.
5. **Keep line numbers valid:** take every line number from the file as it is now. When a file has several blocks, number them from the bottom of the file up, so applying them in order never shifts the lines of the blocks still to come. When you show a corrected or repeated block, re-read the file and give the current line.

Example block, with `<workspace_root>` expanded to the real path in the chat:

````markdown
### Block 2: api/.../orders/getDiscountResolver.ts, line 75, the `deps` parameter of `resolveWithCoupon`

```
<workspace_root>/api/src/lib/checkout/resolvers/orders/getDiscountResolver.ts:75
```

Drop `Required<>` from `deps`. With it, Block 1's optional flag would become mandatory here and break the type-check. Add this together with Block 1.

```ts diff
 const resolveWithCoupon = async (
   opts: {
     couponCode: string;
     originalCouponCode?: unknown;
   },
-  deps: Required<ResolverDependencies>
+  deps: ResolverDependencies
 ): Promise<DiscountFields> => {
```
````

Show only what this Step needs. Commands are not blocks: list sync and generation commands (type generation, migrations, type syncs, change files) separately, under "Commands I'll run". Never turn a generated or copied file into a block.

## 2. Let the user choose who applies each block

Don't ask with the question tool after the blocks: the user reads them and starts typing first. End the message with this footer, then end the turn:

```markdown
**When you're ready:**
- `pick`: choose with checkboxes which blocks I add
- `add 2 5`: I add Blocks 2 and 5 right away
- `done`: you've made the changes yourself, and I check them
- `explain 9`: I explain Block 9, or say what you'd like changed
- `run`: I run the commands listed above
```

Leave out the `run` line when the Step has no commands. Accept the commands loosely (`add 2, 5`, `add all`, `pick please`, "I'm done"), and treat any other message as a question or a change request.

- **`pick`:** first check the diff, so you offer only blocks that aren't in the code yet. Then ask with the question tool, using multi-select: one option per remaining block, `Block <n>: <file name>, <lines>, <where>`, then `All remaining blocks`, then `None; I'll do the rest myself`. Treat the answer like `add`.
- **`add <numbers>` or `add all`:** apply exactly what each block shows, nothing more: remove the `-` lines and add the `+` lines, without the first-column characters. Before editing, check that the unchanged and `-` lines still match the file. If they don't (the user edited it meanwhile), show the block again against the current code instead of guessing. Then say which blocks you added, list the ones still left to the user, and end with the footer again. When none are left, check the user's earlier edits, if any, as in "3. Check the user's edits", then go on to "4. Verify".
- **`done`:** check the user's edits, as in "3. Check the user's edits".
- **`explain <number>`, or a change request:** answer, update the blocks if needed, show the changed blocks in full, and end with the footer again.
- **`run`:** run the commands listed under "Commands I'll run", then report the result. Typing `run` counts as the user's approval for those commands only.

## 3. Check the user's edits

Do this every time the user says they've applied blocks themselves, before verifying or moving on. Never skip it, even for a one-line block.

1. Run `git diff` (and `git status` for new files) on the files of the user's blocks.
2. Compare each block with what's in the file:
   - **Applied as shown:** nothing to say.
   - **Missing or partly applied:** name the block and the missing part.
   - **Typos and slips:** wrong names, missing imports, unbalanced brackets, a wrong spot in the file, leftover old code, edits to the wrong file.
   - **Leftovers from copying a block:** a `+`, `-` or extra space at the start of a line, or a `-` line that's still in the file. The Copy button on a diff block copies all of these.
   - **Deliberate differences** (renamed variable, different structure): check they keep the Step's behavior. Don't silently "fix" them; if one is wrong or risky, explain why and ask whether to keep it.
   - **Changes outside the blocks:** name them, and ask whether they belong to this Task.
3. Report the result in chat as a short list per block. For each problem, show a corrected block, then end with the footer from "2. Let the user choose who applies each block", which now covers only the corrected blocks.
4. Continue to verification only when every block is in, or the user has accepted the differences.

## 4. Verify

Run the Step's "Verify" line, type-check and lint yourself, as in step 4 of [SKILL.md](SKILL.md). These are commands, not code edits.

When verification fails, don't edit the code. Explain the failure, show the fix as a new block, and end with the footer from "2. Let the user choose who applies each block". If the user applies it, check it as in "3. Check the user's edits" again. The two-attempt limit and the bug's three-attempt limit from [SKILL.md](SKILL.md) count these rounds.

## 5. Record and pause

Add to the Step's progress note who applied the code: `Applied by: user`, `Applied by: agent (blocks 1, 3)` or `Applied by: mixed (agent: blocks 2; user: blocks 1, 3)`, plus any accepted differences from the blocks.

Then pause with the options from step 4 of [SKILL.md](SKILL.md), replacing `Run all remaining Steps without pausing` with `Switch to agent-implemented Steps for the rest of the Task`. Note a switch in the progress notes.

## 6. Outside step 4

The same blocks, choices and checks apply to code changes in later steps when the Task is in guided mode:
- stale-doc fixes and release files in "5. Finish the Task";
- review fixes in "6. Offer a review";
- fixes for a failed pre-commit hook in "7. Commit and push".

## 7. Resuming

When a guided Task resumes in a new chat, compare the current diff with the progress notes and the plan's Step. Treat code that's already in as applied by the user, and check it as in "3. Check the user's edits" before showing the remaining blocks.
