# Task: feat/creek (phase 3, wave 3)

**Branch:** `feat/creek` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2, §4, §6, §7, `docs/PHASE3.md`, `docs/tasks/phase3-school-yard.md` (the pattern to copy), `scripts/core/` (`area_data.gd`, `match_enums.gd`), `scripts/flow/scene_flow.gd` (`travel_to`), `scripts/overworld/` (`area_scene.gd`, `area_exit.gd`, `area_lighting.gd`, `block_kit.gd`, `court_builder.gd`, `school_yard*.gd`), `scripts/art/pixel_textures.gd`, `scenes/areas/`, `data/areas/`, `data/npcs/` and `data/opponents/` (rivals 1–3 are templates), `dialogue/rival_3.dialogue`, `scripts/rules/match_rules.gd` (how `TWO_SLAMS_MISS_HANDS` works), the `laro-pogs-street-scene`, `godot-dialogue-manager` and `balance-sim-win-rate` project skills, `tests/test_areas.gd`, `tests/test_school_yard*.gd`, this brief.
**You own:** `scenes/areas/creek.tscn`, `scripts/overworld/creek*.gd`, `data/areas/creek.tres`, `scripts/art/creek_textures.gd` (new textures go here, not in `pixel_textures.gd`), `scenes/areas/school_yard.tscn` and `scripts/overworld/school_yard*.gd` (only to add one exit), `data/npcs/rival_5.tres`, `data/npcs/creek_kid_*.tres`, `data/opponents/rival_5.tres`, `data/opponents/creek_*.tres`, `dialogue/rival_5.dialogue`, `dialogue/creek_kid_*.dialogue`, `tests/test_creek*.gd`. Two other agents build other areas at the same time: never touch any other area, `scripts/core/`, `scripts/state/`, `scripts/flow/` or `scripts/match/`. Rebase onto the latest `origin/main` before your PR.

## Build
The creek and rival 5 (GDD §4, §6; plan in `docs/PHASE3.md`): surface **Damp packed dirt (basang lupa)**, house rule **TWO_SLAMS_MISS_HANDS** (**PROVISIONAL, owner may veto**: two slams per turn, but a slam that wins nothing hands the whole stack to the other side; say so in the PR), open order, opens after `beat_rival_2`.

1. **The area.** `scenes/areas/creek.tscn`, built like the court and the school yard from `BlockKit`, your new textures, the shared palette and the `AreaScene` base. A shallow creek at the edge of the barangay: a concrete footbridge or stepping stones, damp packed-dirt banks, bamboo and banana plants, a flat dry board where pogs are played, an old tire swing, dragonflies as tiny details. Water is decoration, never a hazard. **No real brands, logos or signs.** Its lighting preset is yours to choose from the four; say which and why. Camera as in the street (fixed angle, no rotation, GDD §11). Closed in so nobody falls out. Markers: `Entries/school_yard`, an `Exits` marker, and `NpcSpots` with `rival_5`, `creek_kid_1`, `creek_kid_2`.
2. **Data and travel.** `data/areas/creek.tres` (`AreaData`, `gate_flag = beat_rival_2`, a Taglish `closed_hint` that tells the player who to beat first). One `AreaExit` in the school yard leading here, and one back, with matching entry markers. The school yard must stay walkable and its tests green.
3. **Rival.** `data/npcs/rival_5.tres` (`is_rival`, `house_rule = TWO_SLAMS_MISS_HANDS`, `surface_name`, a small `surface_bonus`) and `data/opponents/rival_5.tres` (hand-tuned, a little stronger than rival 3). Miss-hands matches run short, so keep stakes higher, e.g. `min_stake` 4 and `max_stake` 8, and check the balance sim reaches about 4–8 slams. Report the match length and win rate from the balance sim. Name, look and one clear personality trait are yours: **not loud, not a caricature, clearly different from Jun-Jun, Rina and Maricel** (another agent writes a rival at the same time; you don't know theirs), real Taglish. Put your choices and reasons in the PR so the owner can veto them.
4. **Dialogue.** `dialogue/rival_5.dialogue`: explain the rule in their own words, accept and decline (`do SceneFlow.request_match("rival_5")`), an after-win line (`beat_rival_5`, set by `GameState.apply_match_result`), a rematch line. Two residents as regular NPCs (newbie, steady or risky templates, or your own `data/opponents/creek_*.tres`), a few lines each, one reacting to a flag.

Every `.dialogue` file must compile, and every `request_match("...")` id must have an NPC data file (`tests/test_npc*.gd` checks this).

## Tests (`tests/test_creek*.gd`)
- The scene instantiates; its markers exist; the new `AreaExit`s name an area and entry that exist; a flood-fill like the yard's test shows the area is walkable and closed in.
- The area is gated by `beat_rival_2`: `travel_to` refuses before the flag and works after.
- Rival data loads with the right rule; dialogue compiles; the residents appear at their markers.
- A seeded simulated match against the rival finishes under `TWO_SLAMS_MISS_HANDS` and the pogs add up.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: a temporary driver sets the gate flag, goes from the school yard through the new exit, and captures the area with its residents, a talk with the rival, the closed-gate hint (flag unset), and the way back. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit bit by bit, one logical change per commit, conventional messages. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR.

## Done when
`tests/run.sh` is green, the area and the talk were checked on screen, the PR explains your choices (lighting, name, look, trait, stake range, balance numbers), and CI is green. Open the PR; do not merge.
