# Task: feat/match-story (slice integration)

**Branch:** `feat/match-story` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3–§6, `scripts/core/`, `scripts/flow/scene_flow.gd`, `scripts/state/game_state.gd` (public functions), `scripts/rules/`, `scripts/match/match_controller.gd`, `scenes/match/match.tscn`, this brief.
**You own:** `scripts/match/`, `scenes/match/`, `tests/test_match*.gd`.

## Build
Change the match scene so it is played **against `SceneFlow.current_npc` with the player's real pogs**, and keep the F6 test mode.

- **Story mode** (`SceneFlow.current_npc` is set):
  - No opponent menu. The opponent is `npc.opponent`.
  - **Before staking:** show the surface and the house rule (e.g. "Semento · House rule: two slams per turn (dalawang tira)") and the opponent's stake range. If `GameState.bag.size()` is below the opponent's `min_stake`, show "You need at least N pogs in your bag." with a **Back to the street** button (`SceneFlow.return_to_street()`). Never trap the player in the stake picker.
  - **Stake:** the picker shows `GameState.bag`; refusals as now. Remove the staked pogs from `GameState.bag`.
  - The opponent's pogs come from `GameState.opponent_stake(npc, n, rng)`.
  - Set up `MatchState` from the NPC: `player_slammer = GameState.equipped_slammer`, `house_rule = npc.house_rule`, `surface_bonus = npc.surface_bonus`.
  - The HUD also shows the surface and the house rule.
  - **End:**
    - Note `GameState.reputation_title()`, call `line := GameState.apply_match_result(npc, state)`, then `GameState.save_game()`.
    - Show the verdict, the score, the net gain, `line` if it isn't empty, and **"New title: …!"** if the title changed.
    - Then a single **Back to the street** button (`SceneFlow.return_to_street()`).
- **Test mode** (no `current_npc`, running `match.tscn` with F6):
  - If `GameState.player_name` is empty, call `GameState.new_game("Tester")`.
  - Show the 4-opponent menu as now. A pick makes a stand-in `NpcData` (id, display name and opponent from the template, no house rule), then runs the same match code as story mode.
  - Don't save; after the result, show the opponent menu again.
- Remove the old local bag and safety net from the controller. `GameState` owns both now.
- Keep pacing constants local; outcome numbers stay in `MatchTuning`. Keep the `MATCH …` print line for the playtest gate.

Factor the pure decisions into static functions so they can be tested, e.g. `can_stake(bag_size, template) -> bool` and `result_text(...) -> String`.

## Tests (`tests/test_match.gd`)
- `can_stake` boundaries.
- `result_text` with a win, a loss, a tie, a safety-net line and a title change.
- `match.tscn` instantiates.
- A full simulated story match through `MatchRules` + `GameState` (no nodes): stake from a `new_game` bag against `data/npcs/rival_1.tres` with seeded RNG. Then `apply_match_result`; the pogs add up and the `beat_rival_1` flag matches the result.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill. Have a driver set `SceneFlow.current_npc = SceneFlow.npc_data(&"rival_1")` (or load `data/npcs/rival_1.tres` directly while `npc_data` is still a stub on `main`), play a full match, and look at the pre-match info, the HUD and the result screen. Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the frames were checked, the PR is open, and CI is green.
