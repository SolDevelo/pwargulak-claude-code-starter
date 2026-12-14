---
name: wrap
description: Close the current task. Move durable facts into the notes, append a runbook section, then tell me to /clear.
argument-hint: "[optional task name]"
disable-model-invocation: true
---

The current task is finished. Close it before the context is cleared, so the next session loses nothing it needs.

Task: $ARGUMENTS (if empty, infer it from this session).

The notes live in `~/claude-notes` (or `$CLAUDE_NOTES`). `<repo>` is the name of the top-level directory of the git
repo this session worked in.

## Steps

1. **Check the boundary.** If the task is still failing, say so and keep working; a note for broken work is worse
   than none.
2. **Promote durable facts.** For each fact from this session that would change how a later session acts:
   - true in this project only → `projects/<repo>.md` (create it from `projects/example.md` if absent);
   - true in every project → `CLAUDE.md`. The bar is high here: it is loaded in every session.

   Check what is already there first; update a line in place rather than adding a second copy. Leave out anything
   the next session would not act on.
3. **Append a runbook section** to `runbooks/<repo>.md` (create it with `# <repo> runbook` if absent):

   ```markdown
   ## <Task name> — <YYYY-MM-DD>

   **Result:** one line: what exists or works now that did not before.

   **Access / verify:**
   - literal commands, copy-pasteable

   **Decisions:**
   - chose X over Y because Z

   **Gotchas:**
   - the thing that will waste an hour next time, with the error text verbatim in backticks

   **Open:**
   - what is left, with enough detail to pick up cold
   ```

   Omit empty sections. Facts, not narrative: of six attempts, record the one that worked.
4. **Commit** the notes repo: `git -C ~/claude-notes add -A && git -C ~/claude-notes commit -m "wrap: <repo> — <task>"`.
5. **Print the runbook section here** so I can check it, then stop. Tell me the boundary is clean and that I can
   `/clear`. Do not start the next task in this session.

## Rules

- **Never write a secret** (token, password, key, connection string with credentials). Keep the command literal and
  name where the secret lives instead: `--token "$(pass show jira/token)"`.
- **Commands are literal**, with real values: `docker compose -f stack.yml up -d`, not "start the stack".
- **Terse beats complete.** A section over ~30 lines means task detail leaked in. Cut it.
