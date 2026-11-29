# Task: feat/alley (phase 3, wave 3)

**Branch:** `feat/alley` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2, §4, §6, §7, `docs/PHASE3.md`, `docs/tasks/phase3-school-yard.md` (the pattern to copy), `scripts/core/` (`area_data.gd`, `match_enums.gd`), `scripts/flow/scene_flow.gd` (`travel_to`), `scripts/overworld/` (`area_scene.gd`, `area_exit.gd`, `area_lighting.gd`, `block_kit.gd`, `court_builder.gd`, `school_yard*.gd`), `scripts/art/pixel_textures.gd`, `scenes/areas/`, `data/areas/`, `data/npcs/` and `data/opponents/` (rivals 1–3 are templates), `dialogue/rival_3.dialogue`, `scripts/rules/match_rules.gd` (how `CHOOSE_TOP` works), the `laro-pogs-street-scene`, `godot-dialogue-manager` and `balance-sim-win-rate` project skills, `tests/test_areas.gd`, `tests/test_school_yard*.gd`, this brief.
**You own:** `scenes/areas/alley.tscn`, `scripts/overworld/alley*.gd`, `data/areas/alley.tres`, `scripts/art/alley_textures.gd` (new textures go here, not in `pixel_textures.gd`), `scenes/areas/court.tscn` and `scripts/overworld/court*.gd` (only to add one exit), `data/npcs/rival_4.tres`, `data/npcs/alley_kid_*.tres`, `data/opponents/rival_4.tres`, `data/opponents/alley_*.tres`, `dialogue/rival_4.dialogue`, `dialogue/alley_kid_*.dialogue`, `tests/test_alley*.gd`. Two other agents build other areas at the same time: never touch any other area, `scripts/core/`, `scripts/state/`, `scripts/flow/` or `scripts/match/`. Rebase onto the latest `origin/main` before your PR.

## Build
The alley and rival 4 (GDD §4, §6; plan in `docs/PHASE3.md`): surface **Plywood table (mesa)**, house rule **CHOOSE_TOP** (the player chooses which of their staked pogs go on top; the picker already exists), open order, opens after `beat_rival_2`.

1. **The area.** `scenes/areas/alley.tscn`, built like the court and the school yard from `BlockKit`, your new textures, the shared palette and the `AreaScene` base. A narrow eskinita between houses: hollow-block walls, a plywood table (mesa) under a tarp or a GI-sheet awning where pogs are played, laundry lines, potted plants in tin cans, a tricycle parked half in, a stray cat or two. Tight and lived-in, but walkable. **No real brands, logos or signs.** Its lighting preset is yours to choose from the four; say which and why. Camera as in the street (fixed angle, no rotation, GDD §11). Closed in so nobody falls out. Markers: `Entries/court`, an `Exits` marker, and `NpcSpots` with `rival_4`, `alley_kid_1`, `alley_kid_2`.
2. **Data and travel.** `data/areas/alley.tres` (`AreaData`, `gate_flag = beat_rival_2`, a Taglish `closed_hint` that tells the player who to beat first). One `AreaExit` in the court leading here, and one back, with matching entry markers. The court must stay walkable and its tests green.
3. **Rival.** `data/npcs/rival_4.tres` (`is_rival`, `house_rule = CHOOSE_TOP`, `surface_name`, a small `surface_bonus`) and `data/opponents/rival_4.tres` (hand-tuned, a little stronger than rival 3). Normal stakes; a range like 3–6 is fine. Report the match length and win rate from the balance sim. Name, look and one clear personality trait are yours: **not loud, not a caricature, clearly different from Jun-Jun, Rina and Maricel** (another agent writes a rival at the same time; you don't know theirs), real Taglish. Put your choices and reasons in the PR so the owner can veto them.
4. **Dialogue.** `dialogue/rival_4.dialogue`: explain the rule in their own words, accept and decline (`do SceneFlow.request_match("rival_4")`), an after-win line (`beat_rival_4`, set by `GameState.apply_match_result`), a rematch line. Two residents as regular NPCs (newbie, steady or risky templates, or your own `data/opponents/alley_*.tres`), a few lines each, one reacting to a flag.

Every `.dialogue` file must compile, and every `request_match("...")` id must have an NPC data file (`tests/test_npc*.gd` checks this).

## Tests (`tests/test_alley*.gd`)
- The scene instantiates; its markers exist; the new `AreaExit`s name an area and entry that exist; a flood-fill like the yard's test shows the area is walkable and closed in.
- The area is gated by `beat_rival_2`: `travel_to` refuses before the flag and works after.
- Rival data loads with the right rule; dialogue compiles; the residents appear at their markers.
- A seeded simulated match against the rival finishes under `CHOOSE_TOP` and the pogs add up.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: a temporary driver sets the gate flag, goes from the court through the new exit, and captures the area with its residents, a talk with the rival, the closed-gate hint (flag unset), and the way back. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit bit by bit, one logical change per commit, conventional messages. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR.

## Done when
`tests/run.sh` is green, the area and the talk were checked on screen, the PR explains your choices (lighting, name, look, trait, stake range, balance numbers), and CI is green. Open the PR; do not merge.
