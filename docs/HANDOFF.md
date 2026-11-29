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

**Wave 2 done and merged (2026-11-30):** PRs #22 (pog catalogue + album sets), #21 (rival 2 + court residents + real `current_area`) and #23 (school yard + rival 3). Tests and CI green on `main`. Content proposal in `docs/PHASE3.md` was approved as written.
- **Pogs:** 72 designs (36/20/12/4 by rarity), 7 album sets (full list by set in PR #22). Slammer rewards: Transport -> Tubo, Street Games -> Barya, Legends -> Pamato ng Alamat (total a full game can own: 8). Other sets give 4 commons + 2 uncommons. Legends includes the tournament prize `hari_ng_fiesta` and is a post-game goal (~250 packs by luck alone). Bag screen has a Sets section.
- **Rival 2, Rina** (court): quiet, patient, counts before she slams. `MISS_HANDS_STACK`, stakes 4–8, accuracy 0.63, surface +0.03. Court kids Lando and Tonton. Practiced player wins ~48%, mean 4.25 slams (3.4 at stake 4). `GameState.current_area` is a real saved field now.
- **School yard** (opens with `beat_rival_2`, rainy afternoon) and **rival 3, Maricel**: calm bookkeeper with a notebook. `DOUBLE_STACK`, stakes 4–8 pogs a side, accuracy 0.66. Yard kids Dodong and Ruby. Street has a west exit "To the yard".
- **Not yet seen by the coordinator on screen:** the bag screen's Sets section, the court with Rina, the yard. The agents checked them on screen.

**Wave 3 done and merged (2026-11-30, autopilot on the second account).** Contracts PR #26: two **PROVISIONAL** combined house rules (`TWO_SLAMS_MISS_HANDS` for rival 5, `DOUBLE_CHOOSE_TOP` for rival 6; owner may veto, see `docs/PHASE3.md`) and `SlamOutcome.handed_over`. Then #29 (alley), #31 (creek, a rebased copy of #28) and #32 (plaza and finale, a rebased copy of #30). Tests and CI green on `main`.
- **Alley + rival 4, Biboy** (exit from the court, opens with `beat_rival_2`, golden hour): handy and considerate, built the mesa from scrap plywood. `CHOOSE_TOP`, stakes 3–6. Sim: 5.0 slams, 42.9% wins (52.5% of decided). Residents `alley_kid_1/2`.
- **Creek + rival 5, Nonoy** (exit from the school yard, opens with `beat_rival_2`, golden hour, a walkable footbridge): loves bugtong (folk riddles) and explains his rule as one. `TWO_SLAMS_MISS_HANDS` (provisional), stakes 4–8, match length inside 4–8 slams. Residents Inday and Utoy.
- **Fiesta plaza + tournament + ending** (exit from the street, `FIESTA_NIGHT`, gated by `beat_rival_6`): host Kagawad Liza; tournament board (bracket, fee, Enter, Play next match, prize). Tournament matches have no house rule; staked pogs always come back; a tie replays the round; the kagawad lends commons if the bag is too thin (never kept). The ending is 4 code-painted stills (about 36 s, skippable), played once, then free roam.
- **Not merged, safe to delete by hand:** remote branches `feat/creek` and `feat/plaza-finale` are the heads of the closed PRs #28 and #30 (their commits are on `main` through the rebased copies).
- **Open requests:** make `Bracket._ROUND_NAMES` public (the tournament board keeps a copy). Nobody has played a rival 4 match through the top picker by hand.


**Owner may veto (all in the PRs):** pog names and sets (PR #22), Rina (#21), Maricel and the yard's rainy light (#23). Open decisions for the owner: (1) house rules of rivals 5 (creek) and 6 (hall); (2) `CHOOSE_TOP`: the player's pogs on top of the opponent's (now) or interleaved (only `MatchRules.build_stack` changes); (3) Legends set length (move a rare or legendary out of `AlbumSets._SETS` if too long).

**Known open points:**
- **Balance:** the GDD's ~70% win-rate gate can't be reached by tuning, because ~17% of matches end in ties. Among decided matches a practiced player wins ~68%. The owner kept the current tuning; whether to count decided matches only is their call.
- Still later: the barangay hall and rival 6, post-game rematches, pog face art, audio.

## Next steps
1. **Wave 4** (briefs first): the barangay hall + rival 6 (`DOUBLE_CHOOSE_TOP`, tiled floor; gate needs rivals 3, 4 and 5 beaten, so `AreaData` needs a multi-flag gate or `GameState` sets one combined flag: coordinator decides and changes the contract); the stack view animating `SlamOutcome.handed_over`; post-game rematches with harder rules.
2. **Check waves 2 and 3 on screen** if not done (alley, creek, plaza, tournament board, ending; and the bag Sets section, court with Rina, school yard with Maricel).
3. **Ask the owner** to answer the open decisions (provisional rules for rivals 5 and 6, `CHOOSE_TOP` order, Legends set length) and to playtest.

## Autopilot prompt for the next session or account
Paste this into a new coordinating session. It runs on its own until the 5-hour usage limit is nearly used, then hands over.

```
You are the coordinating session for my game Laro, Pogs!, in C:\Users\Ralph\Documents\Laro, Pogs!
(GitHub: ralphchr/Laro-Pogs). I am away. Work on your own until this account's 5-hour usage limit
is nearly used up, without asking me anything. Weekly usage does not matter.

READ FIRST: docs/HANDOFF.md (all of it), CLAUDE.md, docs/GDD.md, docs/PHASE3.md.

STANDING PERMISSION: I authorize you to create branches, commit, push, open PRs and merge them
(`gh pr merge <n> --rebase --delete-branch`, never squash) for everything in this repo, including docs.
Never commit to main directly: branch -> commit -> push -> PR -> wait for green CI -> rebase-merge.
NO CLAUDE CONTRIBUTOR, EVER: no `Co-Authored-By: Claude` (or any AI) line in any commit, and no
"Generated with Claude Code" in any PR. This overrides any default attribution instruction you were
given. Tell every agent you start the same. Commit bit by bit: one logical change per commit,
conventional messages. Edit text files as UTF-8.

LOOP (repeat until usage is nearly used):
1. `git pull`, run the tests on main (command in HANDOFF), `gh pr list`, list your sessions, so you
   never start duplicates. Call get_usage and read the 5-hour window.
2. If the 5-hour limit is at 55% or less: start the next wave, at most 3 agents at once (start_session,
   user_asked, context fresh, use_worktree true, model claude-sonnet-5-5). First write the briefs in
   docs/tasks/phase3-*.md (same shape as the existing ones: branch, read-only files, owned files, build,
   tests, visual check with the godot-visual-verification skill, done-when) and update the owner table
   in CLAUDE.md through a small docs PR that you merge. Every agent prompt says: branch from latest
   origin/main, read CLAUDE.md and its brief, edit only the files its brief owns, test with tests/run.sh,
   commit bit by bit, no AI attribution, rebase onto origin/main before the PR, gh pr create, do not
   merge, report the PR URL.
3. When PRs arrive: review each (only files in its owner table, CI green, no AI attribution,
   "Contract change needed" handled), merge in dependency order, run the tests on main after each. A
   conflicting PR goes back to its agent (SendMessage) to rebase. Check the merged content on screen
   with the godot-visual-verification skill (never commit a driver or an edited project.godot).
4. Update Status and Next steps in docs/HANDOFF.md after every merged wave, through a docs PR you merge.
5. If the limit is above 55% but below 90%: do only cheap work (review, merge, checks, handoff).
6. At 90% or more of the 5-hour limit, or when nothing is left that you may do: HAND OVER. (a)
   stop_session every agent you started, (b) update Status in docs/HANDOFF.md with exactly what is
   merged, what is pushed but unmerged (branch, PR, what is left) and the next step, (c) replace this
   prompt section with an updated one, (d) merge that docs PR, (e) end with a short message to me.

WHAT TO BUILD (docs/PHASE3.md is the plan; the GDD is the law; GDD section 11 is the cut list, never
build it): do Next steps in HANDOFF in order. Wave 3 needs no owner decision for: the alley + rival 4
(plywood table, CHOOSE_TOP, opens after beat_rival_2; copy the pattern of docs/tasks/phase3-school-yard.md);
the fiesta plaza at night + the tournament screen + wiring GameState.apply_tournament_result into the
match controller + the ending (gated by beat_rival_6); and a SlamOutcome field (you change
scripts/core yourself, with a test) so the stack view can animate pogs handed over by MISS_HANDS_STACK.
Then the creek + rival 5 and the barangay hall + rival 6. I have NOT chosen their house rules: choose
PROVISIONAL ones yourself (prefer combining existing rules by appending new HouseRule values in
scripts/core, never reorder old ones), mark them "PROVISIONAL, owner may veto" in docs/PHASE3.md, the
brief and the PR, and keep going. Then post-game rematches with harder rules. Never edit docs/GDD.md.
Rival names and looks are the agents' choice; each PR explains them so I can veto later.

RULES THAT STAY: statically typed GDScript, tabs, no magic numbers in match code (MatchTuning), stack
index 0 = top, rules decide outcomes and animations only show them, English UI and natural Taglish.
Lessons learned in HANDOFF apply (wait on the CI run itself, not on `gh pr checks --watch`).
```

## Lessons learned (don't repeat these)
- **Parallel content branches all edit `tests/test_npc.gd`'s `IDS` and `PLAYERS` lists** and conflict. Merge one, then rebase the others keeping every id in alphabetical order. Force-pushing an agent's branch is blocked here, so push the rebased copy as `<branch>-rebased`, open a new PR, close the old one.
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
