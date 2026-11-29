# Task: feat/hall (phase 3, wave 4)

**Branch:** `feat/hall` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2, §4, §6, §7, `docs/PHASE3.md`, `docs/tasks/phase3-school-yard.md` (the pattern to copy), `scripts/core/` (`area_data.gd`, `match_enums.gd`), `scripts/flow/scene_flow.gd` (`travel_to`), `scripts/overworld/` (`area_scene.gd`, `area_exit.gd`, `area_lighting.gd`, `block_kit.gd`, `court_builder.gd`, `school_yard*.gd`), `scripts/art/pixel_textures.gd`, `scenes/areas/`, `data/areas/`, `data/npcs/` and `data/opponents/` (rivals 1–3 are templates), `dialogue/rival_3.dialogue`, `scripts/rules/match_rules.gd` (how `DOUBLE_CHOOSE_TOP` works), the `laro-pogs-street-scene`, `godot-dialogue-manager` and `balance-sim-win-rate` project skills, `tests/test_areas.gd`, `tests/test_school_yard*.gd`, this brief.
**You own:** `scenes/areas/hall.tscn`, `scripts/overworld/hall*.gd`, `data/areas/hall.tres`, `scripts/art/hall_textures.gd` (new textures go here, not in `pixel_textures.gd`), `scenes/areas/alley.tscn` and `scripts/overworld/alley*.gd` (only to add one exit), `data/npcs/rival_6.tres`, `data/npcs/hall_kid_*.tres`, `data/opponents/rival_6.tres`, `data/opponents/hall_*.tres`, `dialogue/rival_6.dialogue`, `dialogue/hall_kid_*.dialogue`, `tests/test_hall*.gd`. Two other agents work at the same time (the stack animation and the post-game): never touch any other area, `scripts/core/`, `scripts/state/`, `scripts/flow/` or `scripts/match/`. Rebase onto the latest `origin/main` before your PR.

## Build
The barangay hall and rival 6, the last rival (GDD §4, §6; plan in `docs/PHASE3.md`): surface **Tiled floor (baldosa)**, house rule **DOUBLE_CHOOSE_TOP** (**PROVISIONAL, owner may veto**: a double-height stack, and the player chooses which of their pogs go on top; say so in the PR), **last** in the order: the hall opens only when rivals 3, 4 **and** 5 are beaten.

1. **The area.** `scenes/areas/hall.tscn`, built like the court and the school yard from `BlockKit`, your new textures, the shared palette and the `AreaScene` base. The barangay hall: a low concrete building with a tiled floor (machuca-style tiles, invented patterns), a long wooden bench, a notice board with hand-written notices (no real names), a ceiling fan, a trophy shelf, potted palms at the door, the Philippine flag on its pole outside is fine but no official seals or logos. Indoor, so pick the lighting preset that fits a lit room. **No real brands, logos or signs.** Its lighting preset is yours to choose from the four; say which and why. Camera as in the street (fixed angle, no rotation, GDD §11). Closed in so nobody falls out. Markers: `Entries/alley`, an `Exits` marker, and `NpcSpots` with `rival_6`, `hall_kid_1`, `hall_kid_2`.
2. **Data and travel.** `data/areas/hall.tres` (`AreaData`, `gate_flag = beat_rival_3` and `also_requires = [beat_rival_4, beat_rival_5]` (merged contract: `SceneFlow.is_open` checks every flag), a Taglish `closed_hint` that tells the player who to beat first). One `AreaExit` in the alley leading here, and one back, with matching entry markers. The alley must stay walkable and its tests green.
3. **Rival.** `data/npcs/rival_6.tres` (`is_rival`, `house_rule = DOUBLE_CHOOSE_TOP`, `surface_name`, a small `surface_bonus`) and `data/opponents/rival_6.tres` (hand-tuned, a little stronger than rival 3). With a double stack each side stakes `2 * n`, so keep the range small, e.g. `min_stake` 2 and `max_stake` 4. The last rival should be the hardest so far: tune a little above rivals 4 and 5. Report the match length and win rate from the balance sim. Name, look and one clear personality trait are yours: **not loud, not a caricature, clearly different from Jun-Jun, Rina and Maricel** (another agent writes a rival at the same time; you don't know theirs), real Taglish. Put your choices and reasons in the PR so the owner can veto them.
4. **Dialogue.** `dialogue/rival_6.dialogue`: explain the rule in their own words, accept and decline (`do SceneFlow.request_match("rival_6")`), an after-win line (`beat_rival_6`, set by `GameState.apply_match_result`), a rematch line. **Story beat:** after the win, rival 6 tells the player the fiesta tournament on the plaza is now theirs to enter (the plaza opens with `beat_rival_6`). Also set rival 6's post-game fields in `data/npcs/rival_6.tres` (`postgame_house_rule`, `postgame_opponent`, a harder variant; another agent does rivals 1–5). Two residents as regular NPCs (newbie, steady or risky templates, or your own `data/opponents/hall_*.tres`), a few lines each, one reacting to a flag.

Every `.dialogue` file must compile, and every `request_match("...")` id must have an NPC data file (`tests/test_npc*.gd` checks this).

## Tests (`tests/test_hall*.gd`)
- The scene instantiates; its markers exist; the new `AreaExit`s name an area and entry that exist; a flood-fill like the yard's test shows the area is walkable and closed in.
- The hall stays closed with any one of `beat_rival_3`, `beat_rival_4`, `beat_rival_5` missing, and opens with all three.
- Rival data loads with the right rule; dialogue compiles; the residents appear at their markers.
- A seeded simulated match against the rival finishes under `DOUBLE_CHOOSE_TOP` and the pogs add up.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: a temporary driver sets the gate flag, goes from the alley through the new exit, and captures the area with its residents, a talk with the rival, the closed-gate hint (flag unset), and the way back. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit bit by bit, one logical change per commit, conventional messages. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR.

## Done when
`tests/run.sh` is green, the area and the talk were checked on screen, the PR explains your choices (lighting, name, look, trait, stake range, balance numbers), and CI is green. Open the PR; do not merge.
