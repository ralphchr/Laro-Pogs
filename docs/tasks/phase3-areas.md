# Task: feat/areas (phase 3, wave 1)

**Branch:** `feat/areas` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2, §6, §7, `docs/PHASE3.md`, `scripts/core/area_data.gd`, `scripts/core/area_enums.gd`, `scripts/core/interactable.gd`, `scripts/flow/`, `scenes/flow/world.tscn`, `scripts/overworld/`, `scenes/overworld/`, `scripts/art/`, `scripts/state/game_state.gd` (flags), the `laro-pogs-street-scene` project skill, this brief.
**You own:** `scripts/flow/`, `scenes/flow/`, `scripts/overworld/`, `scenes/overworld/`, `scenes/areas/`, `scripts/art/`, `data/areas/`, `tests/test_areas*.gd`, `tests/test_flow*.gd`, `tests/test_overworld*.gd`. Do **not** edit `scripts/core/` (`AreaData` and `AreaEnums` already exist), `scripts/state/`, `scripts/match/`, `scripts/rules/`, `scripts/ui/`, `scenes/match/`. If you need a contract change, say so in the PR.

## Build
The game has one area (the street). Make **areas** a thing, and add the basketball court as the second one.

1. **Data:** `data/areas/street.tres` and `data/areas/court.tres` (`AreaData`). The street is always open; the court opens with flag `beat_rival_1` and shows its `closed_hint` otherwise.
2. **Travel:** `SceneFlow.travel_to(area_id: StringName, entry: StringName = &"") -> bool`. It looks up `data/areas/<id>.tres`, refuses (returns false) when `gate_flag` is set and not in `GameState`, and otherwise loads the area in the `World`. Remember where the player entered. Autosave on every area transition (GDD §6) through the existing `World` autosave. Keep `SceneFlow.return_to_street()` working (rename it only if you update every caller and test).
3. **Exits:** an `AreaExit` interactable (extends `Interactable`, physics layer 2) placed at the edge of an area. Interacting travels to its `area_id` and `entry` marker. A closed exit shows its `closed_hint` in a small balloon-style message, using the existing dialogue balloon or a plain themed label (your call), and does not travel. The street gets an exit to the court. The court has an exit back to the street, and the player arrives at the matching entry marker.
4. **Lighting presets:** one place that turns `AreaEnums.Lighting` into the scene's sun, ambient, sky, fog and glow values: `MORNING`, `GOLDEN_HOUR` (the street's current look, unchanged), `RAINY_AFTERNOON`, `FIESTA_NIGHT`. An area applies the preset its `AreaData` names. Keep the tilt-shift and glow from the street. Light particles (fireflies, dust) may vary by preset. No clock, no day/night cycle, no weather toggles (GDD §11): a preset is fixed per area.
5. **The basketball court:** `scenes/areas/court.tscn`, built like the street from `BlockKit` and `PixelTextures` (blocky geometry, code-generated pixel textures, one palette): a painted-semento half court with a hoop nailed to a post, hollow-block walls, a bench, a few lived-in details (a deflated ball, tsinelas, chalk marks). `MORNING` lighting. Camera as in the street (fixed angle). The player spawns at the `entry` marker. It has **no residents yet**; leave a `NpcSpots` node with named markers (`rival_2` and one or two others) so wave 2 can fill them. The court is walkable with no gaps to fall out of.
6. **Match return:** a match started on the court returns to the court (`return_position` already stores where the player stood; it needs the area too).
7. **Save:** the current area is saved with the game and `continue_game` puts the player back in it. This needs a field in the save file. That is `scripts/state/`, which you may **not** edit: instead keep the area in a flag-like entry that `GameState` already saves (for example the flag `area_court` while in the court) and say in the PR what the proper field should be. Do not add dependencies.

## Tests (`tests/test_areas.gd`, plus updates to flow/overworld tests)
- `travel_to`: open area travels, gated area refuses, unknown id refuses and pushes no script error.
- The lighting presets: each preset gives distinct values; `GOLDEN_HOUR` equals what the street uses now.
- `court.tscn` instantiates; its entry markers exist; every `AreaExit` on the street and the court names an area that exists in `data/areas/`.
- Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill. A temporary driver teleports the player to the street's exit, walks through to the court, and captures the court in `MORNING` light, a closed exit's hint (before `beat_rival_1`), and the way back. Also capture the other three presets on the court (temporary override) to see that they all read well. Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the frames were checked, the PR says how the save gap is handled, and CI is green. Open the PR; do not merge.
