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

**Now in progress:** an agent builds `feat/match-style` (brief `docs/tasks/int-match-style.md`) to fix the finding below. Collect its PR with `gh pr list`; if none exists and no session is running, restart it from the brief.

**Found (being fixed by `feat/match-style`):**
- **The match screen looks like the phase-1 prototype.** It has a plain grey background, flat grey pogs, and default dark Godot buttons and pickers. The street menus (sari-sari, magbobote, bag) are cream and red. Moving from the street into a match is a sharp style jump. Pog face art is a later phase, but the match menus and background could be styled in phase 2. That needs new briefs for `scripts/ui/` and `scripts/match/` (integration-owned).

**Known open points:**
- **Balance:** the GDD's ~70% win-rate gate can't be reached by tuning, because ~17% of matches end in ties. Among decided matches a practiced player wins ~68%. The owner kept the current tuning; whether to count decided matches only is their call.
- Pog face art, audio, album sets, other areas, rivals 2–6 and the tournament are later phases.

## Next steps
1. **Review and merge the `feat/match-style` PR** (touches only the files its brief owns, CI green, no AI attribution), then run the tests on `main`.
2. **Hand it to the owner** to play (GDD §10 slice goal: is the art pipeline working, does the loop feel good?). Ask them about the match-screen style (see Status).
3. **After the owner approves: phase 3 planning.** Contracts and briefs first, then parallel agents (max ~3–4 at a time on Pro usage).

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
