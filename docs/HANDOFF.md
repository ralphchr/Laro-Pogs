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

**Phase 3 started (2026-11-30).** The owner approved the slice and said "start phase 3 planning", then left the coordinator running on its own ("finish what you can; if usage is almost out, force stop other agents and write a prompt for my other account"). Done on `main`: contracts (`MatchEnums.HouseRule` +3 values, `AreaData`, `AreaEnums`), `docs/PHASE3.md` (waves + content proposal), and the three wave-1 briefs. **Wave 1 done and merged (2026-11-30):** PRs #16 (tournament logic), #17 (house rules) and #18 (areas + basketball court). Tests and CI are green on `main`. The weekly limit was ignored on the owner's order (rule 7).
- **Tournament (`feat/tournament`):** `Bracket`, `Tournament`, GameState hooks and save. Entry fee 20 commons, taken from the bag only, lowest rarity first. Prizes: pog `hari_ng_fiesta` (not in `PogCatalogue`; goes to the album) and slammer `pamato_ng_kampeon`. No UI yet. The match controller must call `GameState.apply_tournament_result(won)` for tournament matches (wave 4).
- **House rules (`feat/house-rules`):** `MISS_HANDS_STACK`, `DOUBLE_STACK`, `CHOOSE_TOP` work, with a new `TopPicker` ordering step. Balance numbers are in PR #17.
- **Areas (`feat/areas`):** `SceneFlow.travel_to`, `AreaExit`, four lighting presets (`AreaLighting`), and the court (morning light, closed until `beat_rival_1`, no residents yet; `NpcSpots` has `rival_2`, `court_kid_1`, `court_kid_2`).
- **Checked on screen by the coordinator:** a real match started from the court, "Back to the street" returned to the court at the same spot, and Continue reloaded into the court. The agents checked each new rule, the court, and all four lighting presets on screen. The coordinator did not re-capture those frames.

**Loose ends from wave 1 (put them in the wave-2 briefs):**
- **Save gap:** the current area is saved as the flag `area_<id>` because `scripts/state/` was not the areas branch's to edit. Give `GameState` a real `current_area` field, and swap `SceneFlow._remember_area` / `_saved_area` over.
- **`MISS_HANDS_STACK` matches are short** (mean 2.8–3.5 slams at stake 3–4; the GDD gate is 4–8). They reach the gate at larger stakes (steady n=5: 4.0; risky n=8: 5.1). A rival with this rule should get a higher `min_stake`, or `MatchTuning` gets a per-rule term.
- **The stack view does not animate the handed-over pogs.** `SlamOutcome` is frozen; adding a field would be a contract change.
- **`hari_ng_fiesta` must be added to the album sets' design list** so the album counts it.

**Owner decisions pending:** (1) the content proposal in `docs/PHASE3.md`; (2) `CHOOSE_TOP` reads literally: the player's ordered pogs sit on top of the opponent's. If you want them interleaved with the opponent's, only `MatchRules.build_stack` changes.

**Content proposal APPROVED as written (2026-11-30).** Wave 2 is current: `feat/pog-catalogue`, `feat/rival-2`, `feat/school-yard` (briefs `docs/tasks/phase3-*.md`, owner table in `CLAUDE.md`). Still open for the owner before wave 3: the house rules of rivals 5 and 6, and the `CHOOSE_TOP` reading (player's pogs on top of the opponent's, or interleaved).

**Known open points:**
- **Balance:** the GDD's ~70% win-rate gate can't be reached by tuning, because ~17% of matches end in ties. Among decided matches a practiced player wins ~68%. The owner kept the current tuning; whether to count decided matches only is their call.
- Pog face art, audio, album sets, other areas, rivals 2–6 and the tournament are later phases.

## Next steps
1. **Collect and review the three wave-2 PRs** (`gh pr list`): files only inside the wave-2 owner table in `CLAUDE.md`, CI green, no AI attribution, "Contract change needed" handled. Merge `gh pr merge <n> --rebase --delete-branch` in this order: `feat/pog-catalogue`, `feat/rival-2`, `feat/school-yard`; they may need a rebase (`game_state.gd`, `street.tscn`). Run the tests on `main` after each. Check on screen: the bag screen with sets, the court with its rival, the school yard.
2. **Wave 3** (briefs first): rivals 4–6 and their areas (alley, creek, barangay hall), the loose ends, story beats. Rivals 5 and 6 need the owner's house rules first.
3. **Wave 4:** the fiesta plaza at night, the tournament screen (wire `GameState.apply_tournament_result`), the ending, the post-game.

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
