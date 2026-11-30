# Phase 5 plan: completion

Phases 1–4 are merged. An audit against the GDD (2026-12-01) found what still keeps this from being a complete game that a stranger could pick up and finish. The owner told the coordinator to finish it "in your terms", so this phase closes those gaps with no owner-supplied assets and no owner decisions. **Still off limits:** exporting, publishing, the owner's own art and sound, GDD §11.

Three tasks, run as three agents on three branches. Rules for everyone: `CLAUDE.md`, `AGENTS.md`, `docs/ANTIGRAVITY.md` (git rules: grouped commits, no AI attribution, never `main`, rebase-merge; text rules: English, painted world text Tagalog; INKORIA stays local).

## Task A: onboarding and credits (`feat/onboarding`)
**Owns:** `scripts/menus/`, `scenes/menus/`, `tests/test_onboarding*.gd`, `tests/test_credits*.gd`, and small additive edits to `scripts/title/title.gd`, `scenes/title/title.tscn`, `scripts/menus/pause_menu.gd`, `scripts/match/match_controller.gd` (hint lines only).
**Don't touch** areas, dialogue, `scripts/core/`, `scripts/state/` except one new flag name through `GameState.set_flag`.

A new player currently learns nothing about the controls or the slam.
1. **How to play screen** (`scenes/menus/how_to_play.tscn`, a `MenuScreen`): controls for keyboard and controller (move, interact, bag, zoom, pause, accept and back), and the idea of the game in a few short plain lines (stake pogs, win what flips, bato-bato-pik decides who slams first, the two presses: lock the aim, then stop the power meter in the green). Opens from the title (a "How to play" button) and from the pause menu. Read the real input map (`InputMap.action_get_events`) so the keys shown are the real ones.
2. **First-time hints:** the first time the player opens the stake picker, the hand picker and the slam input, show one short non-blocking hint line (a label, dismissed by the first press). Remember each as a flag (`hint_stake`, `hint_hand`, `hint_slam`) through `GameState.set_flag` so it shows once per save. Never blocks input and never changes outcomes.
3. **Credits screen** (`scenes/menus/credits.tscn`): the game's title and "made with Godot 4" (MIT), Dialogue Manager by Nathan Hoad (MIT), the interface font INKORIA by its author **only if the file is present** (`FontSetup.load_font() != null`), and a line saying pog faces and sounds are provisional. Opens from the title (a "Credits" button) and the pause menu. Check `addons/dialogue_manager/LICENSE` and Godot's licence text for the exact notices and keep them accurate.
4. Tests: the screens instantiate; the how-to-play text lists every action in the input map that the game uses; each hint flag shows once and then never (pure function over a flag set); the credits omit INKORIA without the font.
5. Visual check: the title with its new buttons, the three screens, and each hint, with the larger INKORIA text.

## Task B: whole-game QA with real inputs, split in two (2026-12-01)
Tasks A and C are merged. Task B runs as **two parallel branches by two tools**, with disjoint files so they can't collide. The method below (real input events, `--write-movie` frames, a temporary driver never committed) applies to both. A bug in the other half's files goes in your report, not fixed.

| Half | Tool | Branch | Plays | Report | May fix |
|---|---|---|---|---|---|
| **B1 core path** | Claude Code | `fix/qa-core` | steps 1, 2 and 4 below (keyboard and controller runs on the street and Jun-Jun's match; save and load), plus the first-time hint strip against the slam power meter in a real match | `docs/QA.md` | `scripts/match/`, `scenes/match/`, `scripts/ui/`, `scenes/ui/`, `scripts/stack/`, `scripts/menus/`, `scenes/menus/`, `scripts/title/`, `scenes/title/`, `scripts/state/`, `scripts/flow/`, `scenes/flow/`, `tests/test_qa_core*.gd` |
| **B2 areas and finale** | Antigravity | `fix/qa-areas` | step 3 below (every area and its NPCs, one match per house rule including the combined ones, the fiesta tournament start to finish, the ending), plus the plaza's and school yard's ambient groups on screen | `docs/QA-areas.md` | `scripts/overworld/`, `scripts/art/`, `scenes/areas/`, `scenes/overworld/`, `data/`, `dialogue/`, `scripts/npc/`, `scenes/npc/`, `scripts/screens/`, `scenes/screens/`, `scripts/ending/`, `scenes/ending/`, `tests/test_qa_areas*.gd` |

Neither edits `scripts/core/`, `project.godot` (except the temporary driver, restored), `docs/GDD.md`, or the other half's report.

### Original Task B text (both halves follow it)
**Owns:** `docs/QA.md` (new), `tests/test_qa*.gd` (regression tests), and **bug fixes only in files that Tasks A and C don't own** (not `scripts/menus/`, the title, the pause menu, `scripts/match/match_controller.gd` hint lines, or `scripts/overworld/ambient*.gd`). A bug in those files goes in `docs/QA.md`, not fixed.

Nobody has played the whole game through the real UI. Do it with a temporary autoload driver (never committed) that feeds real input events (`Input.parse_input_event` with action, key and joypad events; no direct method calls on game scripts except to set up flags), reading PNG frames (`--write-movie`, console exe, windowed):
1. **Keyboard run:** title → new game → intro → walk the street → junk → magbobote → sari-sari → bag → Jun-Jun's match (stake, hand, slams) → result → back on the street → quit to title → Continue.
2. **Controller run:** the same key moments with joypad events only (left stick, A, B, Start, Y): everything reachable, focus never lost, the slam playable.
3. **Every area and rival:** set the story flags and visit each area, talk to each NPC (a sample per area), play one match per house rule (`TWO_SLAMS`, `MISS_HANDS_STACK`, `DOUBLE_STACK`, `CHOOSE_TOP`, and the two combined rules), the fiesta tournament start to finish, and the ending.
4. **Save and load:** quit mid-game and Continue at three points (street, in an area, after the fiesta); a save with a missing or extra field, and a broken file.
5. **Look for:** script errors in the log, stuck focus, text clipping or overflowing, an input that does nothing, a softlock (a screen with no way out), a wrong sound, a missing exit, an NPC that can't be reached, a gate that never opens, pogs that appear or vanish.
Fix what you can in your allowed files with a regression test each. Write `docs/QA.md`: what you ran, what you found (severity, where, how to reproduce), what you fixed, and what is left. Be honest about what you could not check.

## Task C: ambient street games (`feat/ambient-games`)
**Owns:** `scripts/overworld/ambient*.gd` (new), `scripts/art/ambient_textures.gd` (new), the builders and scenes of the court, school yard, alley and plaza **only to place the ambient groups** (one marker or call each), `tests/test_ambient*.gd`.

GDD §2: the other street games (teks, holen, piko, patintero, sipa) appear **only as background ambient animation, never playable**. The street has piko. Add the rest, a small group in each place that suits it, as looping sprite animations built from `PixelSprites` frames like `PikoKid`:
- **Court:** sipa (a kid keeping a sipa in the air, another waiting).
- **School yard:** holen (kids crouched over marbles, a flick and a roll) and patintero (two kids guarding lines, a runner dodging).
- **Alley:** teks (a pile of flat cards and a kid flicking).
- **Plaza:** kids playing patintero or sipa at the edge, away from the tournament table.
Rules: no collision with the player's path, never interactable, no sound, cheap (no per-frame allocation), and nothing blocks an `NpcSpot` or an exit. Colours from the shared palette, no real brands.
Tests: each group instantiates, has its animation frames, and no ambient kid sits on an `NpcSpots` marker or exit (distance check). Visual check: each area with its group.

## Done for the phase
All three PRs merged, `tests/run.sh` green, `docs/QA.md` has no open severe bug, and the handoff updated. Then the game is complete apart from what only the owner can give: art, sound, name and rule choices, licensing, and the export.
