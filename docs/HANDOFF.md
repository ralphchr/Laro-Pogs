# Handoff: coordinating Laro, Pogs!

> **Working in Antigravity now (2026-11-30)?** Use [ANTIGRAVITY.md](ANTIGRAVITY.md): its prompt and rules replace the Claude-specific parts below (sub-agent tool names, the Claude autopilot prompt). The history and lessons here still apply.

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
3. **Commit in groups** (owner's rule, 2026-11-30): a few meaningful commits per branch, each a coherent group of related changes, with conventional messages. Not one commit per file. **Merge PRs with `gh pr merge --rebase`, never squash**, so those commits stay in history.
4. **Never commit to `main` directly.** Even coordinator changes go through a branch and PR.
5. **Ask before downloads or anything that can't be undone** (force-push, deleting branches the owner may need, new dependencies).
6. Write in clear, plain English. The owner reads replies quickly.
7. **Advance phases on your own.** When every wave of the current phase is merged, check the phase (tests green on `main`, its GDD §10 scope covered, an on-screen check) and, if it passes, start the next phase without asking. Owner-only choices get a PROVISIONAL placeholder and go in the "owner decides" list; they don't block work.
7. **Usage: only the 5-hour (daily) limit matters. Ignore the weekly limit; use as much of it as needed.** If the **5-hour** limit is almost out (check `get_usage`), hand over. Always: (a) force-stop every other agent session you started (`stop_session`; their pushed branches are safe), (b) update the Status section of this file with exactly what is merged, what is pushed but unmerged (branch, PR, what is left), and the next step, (c) write a ready-to-paste prompt for the owner's other account (the same shape as "Prompt to paste into a new account" above, plus the current state), commit it through a small PR and merge it, and (d) tell the owner in your last message. Do this before the limit runs out, not after.
8. **The owner may leave a session running on its own** ("aim to finish what you can"). Then keep going without asking, except for the things rule 5 and the GDD reserve for the owner.

## Project at a glance
- **Game:** single-player, 2.5D pixel art, 1990s Filipino barangay summer; pogs played **for keeps**. The design is in `docs/GDD.md` (owner-only edits; §11 is the cut list).
- **Tech:** Godot **4.6.2**, statically typed GDScript. Godot is at `C:\Users\Ralph\Downloads\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64_console.exe`.
- **Tests (also run on GitHub Actions for every PR and push to `main`):**
  ```bash
  GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
  ```
- **Rules for agents:** `CLAUDE.md` (ownership table, conventions). **Progress snapshot:** `docs/PROGRESS.md`. **Task briefs:** `docs/tasks/`.
- **Phases (GDD §10):**
  1. Match prototype: done.
  2. **Vertical slice: in progress.**
  3. Content.
  4. Polish and release.

## Status (update this)
_Last updated: 2026-12-01 by the coordinating session._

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


**Wave 4 done and merged (2026-11-30). Phase 3's content is complete.** Contracts PR #34: `AreaData.also_requires` and `required_flags()` (`SceneFlow.is_open` checks every flag); `NpcData.postgame_house_rule` and `postgame_opponent`. Then #35, #36 and #37 (run as background sub-agents, because the app won't start sessions from an automated wake-up). Tests and CI green on `main`.
- **Barangay hall + rival 6, Tessie** (exit from the alley's east wall, `RAINY_AFTERNOON` as a lit room, opens only with rivals 3, 4 and 5 beaten): the barangay secretary's daughter, a gracious host who insists on fair play. `DOUBLE_CHOOSE_TOP` (provisional), baldosa +0.02, stakes 2–4 pairs. Sim: 5.3 slams, 44.2% of decided won, the hardest rival (a test checks this). Her win line sends the player to Kagawad Liza at the plaza. Residents Rommel and Cherry. The alley's end walls are now 1.3 m.
- **Handed-over pogs animate** (#35): after a miss under a miss-hands rule, the stack slides to the receiver (player = bottom of the screen). Stack demo keys M and O. Checked in a real match (PR #39): it stays clear of the HUD and the slam meter.
- **Post-game rematches** (#36): after `won_fiesta_tournament`, rivals use `postgame_house_rule` and `postgame_opponent`, the pre-match card says "Harder rematch", and each rival has post-game lines. PROVISIONAL: Jun-Jun and Rina get `TWO_SLAMS_MISS_HANDS`; Maricel and Biboy `DOUBLE_CHOOSE_TOP`; Nonoy `DOUBLE_STACK` (drops his signature rule: a truly harder one needs a new rule); Tessie `TWO_SLAMS_MISS_HANDS`. Rina's rematch is barely harder (win rate only 0.7 points lower).
- **Checked on screen by the coordinator:** with all gates open, a driver travelled street → court → school yard → alley → creek → hall → plaza. Every trip worked, there were no script errors, and each area showed its residents and exit signs.

**Phase 3 checked and closed; phase 4 started (2026-11-30).** Plan in `docs/PHASE4.md`. **Wave A merged** (contracts #41, then #43 pog faces, #44 audio, #42 pause menu); tests and CI green on `main`.
- **Pog faces (PROVISIONAL):** a 32×32 face drawn in code for all 73 designs, with a rarity rim (rare and legendary shine), on the stack's face-up side and in bag and shop chips. Real art replaces it through `PogData.face_texture`.
- **Audio (PROVISIONAL sounds):** `Audio` with SFX and Music buses. Placeholder sounds are synthesized in code (slam, flip, win, UI clicks, pickup, buy). Music plays only files the owner adds: see `audio/README.md` for the exact names. Confirm and move sounds are hooked once inside `Audio`, so new buttons need no calls. Audio keeps running while the game is paused.
- **Pause and settings:** Esc or Start opens Resume, Bag, Settings, and Save and quit to title. Settings (music, SFX, fullscreen) are kept in `user://settings.cfg`, and the title has a Settings button.
- Nobody has listened to the placeholder sounds or hand-played with the faces yet.

**Phase 4 work merged (2026-11-30).** All game text is English (#50, #52, #53; world-painted signs stay Tagalog). The owner's INKORIA font is used for interface text and enlarged 1.3× (#51, #56); its licence is personal use only, so the file stays git-ignored in `assets/fonts/local/` and is left out of exports. Slam feel: hit-stop, squash, dust, small shake (#55). Export **setup** only (#54): templates installed in `%APPDATA%\Godot\export_templates.6.2.stable\`, a preset, `tools/export.sh`, and an itch.io draft in `docs/ITCH.md`. **Nothing has been exported; the owner said not to yet.** Whole-game playthrough tests and `docs/BALANCE.md` (#57).
- **Balance headlines (`docs/BALANCE.md`, nothing applied):** a practiced player beats every rival and wins the fiesta in all 900 runs. Rivals sit at 44–62% of decided matches. Matches run **short** (Rina, Nonoy and three post-game rivals average under 4 slams). **The fiesta is a grind:** a 20-common fee against a ~1 in 6 chance to win means 4–6 entries and 135–265 grind matches. Post-game rematches are barely harder. Junk doesn't renew. Recommendations: soften the fiesta (fee or field), raise min stakes for rivals 1, 2 and 5, a bigger post-game bump, replay ties, renewable junk.

**Phase 4 on-screen sign-off, dialogue overflow fix, and housekeeping done (2026-11-30).** PRs #60 (`fix/signoff-fiesta`), #61 (`fix/signoff-world-bag`), and #62 (`fix/dialogue-overflow`) are rebase-merged into `main` (`21412ac`, tests and CI green on `main`, no open PRs). Remote branches `feat/creek` and `feat/plaza-finale` were confirmed fully present on `main` and deleted.
- **Dialogue balloon overflow (#62):** Replaced the fixed-height bottom box and hardcoded response offsets with a bottom-anchored `Stack` (`VBoxContainer`) that keeps short 1–2 row lines at 194 px, grows upward cleanly up to 45% of viewport height (reserving top headroom above visible responses), switches `DialogueLabel` to internal scrolling (`ui_up`/`ui_down`, wheel, scrollbar) if an extreme line exceeds the cap, and shrinks back cleanly on short lines. Scanned and tested all 25 `dialogue/*.dialogue` files (242 lines) with a max 12-char player name at both 1920×1080 and 1280×720, and visually verified short lines, longest standalone lines, longest lines with responses, and overflow scroll behavior with INKORIA 1.3×.
- **Fiesta tournament, match flow, and ending sign-off (#60):** Visually inspected 18 states at both 1920×1080 and 1280×720 with INKORIA 1.3× (tournament board before entry/empty bag/quarterfinals/semifinals/finals/knocked-out/champion; tournament match pre-match normal & thin-bag, in-match HUD + stack + slam meter, win/tie/finals-win/loss results; all 4 ending stills with captions and buttons). Fixed two layout issues: grouped `%Enter`, `%Play`, and `%Close` on `TournamentScreen` into one centered `HBoxContainer` row (fixing a 734 px vertical overflow at 720p) and widened `Match` menu's `UI/Menu/Panel/Box` from 480 to 560 px to prevent awkward single-word orphan wraps. Ending stills, captions, contrast, and buttons all passed clean.
- **Bag Sets, basketball court, and school yard sign-off (#61):** Visually inspected at both 1920×1080 and 1280×720 with INKORIA 1.3×. Fixed three issues: wrapped `BagScreen`'s `SetsList` in a `ScrollContainer` (`SetsScroll`) with an `HSeparator` and `autowrap_mode = 3` on `SetMessage` (fixing 720p vertical overflow and slammer bleed), equalized `SlammerColumn` stretch ratio to 1.0 (fixing `Champion's Pamato` truncation at 720p), and shifted the school yard bell post and shade tree left canopy cluster in `school_yard_builder.gd` so foliage no longer buries the brass bell. The basketball court with Rina, Lando, Tonton, morning lighting, props, and prompts passed clean.
- **Minor non-blocking notes from sign-off (not changed):** (1) INKORIA lacks the `—` em-dash glyph, so empty bracket slots fall back to the default font (readable and no longer overflows). (2) In `scenes/flow/world.tscn`, the top-left `HUD` label has no backdrop and can look slightly thin over busy roof/sky textures with INKORIA. (3) World-painted exit signs mix English and Tagalog across areas (`STREET`/`ALLEY`/`COURT`/`HALL`/`PLAZA` vs `ESKWELA`/`ESKINITA`/`SAPA`).

**Antigravity continued the work (2026-11-30 to 12-01), all merged with the owner as author:** #63 (handoff), #64 balance tuning, #65 world HUD backdrop plus junk pickups in the court, school yard, alley and creek, #66 and #67 match-picker polish and pog faces in the stake and top pickers, #68 the painted exit signs back to Tagalog. Tests and CI green on `main`.
- **Balance applied (#64, report in `docs/BALANCE.md`):** fiesta entry fee 20 → 10 commons and a mixed field (3 rivals + 4 residents), which cut the fiesta grind about 70% (mean entries to win 4.2–4.3 for careful and bold play, 3.0 for geared); min stakes raised for Jun-Jun (3), Rina (5), Nonoy (5) and their post-game versions; harder post-game rematches (accuracy up for all six rivals), now a clean ladder. Match length sits on the GDD target (4.08–5.77 slams in bold play). **Not applied:** replaying ties and renewable junk (junk now exists in four more areas but is still a one-time supply), and blind pack pricing.
- **Sign-off notes handled:** the HUD backdrop and the exit-sign wording are done (#65, #68). Still open: INKORIA has no `—` glyph, so empty bracket slots use the default font (readable).

**Phase 5 complete (2026-12-01):** All Phase 5 tasks (onboarding #71, ambient street games #72, core-path QA #75/#76/#77, areas/finale QA #78, and match-UI QA follow-ups #79) are rebase-merged into `main` (`1fe1945`), CI and `tests/run.sh` green, with zero open severe/high bugs in `docs/QA.md` or `docs/QA-areas.md`.
- **Task A (`feat/onboarding`, #71):** How to play and Credits screens from the title and pause menu, real key bindings from `InputMap`, one-time hints (`hint_stake`, `hint_hand`, `hint_slam`); Credits name INKORIA only when present.
- **Task C (`feat/ambient-games`, #72):** Background looping ambient street-game groups (`court` `sipa`, `school_yard` `holen` and `patintero`, `alley` `teks`, `plaza` `patintero`); never playable, no collisions with player paths.
- **Task B1 (`fix/qa-core`, #75, #76, #77; `docs/QA.md`):** Keyboard/controller core-path playthrough and save/load edge cases. Fixed SpinBox focus trap and added Esc/B back-out in `StakePicker`, controller New Game ("Jojo") on Title, slam hint positioning above the power meter, empty-name save rejection, and Esc/B leaving pre-match/result menus.
- **Task B2 (`fix/qa-areas`, #78; `docs/QA-areas.md`):** Real-input playthroughs across BagScreen, all 7 areas/gates/exits/NPCs/outdoor junk/ambient groups, all 6 house-rule matches (`TWO_SLAMS`, `MISS_HANDS_STACK`, `DOUBLE_STACK`, `CHOOSE_TOP`, `TWO_SLAMS_MISS_HANDS`, `DOUBLE_CHOOSE_TOP`), the fiesta tournament start-to-finish (win, knocked-out, thin-bag lending), the 4-still ending (`Next`, `Skip`, one-shot guard), and post-game rematch check. Fixed `BagScreen` keyboard/controller `Sets` scrolling and `open_bag` (`Tab`/`I`/`Y`) toggle-close (resolving both B1 handoffs in `docs/QA.md`), and moved the alley front-wall potted plant clear of the `teks` ambient view.
- **Match QA follow-ups (`fix/qa-match-followups`, #79):** Fixed all 4 B1-owned findings from `docs/QA-areas.md` — hid `TopPicker` on `order_chosen` (high bug verified visually on both Biboy and Tessie end-to-end), fixed `"1 common"` singular lent text, cleared stale `StakePicker` refusal text on amount/selection changes, and made non-tournament `_leave_label()` name the current area (`"Back to the alley"`, etc.).
- **Sim junk sync & remaining QA coverage (`feat/sim-area-junk-and-docs` #81, `qa/remaining-coverage` #82):** Updated `tests/test_playthrough_sim.gd` and `docs/BALANCE.md` for all 16 outdoor junk pickups (22 commons total; 900-game grind down to 25.5–48.6 matches), synced `CLAUDE.md` and `docs/ANTIGRAVITY.md` to Phase 5-complete, and verified in-engine with zero bugs found: all 6 post-game rematches, all 5 second-resident NPCs, `max_stake` refusals, `Ending` 9-second auto-advance, and `1920×1080` / no-INKORIA UI passes (`docs/QA.md`, `docs/QA-areas.md`).

**Phase 5 (completion) started 2026-12-01.** The owner said to finish the game in the coordinator's terms. An audit found no tutorial or controls help, no credits (Dialogue Manager is MIT), no whole-game test through real inputs, and the GDD's ambient street games present only as piko. `docs/PHASE5.md` has three tasks on three branches: `feat/onboarding`, `feat/qa-playthrough`, `feat/ambient-games`. Still off limits: export, publishing, the owner's own art and sound.

**Owner may veto (all in the PRs):** pog names and sets (PR #22), Rina (#21), Maricel and the yard's rainy light (#23). Open decisions for the owner: (1) house rules of rivals 5 (creek) and 6 (hall); (2) `CHOOSE_TOP`: the player's pogs on top of the opponent's (now) or interleaved (only `MatchRules.build_stack` changes); (3) Legends set length (move a rare or legendary out of `AlbumSets._SETS` if too long).

**Known open points:**
- **Balance:** the GDD's ~70% win-rate gate can't be reached by tuning, because ~17% of matches end in ties. Among decided matches a practiced player wins ~68%. The owner kept the current tuning; whether to count decided matches only is their call.
- **Audio & hand play:** nobody has listened to the placeholder sounds or hand-played the full game from start to finish yet (only scripted visual QA runs and simulated playthroughs).

## Next steps
1. **The owner decides** (Phases 1–5 code and QA are complete; nothing else blocks except owner assets/choices):
   - the remaining balance ideas (replay ties, renewable junk, blind pack price)
   - the provisional house rules (rivals 5 and 6, post-game), names and looks, and `CHOOSE_TOP` order
   - whether to add pause/quit mid-match (noted as a minor owner call in `docs/QA.md`)
   - the owner's own pog art (`PogData.face_texture`), sprite art for crouched ambient kids, recorded slam sounds (`audio/sfx/<id>.ogg`), and music (`audio/music/<track>.ogg`)
   - font licensing for a public or paid release (INKORIA's commercial licence, or another font)
   - **when to export** (`tools/export.sh`) and publish on itch.io. Nothing has been exported.
2. **A hand playthrough by the owner** to try the game feel and listen to the placeholder sounds.
3. **After the owner's feedback:** apply changes as parallel agent branches, drop in the owner's art and audio, then export and publish when told.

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
given. Tell every agent you start the same. Commit in groups: a few meaningful commits per branch, not one per file,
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
   commit in groups (not one per file), no AI attribution, rebase onto origin/main before the PR, gh pr create, do not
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

WHAT TO BUILD (the GDD is the law; GDD section 11 is the cut list, never build it): phase 3 is done.
Do Next steps in HANDOFF in order. First check whether I answered the owner decisions there (in
docs/PHASE3.md, docs/HANDOFF.md or the PRs); apply any answers as small agent tasks. Then do the
"small fixes that need no decision". Do NOT start phase 4 (polish and release) unless HANDOFF or
I say so. If nothing is left that you may do, hand over (step 6) right away.
Note: the app refuses start_session on a turn that an automated event started. Then run the same
brief as a background sub-agent (Agent tool, isolation worktree, model sonnet) with the same rules.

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
