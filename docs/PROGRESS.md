# Laro, Pogs! — Progress Tracker

Snapshot of implemented systems, completed phases, verified QA passes, and open owner items so any session or tool can resume cleanly.

- **Current `main` state:** Phases 1–5 complete; CI and `tests/run.sh` passing; zero open severe or high QA bugs; nothing exported yet.
- **Detailed coordination log & history:** [docs/HANDOFF.md](HANDOFF.md)
- **Antigravity entry point & rules:** [docs/ANTIGRAVITY.md](ANTIGRAVITY.md)
- **Code rules & ownership:** [../CLAUDE.md](../CLAUDE.md)
- **Design spec (owner-only edits):** [docs/GDD.md](GDD.md)

---

## Phase summary

| Phase | Scope | Status | Key docs & PRs |
|---|---|---|---|
| **1. Match prototype** | Two-press slam (`SlamInput`), outcome rule (`MatchRules`), 3D stack (`StackView`), tuning panel, 4 opponent templates | Done | [GDD.md](GDD.md) |
| **2. Vertical slice** | `GameState` save/economy, `SceneFlow`, golden-hour street, `World`, NPCs + Dialogue Manager, Sari-sari, Magbobote, Bag, Title, Match story flow & cream/rust style | Done | PRs #5–#7, #11 |
| **3. Content** | Fiesta tournament (`Bracket`, `Tournament`), 6 house rules (`TWO_SLAMS`, `MISS_HANDS_STACK`, `DOUBLE_STACK`, `CHOOSE_TOP`, `TWO_SLAMS_MISS_HANDS`, `DOUBLE_CHOOSE_TOP`), 7 areas & 4 lighting presets, 6 rivals + residents, 73 pog designs + 7 album sets, handover anim, 4-still ending, post-game rematches | Done | [PHASE3.md](PHASE3.md), PRs #16–#18, #21–#23, #26, #29, #31–#32, #34–#37 |
| **4. Polish & release prep** | Code-drawn pog faces (`PogFaces`), `Audio` buses + placeholder SFX + music player, Pause & Settings menus, English text (world signs stay Tagalog), INKORIA 1.3× font support, slam hit-stop/squash/dust/shake, export setup (`tools/export.sh`, `docs/ITCH.md`, no build exported), balance report & fiesta/rival/post-game/outdoor-junk tuning, dialogue balloon overflow fix, full visual sign-off, HUD backdrop & outdoor junk, picker pog faces, Tagalog exit signs | Done | [PHASE4.md](PHASE4.md), [BALANCE.md](BALANCE.md), [ITCH.md](ITCH.md), PRs #41–#44, #50–#57, #60–#68, #81 |
| **5. Completion & QA** | How to play, Credits & first-time hints (`feat/onboarding`), background ambient street games (`sipa`, `holen`, `patintero`, `teks`), real-input core-path QA, real-input areas/house-rules/tournament/ending QA, match-UI QA follow-ups, and remaining in-engine/1080p/no-font QA coverage | Done | [PHASE5.md](PHASE5.md), [QA.md](QA.md), [QA-areas.md](QA-areas.md), PRs #71–#82 |

---

## Recent milestones (2026-11-30 to 2026-12-01)

1. **Dialogue balloon overflow & Phase 4 sign-off (PRs #60–#63):**
   - `scenes/npc/balloon.tscn` and `scripts/npc/dialogue_balloon.gd` grow upward cleanly up to 45% viewport height and scroll internally on extreme lines while keeping `ResponsesMenu` above the panel (`tests/test_dialogue_balloon.gd` scans all 25 `.dialogue` files).
   - Visually verified at 1920×1080 and 1280×720 with INKORIA 1.3×: tournament board, tournament match flow, all 4 ending stills, bag Sets, court (Rina), school yard (Maricel); fixed 720p layout/clipping issues and school yard bell occlusion.
   - Deleted stale remote branches `feat/creek` and `feat/plaza-finale`.
2. **Balance tuning & overworld polish (PRs #64–#69):**
   - Applied `docs/BALANCE.md` Recommendations 1–3: tournament entry fee `20 → 10`, mixed bracket field (`3` rivals + `4` residents), higher `min_stake` for `rival_1`/`2`/`5`, harder post-game rematches keeping Tessie's `DOUBLE_CHOOSE_TOP` rule.
   - Added readable backdrop to `$UI/HUD`, wrapped closed-gate hints, added 10 reachable outdoor junk pickups (`court` 3, `school_yard` 3, `alley` 2, `creek` 2), added pog face art to `StakePicker`/`TopPicker`, and standardized painted world exit signs to Tagalog (`KALYE`, `ESKINITA`).
3. **Phase 5 features (PRs #71–#72):**
   - Added How to play (`InputMap`-backed), Credits, and one-time hints (`hint_stake`, `hint_hand`, `hint_slam`).
   - Added looping background ambient groups (`court` `sipa`, `school_yard` `holen` & `patintero`, `alley` `teks`, `plaza` `patintero`).
4. **Whole-game real-input QA & fixes (PRs #75–#79):**
   - **Core path ([docs/QA.md](QA.md)):** Keyboard & controller playthroughs, save/load edge cases. Fixed `StakePicker` SpinBox focus trap and `Esc`/`B` cancel, controller New Game name fill (`"Jojo"`), slam hint clearance above power meter, empty-name save rejection, and `Esc`/`B` leave on pre-match/result screens.
   - **Areas, house rules & finale ([docs/QA-areas.md](QA-areas.md)):** Real-input playthroughs of BagScreen, all 7 areas/gates/exits/NPCs/junk/ambient groups, all 6 house rules, fiesta tournament (win, knocked-out, thin-bag lending), all 4 ending stills/`Skip`/one-shot guard, and post-game rematch check. Fixed `BagScreen` keyboard/controller `Sets` scrolling and `Tab`/`I`/`Y` toggle close, moved alley front-wall plant clear of `teks` view, and fixed all 4 match-UI follow-ups (hiding `TopPicker` on `order_chosen`, `"1 common"` singular text, clearing stale `StakePicker` refusal text, and area-specific `"Back to the ..."` labels).
5. **Sim junk sync, docs sync, & remaining QA coverage (PRs #81–#82):**
   - Updated `tests/test_playthrough_sim.gd` and [docs/BALANCE.md](BALANCE.md) to collect all 16 outdoor junk pickups (22 commons total across street, court, school yard, alley, and creek; pre-fiesta grind matches dropped to `48.6` careful / `32.7` bold / `25.5` geared across 900 games) and added `test_area_junk_matches_scenes` in `tests/test_playthrough.gd`.
   - Synced `CLAUDE.md` and [docs/ANTIGRAVITY.md](ANTIGRAVITY.md) to reflect Phase 5 completion.
   - Verified in-engine (PR #82): all 6 post-game rematches (`rival_1`–`rival_6`), all 5 second-resident NPCs (`court_kid_2`..`hall_kid_2`), `max_stake` refusal lines, `Ending` 9-second auto-advance timer, and `1920×1080` (INKORIA) + `1280×720` (no-INKORIA fallback) UI/hint layouts with zero bugs found.

---

## Remaining items (owner decisions, assets, and release)

Nothing is blocked on code or tests. Remaining work waits on owner decisions/assets:

1. **Owner hand playthrough & audio check:** Only scripted visual QA runs and simulated runs have played the full game; nobody has listened to the placeholder audio yet.
2. **Optional balance & UX calls:**
   - Replaying ties in story matches, renewable junk, blind pack pricing ([docs/BALANCE.md](BALANCE.md)).
   - Pause/quit during an active match ([docs/QA.md](QA.md)).
   - Provisional items: house rules of rivals 5–6 and post-game rematches, `CHOOSE_TOP` stacking order, rival/NPC names & looks, Legends set length.
3. **Owner-supplied assets:**
   - Curated pog face textures (`PogData.face_texture`) replacing code-drawn `PogFaces`.
   - Crouched ambient kid sprites (`holen`, `teks`).
   - Recorded pog SFX (`audio/sfx/<id>.ogg`) and music (`audio/music/<track>.ogg`).
   - Commercial font licence for `INKORIA.ttf` (currently local/git-ignored, personal use only) or a replacement font before any public release.
4. **Export & publish:** Run `tools/export.sh` and publish per [docs/ITCH.md](ITCH.md) only when the owner gives the go-ahead.
