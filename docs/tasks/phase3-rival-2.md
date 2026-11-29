# Task: feat/rival-2 (phase 3, wave 2)

**Branch:** `feat/rival-2` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2, §4, §6, `docs/PHASE3.md`, `data/npcs/` and `data/opponents/` (rival 1 and the kids are your templates), `dialogue/rival_1.dialogue` and `dialogue/kid_1.dialogue`, the `godot-dialogue-manager` project skill, `scripts/core/npc_data.gd`, `scripts/core/opponent_template.gd`, `scripts/npc/`, `scripts/flow/scene_flow.gd`, `scripts/flow/world.gd`, `scenes/areas/court.tscn`, `scripts/overworld/court_builder.gd`, `scripts/state/game_state.gd` (`apply_match_result`, flags, save), `tests/test_npc*.gd`, `tests/test_areas.gd`, this brief.
**You own:** `data/npcs/`, `data/opponents/`, `dialogue/`, `scripts/npc/`, `scenes/npc/`, `scenes/areas/court.tscn`, `scripts/overworld/court*.gd`, `scripts/flow/scene_flow.gd`, `tests/test_npc*.gd`, `tests/test_rival2*.gd`, and a **small additive edit** to `scripts/state/game_state.gd` for `current_area` (below). Another agent (`feat/pog-catalogue`) also makes small additive edits to `game_state.gd`: keep yours in a separate region, rebase onto the latest `main` before your PR, and do not reformat or reorder existing code. A third agent (`feat/school-yard`) owns the street scene and a new school yard: do not edit `scenes/overworld/street.tscn`. Do not edit `scripts/core/`.

## Build
Rival 2 lives on the basketball court (GDD §4, §6; the plan in `docs/PHASE3.md`: surface painted semento, house rule **missed slam hands over the stack**, fixed order after rival 1).

1. **The rival.** `data/npcs/rival_2.tres` (`NpcData`: `is_rival`, `house_rule = MISS_HANDS_STACK`, `surface_name` something like "Pinturang semento", a small `surface_bonus`), `data/opponents/rival_2.tres` (`OpponentTemplate`, hand-tuned and a little stronger than Jun-Jun). **Stakes:** the balance sim showed this rule makes short matches (mean ~3 slams at stakes 3–4, below the GDD's 4–8), so give rival 2 a higher stake range, for example `min_stake` 4 and `max_stake` 8, and report the numbers you got (see the balance sim in `tests/test_rules_balance.gd` and the `balance-sim-win-rate` skill). Name, look (`CharacterLook`) and one clear personality trait are yours to choose: **not loud like Jun-Jun, not a caricature**; real Taglish where a real kid would speak it. Put your choices and reasons in the PR so the owner can veto them. Place the rival at the court's `rival_2` marker (`World` already fills `NpcSpots` markers that have data under the marker's name).
2. **Dialogue** (`dialogue/rival_2.dialogue`): before the match (explain the rule in the kid's own words, as Jun-Jun explains two slams), an accept and a decline, a line after the player has beaten them (`beat_rival_2` is set by `GameState.apply_match_result`; check how rival 1's flag works and follow it), and a rematch line. Beating rival 2 is what opens the next areas, so the after-win line should hint at where to go next (the school yard and the alley), without opening anything itself.
3. **The court kids.** Two or three residents at `court_kid_1` / `court_kid_2` (and one more spot if you add one), regular NPCs on the newbie, steady or risky templates, each with a few lines of dialogue, each different. At least one should react to whether you have beaten rival 1 or 2 (flags).
4. **The way to the court.** The court is closed until `beat_rival_1`. Make sure rival 1's after-win line points the player to the court ("sa court"), in his voice. That is a small edit in `dialogue/rival_1.dialogue`.
5. **`current_area` in the save.** Wave 1 stored the current area as the flag `area_<id>` because `scripts/state/` was not in that branch. Add a real `current_area: StringName` field to `GameState` and its save and load (default street; an old save without it loads as the street; a bad type fails the load like other bad entries), and swap `SceneFlow._remember_area` / `_saved_area` over to it. Remove the `area_<id>` flag trick. Tests for the round trip and for the old save.

Dialogue and NPC tests must keep passing (`tests/test_npc*.gd`): every `.dialogue` file must compile, and every NPC id that a dialogue passes to `request_match` must have data.

## Tests
- `rival_2.tres` loads as `NpcData` with the right rule and an opponent template; every `request_match("...")` id in `dialogue/` has an NPC data file; dialogue compiles.
- `current_area` round trip, old save loads as the street, bad value fails the load, and `continue_game` puts the player in the saved area.
- The court's residents appear at their markers (an areas/flow test).
- A seeded simulated match against rival 2 through `MatchRules` and `GameState` finishes, the pogs add up, and `beat_rival_2` matches the result.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: a temporary driver sets `beat_rival_1`, travels to the court, and captures the residents standing at their spots, a talk with rival 2 (the rule explanation and the choice), and the pre-match screen showing the rule and the stake range. Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the court was checked on screen, the PR explains your choices (name, look, trait, stake range and the balance numbers) and CI is green. Open the PR; do not merge.
