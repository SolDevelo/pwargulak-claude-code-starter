# Piotr Wargulak's Claude Code starter: notes the agent reads, and /wrap

A minimal version of my own setup, from the Lunch & Learn talk *Teaching the agent how I work*. It is one
developer's way of working, not a company standard. It does two things:

1. **Every session starts with your notes.** Cross-project notes load in every session. A project's notes load
   when a session starts inside that project's git repo, through a small `SessionStart` hook.
2. **Every task ends with `/wrap`.** It moves durable facts into those notes, appends what was done to the project's
   runbook, then tells you to `/clear`.

Notes nobody loads are dead weight: in my own setup, runbooks were read in 0 of 51 sessions before the hook
pointed at them, and in 166 of 301 after. That is why the hook is here.

## Layout

```
~/claude-notes/                 ← this repo, as your own private copy
├── CLAUDE.md                   ← cross-project notes, loaded in every session
├── projects/<repo-name>.md     ← one project's notes, loaded in sessions inside that repo
├── runbooks/<repo-name>.md     ← what was done, task by task; read on demand
├── hooks/project-notes.sh      ← the SessionStart hook
└── skills/wrap/SKILL.md        ← /wrap
```

`<repo-name>` is the name of the git repo's top-level directory (`fineract`, `openlmis-requisition`, …).

## Install (5 minutes, Linux or macOS)

1. **Make a private copy.** Your notes will hold client and machine details, so they must not live in a public repo.
   Click *Use this template* → private repo in your own account, then clone it to `~/claude-notes`.
   Or just `git clone` this repo there and change its remote.

2. **Load the cross-project notes in every session.** Add one line to `~/.claude/CLAUDE.md` (create it if absent):

   ```
   @~/claude-notes/CLAUDE.md
   ```

3. **Install `/wrap`:**

   ```sh
   mkdir -p ~/.claude/skills && ln -s ~/claude-notes/skills/wrap ~/.claude/skills/wrap
   ```

4. **Add the hook** to `~/.claude/settings.json` (merge it with any `hooks` you already have):

   ```json
   {
     "hooks": {
       "SessionStart": [
         { "hooks": [ { "type": "command", "command": "bash ~/claude-notes/hooks/project-notes.sh" } ] }
       ]
     }
   }
   ```

5. **Check it.** `cp projects/example.md projects/<some-repo>.md`, start `claude` inside that repo and ask
   *"what do my notes say about this project?"*. Then delete the copy.

## Daily use

- Start working. The session already knows your cross-project rules and this project's notes.
- When the agent gets something wrong that it should have known, correct it once, and say *"add that to the notes"*.
- When a task is done: `/wrap`, read the note it prints, then `/clear`.

## What goes where

| File | Holds | Example |
|---|---|---|
| `CLAUDE.md` | rules for every project; keep it short, it is loaded every time | "Never push to main", a tool trap that bites everywhere |
| `projects/<repo>.md` | one project's durable facts | how to start the stack, the client's branch convention, a known flaky test |
| `runbooks/<repo>.md` | what was done, per task | commands, decisions, gotchas, open items |

The bar for a fact: *would the next session act differently for knowing it?* If not, leave it out; every line is
read at the start of every session it serves.

## More

- Fresh context beats a long session: `/wrap` and `/clear` between tasks, not one session for the whole day.
- Ask a fresh session to review the work before you open a PR. The author is its own worst reviewer.
