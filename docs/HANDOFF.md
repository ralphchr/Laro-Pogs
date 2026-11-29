# Handoff: coordinating Laro, Pogs!

The owner (Ralph) moves between Claude accounts often. This file is how a fresh session picks up the work. **The coordinating session keeps it current:** update the Status section before ending any turn that changed the state.

## Prompt to paste into a new account

```
You are the coordinating session for my game Laro, Pogs!, in C:\Users\Ralph\Documents\Laro, Pogs!
(GitHub: ralphchr/Laro-Pogs). Read docs/HANDOFF.md, then CLAUDE.md and docs/GDD.md, and continue
from "Next steps". Follow every rule in "How the owner wants work done". Before you finish a turn
that changed anything, update the Status section of docs/HANDOFF.md and get it merged.
```

---

## How the owner wants work done
1. **Always use multiple agents.** All building work goes to parallel agent sessions (`start_session`, `user_asked`, `context: fresh`, `use_worktree: true`, model `claude-sonnet-5-5`), one `feat/<system>` branch and PR each. The coordinating session doesn't write feature code. It writes contracts and stubs on `main`, task briefs in `docs/tasks/`, ownership in CLAUDE.md, then reviews, merges, checks and makes small fixes.
2. **No AI attribution, ever.** No `Co-Authored-By: Claude` (or any AI) line in commits, and no "Generated with Claude Code" footer in PRs. The repo was recreated on 2026-11-29 to remove Claude from the contributors list; it must stay that way. Every agent prompt must say this.
3. **Commit bit by bit.** One logical change per commit, with conventional messages. **Merge PRs with `gh pr merge --rebase`, never squash**, so the small commits stay in history.
4. **Never commit to `main` directly.** Even coordinator changes go through a branch and PR.
5. **Ask before downloads or anything that can't be undone** (force-push, deleting branches the owner may need, new dependencies).
6. Write in clear, plain English. The owner reads replies quickly.

## Project at a glance
- **Game:** single-player, 2.5D pixel art, 1990s Filipino barangay summer; pogs played **for keeps**. The design is in `docs/GDD.md` (owner-only edits; §11 is the cut list).
- **Tech:** Godot **4.6.2**, statically typed GDScript. Godot is at `C:\Users\Ralph\Downloads\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64_console.exe`.
- **Tests (also run on GitHub Actions for every PR and push to `main`):**
  ```bash
  GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
  ```
- **Rules for agents:** `CLAUDE.md` (ownership table, conventions). **Task briefs:** `docs/tasks/`.
- **Phases (GDD §10):**
  1. Match prototype: done.
  2. **Vertical slice: in progress.**
  3. Content.
  4. Polish and release.

## Status (update this)
_Last updated: 2026-11-29 by the coordinating session._

**Merged on `main`:**
- **Phase 1:** a playable match (rules, AI, slam input, 3D stack, tuning panel).
- **Phase 2 systems:**
  - `GameState`: economy, bag and album, save file, NPC-held pogs, safety net
  - the golden-hour street with code-generated art, the player and the camera
  - NPCs with Dialogue Manager v3.10.4 and Taglish dialogue
  - the sari-sari, magbobote and bag screens
- **Integration contracts:** the full `SceneFlow` API as a stub, and the three briefs `docs/tasks/int-*.md`.

**Resumed 2026-11-29:** three new agents were started on the branches below (sessions `flow-world`, `title-screen`, `match-story`). Next: collect their PRs with `gh pr list` (Next steps 2). If this session is new and no PRs exist yet, check the sessions before starting duplicates.

**Paused mid-work.** On 2026-11-29 the owner stopped the three integration agents before they finished. Their work is pushed to GitHub on these branches (no PRs yet). Resume each one with a new agent (see Next steps 1).

| Branch | Brief | Done (committed) | Left to do |
|---|---|---|---|
| `feat/flow-world` | `docs/tasks/int-flow-world.md` | SceneFlow scene changes and `npc_data`; the `World` scene with the street; NPCs placed at their spots; player frozen while talking. **Two `wip(flow)` commits are unfinished and untested:** the pending-call queue in `SceneFlow`, and menus plus the bag key in `World`. | Finish and test the two WIP pieces (the WIP commits stay; fix forward in new commits). Then the intro on a new game, the autosave in `_ready`, the HUD, `tests/test_flow.gd`, the visual check, and the PR. |
| `feat/title` | `docs/tasks/int-title.md` | Title art, new game and continue, start-over confirmation, `tests/test_title.gd`. | Run the tests, do the visual check (with and without a save), fix anything found, open the PR. |
| `feat/match-story` | `docs/tasks/int-match-story.md` | Story mode against an `NpcData` with a stand-in for test mode; staking from `GameState` with the equipped slammer; the surface, house rule and stake range before staking; the result screen with save and Back to the street. | `tests/test_match.gd` (see the brief), the visual check, and the PR. |

**Known open points:**
- **Balance:** the GDD's ~70% win-rate gate can't be reached by tuning, because ~17% of matches end in ties. Among decided matches a practiced player wins ~68%. The owner kept the current tuning; whether to count decided matches only is their call.
- Pog face art, audio, album sets, other areas, rivals 2–6 and the tournament are later phases.

## Next steps
1. **Resume the three paused branches in parallel.** Start one agent per branch (`start_session`, `user_asked`, `context: fresh`, `use_worktree: true`, model `claude-sonnet-5-5`) with this prompt, filling in `<branch>`, `<brief>` and the "Left to do" text from the Status table:

   ```
   Continue the paused task on branch <branch>. First run `git fetch origin` and
   `git checkout -B <branch> origin/<branch>`, so you build on the commits already there; never start over
   and never rewrite those commits. Read CLAUDE.md, then <brief>, then only the files it lists.
   Already done: see the commits on the branch (`git log origin/main..HEAD`). Left to do: <left to do>.
   Edit only the files the brief says you own. Test with:
   GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
   Owner's git rules (strict): commit bit by bit, one logical change per commit, conventional messages;
   never add a Co-Authored-By line or any Claude/AI attribution to commits, and no "Generated with
   Claude Code" footer in the PR. When green and visually checked: `git push origin HEAD:<branch>`,
   then `gh pr create --head <branch>` into main. Do not merge. Report the PR URL.
   ```

   Old local worktrees from the paused agents still exist under `.claude/worktrees/` (`feat-flow-world-8343a5`, `feat-title-eaddc3`, `feat-match-story-3a49d2`). Everything in them is pushed, so don't work in them.

   Then collect the PRs with `gh pr list`.
2. **Review each PR:**
   - It touches only the files its branch owns.
   - Its CI passed.
   - No commit message contains "Co-authored-by" or "Claude".
   - Its "Contract change needed" notes are handled.

   Then `gh pr merge <n> --rebase --delete-branch`. Run the tests on `main` after each merge.
3. **Finish the slice (coordinator, through a small PR):**
   - Set `run/main_scene` in `project.godot` to `res://scenes/title/title.tscn`.
   - Play through with the **godot-visual-verification** skill: title → new game → intro → walk → junk → sari-sari → talk to Jun-Jun → match (two-slams rule) → result → back on the street → save and continue.
   - Fix small issues, or hand bigger ones to an agent.
4. **Hand it to the owner** to play (GDD §10 slice goal: is the art pipeline working, does the loop feel good?).
5. **After the owner approves: phase 3 planning.** Contracts and briefs first, then parallel agents (max ~3–4 at a time on Pro usage).

## Lessons learned (don't repeat these)
- **`gh pr checks --watch` can return before the checks register.** Wait on the run itself:
  ```bash
  gh run list --branch <b> --limit 1 --json databaseId
  gh run watch <id> --exit-status
  ```
- **Edit text files as UTF-8.** A Python edit using the Windows default encoding silently failed on "§" once.
- **Godot 4.6 mis-types an enum used inside its own class**, so all match enums live in `MatchEnums`.
- **Agent worktrees live in `.claude/worktrees/`.** That folder is ignored by git, and a local `.claude/.gdignore` hides it from Godot. If Godot ever lists duplicate classes, recreate `.claude/.gdignore`.
- **Tests run synchronously** in `--script` mode, before the scene tree starts. Autoloads exist, but there's no `await`.
- **The Dialogue Manager plugin rewrote `project.godot` on every import** until `dialogue_manager/editor/translations/update_pot_files_automatically=false` was set. Don't remove that setting.
- **Run windowed Godot captures with `*_console.exe`**, logging to a file, and never commit the temporary driver or a modified `project.godot`.
