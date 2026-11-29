# Task: feat/school-yard (phase 3, wave 2)

**Branch:** `feat/school-yard` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2, §4, §6, §7, `docs/PHASE3.md`, `scripts/core/area_data.gd`, `scripts/flow/scene_flow.gd` (`travel_to`), `scripts/overworld/` (`area_scene.gd`, `area_exit.gd`, `area_lighting.gd`, `court_builder.gd`, `street_builder.gd`, `block_kit.gd`), `scenes/areas/court.tscn`, `scenes/overworld/street.tscn`, `data/areas/`, `data/npcs/` and `data/opponents/` (rival 1 and the kids are templates), `dialogue/rival_1.dialogue`, the `laro-pogs-street-scene` and `godot-dialogue-manager` project skills, `tests/test_areas.gd`, `tests/test_npc*.gd`, this brief.
**You own:** `scenes/areas/school_yard.tscn`, `scripts/overworld/school_yard*.gd`, `data/areas/school_yard.tres`, `scenes/overworld/street.tscn` and `scripts/overworld/street*.gd` (to add one exit), `scripts/art/pixel_textures.gd` (additive: new textures only), `data/npcs/rival_3.tres`, `data/npcs/yard_kid_*.tres`, `data/opponents/rival_3.tres`, `data/opponents/yard_*.tres`, `dialogue/rival_3.dialogue`, `dialogue/yard_kid_*.dialogue`, `tests/test_school_yard*.gd`. `feat/rival-2` owns the court, `dialogue/rival_1.dialogue`, `scripts/flow/scene_flow.gd` and a `current_area` edit to `GameState`: do not touch those. Rebase onto the latest `main` before your PR. Do not edit `scripts/core/` or `scripts/state/`.

## Build
The third area and its rival (GDD §4, §6; plan in `docs/PHASE3.md`: the school yard, packed dirt (lupa), house rule **double-height stack**, open order after rival 2).

1. **The area.** `scenes/areas/school_yard.tscn` built like the court from `BlockKit`, `PixelTextures` and the shared palette (blocky geometry, code-generated pixel textures, `AreaScene` base): a packed-dirt (lupa) yard with a flagpole, a classroom block of hollow blocks with jalousie or capiz windows and a corrugated roof, a big shade tree, a few lived-in details (a worn patch where kids play, a tire or monkey bars, chalk marks, a water jug stand, school-bell on a post). **No real brands, logos or signs of real schools.** Its lighting preset is yours to choose from the four, but not the court's `MORNING`: say which and why. Camera as in the street (fixed angle; no rotation, GDD §11). Closed in so nobody falls out. Name its markers: `Entries/street`, an `Exits` marker, and `NpcSpots` with `rival_3`, `yard_kid_1`, `yard_kid_2`.
2. **Data and travel.** `data/areas/school_yard.tres` (`AreaData`, `gate_flag = beat_rival_2`, a `closed_hint` in Taglish that tells the player what to do, e.g. who to beat first). An `AreaExit` in the street (west end, mirror of the court exit at the east end) and one back from the yard, with matching entry markers. The street must stay walkable and its tests green.
3. **Rival 3.** `data/npcs/rival_3.tres` (`is_rival`, `house_rule = DOUBLE_STACK`, `surface_name` "Lupa", a small `surface_bonus`), `data/opponents/rival_3.tres` (hand-tuned, a bit stronger than rival 1). **Stakes:** with `DOUBLE_STACK` each side stakes `2 * n`, so keep the range small, for example `min_stake` 2 and `max_stake` 4 (so 4–8 pogs a side), and report the match length and win rate from the balance sim (`tests/test_rules_balance.gd`, `balance-sim-win-rate` skill). Name, look and one clear personality trait are yours: **not loud, not a caricature, and clearly different from Jun-Jun and rival 2** (who is being written by another agent at the same time: you only know it is a calm kid on the court), real Taglish. Put your choices and reasons in the PR so the owner can veto them.
4. **Dialogue.** `dialogue/rival_3.dialogue`: explain the rule in their own words (twice the pogs, a tall stack), accept and decline, an after-win line (`beat_rival_3`, set by `GameState.apply_match_result`: check how rival 1's flag works), a rematch line. Two yard kids as regular NPCs (newbie, steady or risky templates) with a few lines each, one reacting to flags.
5. **Story beat:** how the player learns the school yard is open. Beating rival 2 sets `beat_rival_2`, which opens the gate; the closed hint and rival 3's lines are enough for this wave. Do not edit rival 2's dialogue.

Every `.dialogue` file must compile and every `request_match("...")` id must have an NPC data file (`tests/test_npc*.gd` checks this).

## Tests
- `school_yard.tscn` instantiates; its entry markers exist; every `AreaExit` on the street, the court and the yard names an area and entry that exist; a flood-fill like the court's test shows it is walkable and closed in.
- `data/areas/school_yard.tres` is gated by `beat_rival_2`; `travel_to` refuses before the flag and works after.
- Rival 3 data loads with the right rule; dialogue compiles; the yard residents appear at their markers.
- A seeded simulated match against rival 3 finishes under `DOUBLE_STACK` and the pogs add up.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: a temporary driver sets `beat_rival_1` and `beat_rival_2`, walks (or teleports) from the street through the west exit, and captures the yard with its residents in the chosen light, a talk with rival 3, the closed-gate hint (flag unset), and the way back. Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the yard and the talk were checked on screen, the PR explains your choices (lighting, name, look, trait, stake range, balance numbers) and CI is green. Open the PR; do not merge.
