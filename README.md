# agentic-undo-redo testbed

Throwaway sandbox for exercising [`agentic-undo-redo`](https://github.com/ak5/agentic-undo-redo) end-to-end. Some text. You install the plugin, ask Claude to manipulate the text, then `/undo`. That's the loop.

## Why a separate test repo

The interesting test case is "open Claude Code in a directory that **isn't yet a git repo**" — that exercises the full `/agentic-undo-redo-init` path: auto `git init`, then `jj git init --colocate`. This repo holds the source files in [`source/`](source/) and ships a [`bootstrap.sh`](bootstrap.sh) that copies them into a fresh non-git directory of your choice.

If we put the materials at the root, then opening Claude Code there would land you inside an existing git repo (this one), and init would skip the auto-git-init branch.

## What's here

| | |
|---|---|
| [`source/story.md`](source/story.md) | A short paragraph. Ask Claude to rewrite, condense, change tone, set in a different place. |
| [`source/notes.md`](source/notes.md) | Aphorisms list. Ask Claude to reorder, expand, distill. |
| [`bootstrap.sh`](bootstrap.sh) | Copies the source files to a fresh non-git directory and tells you what to do next. |

## Run a test

```sh
git clone https://github.com/ak5/agentic-undo-redo-testbed
cd agentic-undo-redo-testbed
./bootstrap.sh                    # default — copies into ~/aur-test
# or
./bootstrap.sh /tmp/aur-test      # copies into /tmp/aur-test (avoids ~/Projects git tree)
```

Then **open Claude Code in the target directory** (the one you bootstrapped into — `~/aur-test` or wherever).

Inside Claude Code:

```
/agentic-undo-redo-init
```

That runs `git init` (because the dir isn't a git repo) and then `jj git init --colocate`.

Now have a normal conversation:

```
> Rewrite story.md to be set in a desert instead of a coast.

[Claude edits the file]

> /undo

↩  undone — restored to op …
M story.md (+8, -8)

> /redo

↪  redone — restored to op …
M story.md (+8, -8)
```

That's the verification.

## Test scenarios worth running

1. **Single-turn undo** — ask for one edit, `/undo`, confirm the file reverted.
2. **Multi-turn undo** — three different prompts each making an edit, `/undo` three times, watch each turn revert in order.
3. **Lint A/B trick** (text version) — ask Claude to introduce a deliberate factual error in `story.md`, `/undo`, eyeball the original, `/redo`, eyeball the corruption. The diff between the two is exactly what the agent did.
4. **Redo invalidation** — edit, `/undo`, then submit a new prompt with a new edit. `/redo` should report "nothing to redo" — the new prompt cleared the redo stack.
5. **Stack inspection** — after several turns, `/undo-stack` to see how the history looks.
6. **Multi-file** — ask Claude to edit both `story.md` and `notes.md` in one turn. `/undo` should revert both atomically.

## Future test cases

Tracked in [issue #1](../../issues/1). Each gets its own `cases/<scenario>/` subdir when we exercise it. Planned scenarios include nested subrepos, monorepos, worktrees (negative case), submodules, cross-session interference, existing settings.json hooks (idempotent merge), and more.

## Cleanup

```sh
# nuke the bootstrapped test dir
rm -rf ~/aur-test                       # or wherever you bootstrapped to

# nuke this clone
cd ~ && rm -rf ~/Projects/agentic-undo-redo-testbed
```
