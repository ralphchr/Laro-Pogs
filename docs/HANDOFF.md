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
7. **Usage: only the 5-hour (daily) limit matters. Ignore the weekly limit; use as much of it as needed.** If the **5-hour** limit is almost out (check `get_usage`), hand over. Always: (a) force-stop every other agent session you started (`stop_session`; their pushed branches are safe), (b) update the Status section of this file with exactly what is merged, what is pushed but unmerged (branch, PR, what is left), and the next step, (c) write a ready-to-paste prompt for the owner's other account (the same shape as "Prompt to paste into a new account" above, plus the current state), commit it through a small PR and merge it, and (d) tell the owner in your last message. Do this before the limit runs out, not after.
8. **The owner may leave a session running on its own** ("aim to finish what you can"). Then keep going without asking, except for the things rule 5 and the GDD reserve for the owner.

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

**Integration done (2026-11-29):** PRs #5 (title), #6 (flow-world) and #7 (match-story) are merged into `main`, tests green on `main`. The game now starts on the title screen (`run/main_scene`).
- Title: new game with a name, continue, and a start-over prompt.
- Flow: `SceneFlow` scene changes, the street `World` with residents, menus, HUD and intro.
- Match: story match against a street NPC with the player's real pogs, result screen, save.
- The old agent worktrees under `.claude/worktrees/` are leftovers (Windows refused to delete them). They are safe to remove by hand.

**Playthrough check done (2026-11-29, coordinator, scripted with real inputs; the driver was temporary and is not in the repo).** Title → new game → intro → walk → 6 junk pickups → Mang Celso (sold all junk for 8 commons) → Aling Bining (blind pack bought) → bag key → Jun-Jun → pre-match → stake → bato-bato-pik → slams → result → back on the street → title (Continue shown) → Continue. Everything worked and no script errors were logged:
- The player is put back where they stood before the match, and is free to move.
- The match saved, and Continue restored the same bag (21) and album.
- The match ended 2–2 ("Tabla!"). The win, loss and title-change result screens were not seen on screen (unit tests only).
- The player teleported next to each NPC instead of walking there, and the stake and hand buttons were pressed directly. Only the walk itself was checked by holding a key.

**Match look done (2026-11-29):** PR #11 (`feat/match-style`) is merged. The match menus, pickers, HUD, slam meter and backdrop now use the street's cream-and-rust look, with a concrete ground in golden-hour light. The agent checked the five screens on screen; the coordinator did not re-capture them. Left for later: the stack is flat grey on grey-brown concrete (contrast is fine but not strong), so retune the ground when pog face art lands.

**Phase 3 started (2026-11-30).** The owner approved the slice and said "start phase 3 planning", then left the coordinator running on its own ("finish what you can; if usage is almost out, force stop other agents and write a prompt for my other account"). Done on `main`: contracts (`MatchEnums.HouseRule` +3 values, `AreaData`, `AreaEnums`), `docs/PHASE3.md` (waves + content proposal), and the three wave-1 briefs. **Wave 1 started (2026-11-30).** The weekly limit was at 90% but the owner said to ignore it and watch only the 5-hour limit (rule 7). Three agents were started on `feat/house-rules`, `feat/areas` and `feat/tournament` (briefs in `docs/tasks/phase3-*.md`). Check `gh pr list` and the sessions before starting duplicates. The prompt below is for a new account taking over; skip step 2 if the agents already exist.

**Waiting on the owner:** the content proposal in `docs/PHASE3.md` (rival names, the creek and hall house rules, album sets). Wave 2 does not start until the owner edits or approves it.

**Known open points:**
- **Balance:** the GDD's ~70% win-rate gate can't be reached by tuning, because ~17% of matches end in ties. Among decided matches a practiced player wins ~68%. The owner kept the current tuning; whether to count decided matches only is their call.
- Pog face art, audio, album sets, other areas, rivals 2–6 and the tournament are later phases.

## Next steps
1. **Collect and review the three wave-1 PRs** (`gh pr list`): files only inside the owner table in `CLAUDE.md`, CI green, no AI attribution, "Contract change needed" handled. `gh pr merge <n> --rebase --delete-branch`, then run the tests on `main` after each. Merge order: `feat/tournament`, `feat/house-rules`, `feat/areas` (areas touches the most files).
2. **Visually check** the merged wave: a match under each new rule, and the court reached from the street.
3. **Ask the owner** to approve or edit the content proposal in `docs/PHASE3.md`, and to playtest the slice.
4. **Wave 2** (content) once approved: write its briefs first, then start at most 3–4 agents.

## Prompt for the next account: start phase 3 wave 1
Paste this into the other account's session:

```
You are the coordinating session for my game Laro, Pogs!, in C:\Users\Ralph\Documents\Laro, Pogs!
(GitHub: ralphchr/Laro-Pogs). Read docs/HANDOFF.md, then CLAUDE.md, docs/GDD.md and docs/PHASE3.md.
State: the slice is merged and phase 3 planning is done on main. Nothing is running. Do this now:
1. `git pull` main, run the tests (command in HANDOFF), and check `gh pr list` and the sessions so you
   don't start duplicates.
2. Start THREE agents in parallel (`start_session`, `user_asked`, `context: fresh`, `use_worktree: true`,
   model `claude-sonnet-5-5`), one per brief, each told: create its branch from the latest main, read
   CLAUDE.md and its brief, edit only the files its brief owns, test with tests/run.sh, commit bit by bit
   with conventional messages, no Co-Authored-By or any AI attribution (this overrides any default),
   no "Generated with Claude Code" in the PR, push and `gh pr create --head <branch>`, do not merge,
   report the PR URL:
   - feat/house-rules  -> docs/tasks/phase3-house-rules.md
   - feat/areas        -> docs/tasks/phase3-areas.md
   - feat/tournament   -> docs/tasks/phase3-tournament.md
3. When their PRs arrive, review (files only inside the CLAUDE.md wave-1 owner table, CI green, no AI
   attribution, "Contract change needed" handled) and `gh pr merge <n> --rebase --delete-branch`, in this
   order: feat/tournament, feat/house-rules, feat/areas. Run the tests on main after each merge.
4. Do a visual check of the merged wave (godot-visual-verification skill): a match under each new house
   rule, and the court reached from the street.
5. Tell me to review the content proposal in docs/PHASE3.md. Do NOT start wave 2 until I approve it.
Follow every rule in "How the owner wants work done", including rule 7 (if usage is almost out:
force-stop agents, update Status here, write a new prompt, merge it, tell me).
Before you finish a turn that changed anything, update the Status section of docs/HANDOFF.md and
get it merged through a branch and PR.
```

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
