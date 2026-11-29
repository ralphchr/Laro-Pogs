# Task: feat/tournament (phase 3, wave 1)

**Branch:** `feat/tournament` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §5, §6 (Fiesta tournament, Saving), `docs/PHASE3.md`, `scripts/core/`, `scripts/state/game_state.gd`, `scripts/rules/match_rules.gd`, `tests/test_state.gd`, this brief.
**You own:** `scripts/state/tournament.gd`, `scripts/rules/bracket.gd`, `tests/test_tournament*.gd`, and **small additive edits** to `scripts/state/game_state.gd` for the hooks below (a field, a save entry, a few functions; never change the existing save format's meaning). Do **not** edit `scripts/core/`, the match controller, the UI, areas or flow. This wave is **pure logic with tests**. The tournament screen and the plaza come in wave 4.

## Build (GDD §6, "Fiesta tournament")
Single elimination, **8 players, 3 matches** for the player to win it. Entry costs pogs. **Staked pogs are not at risk** in the tournament. Prize: a unique legendary pog, a unique slammer, and the ending.

1. **`Bracket`** (`scripts/rules/bracket.gd`, `class_name Bracket`, `RefCounted`): the player plus 7 NPC ids in 8 seeded slots; `round_count()` is 3; `opponent_for_player() -> StringName` gives the player's next opponent; `report_player_result(won: bool, rng)` advances the bracket; the other matches of the round are decided by the **NPCs' strength** (a function of their `OpponentTemplate`, with the passed RNG so tests are deterministic). `is_over()`, `player_won_tournament()`, `round_name()` ("Quarterfinals", "Semifinals", "Finals"). A loss ends the player's run.
2. **`Tournament`** (`scripts/state/tournament.gd`, `class_name Tournament`, `RefCounted`): the state around the bracket.
   - `ENTRY_FEE` (a constant in pogs; propose a number, justify it in the PR from the economy in `GameState`), `can_enter(bag)`, `enter(bag) -> bool` takes the fee out of the **bag** (commons first, like the safety net's reverse; document the rule) and builds the bracket from the 7 NPCs it is given.
   - `stake_at_risk() -> bool` is false: a match played inside the tournament does **not** take staked pogs from the bag and does not give the opponent's pogs. Provide `apply_match_result(won: bool)` that only advances the bracket and returns text for the result screen, so the match controller can call it later instead of `GameState.apply_match_result`.
   - Prizes: `prize_pog()` (a unique legendary pog id that is **not** in the shop or blind-pack odds; add it to `PogCatalogue` only if you must, and say so), `prize_slammer()` (a unique slammer), and the flag `won_fiesta_tournament` set on a win.
   - Rematch rules: a player eliminated can re-enter later by paying again (the fee is the sink). A winner cannot re-enter (the post-game has rematches elsewhere).
3. **Save:** the tournament in progress is part of the save (round and results, plain JSON, GDD §6: one slot). Add `tournament` to `GameState`'s save and load. A save without it loads as "no tournament". Keep `_SAVE_VERSION` handling safe: an old save must still load, a bad `tournament` entry must make the whole load fail the way other bad entries do. Add `GameState.tournament: Tournament` (null when none) and let it emit `changed`.
4. **No UI, no scene, no dialogue.**

## Tests (`tests/test_tournament.gd`)
- Bracket: 8 players, 3 rounds, the player wins by winning 3 results and loses on the first loss; same seed gives the same bracket; a stronger NPC wins a simulated round more often over many seeded runs.
- Tournament: entry fee taken from the bag (and refused with too few pogs); staked pogs untouched after tournament results; prizes granted once on a win; a loser can re-enter and a winner cannot.
- Save round trip: save mid-tournament, load, the same round and opponent; an old save without `tournament` loads; a corrupt `tournament` entry fails the load.

Pass a seeded `RandomNumberGenerator` into anything random. Tests run synchronously.

## Done when
`tests/run.sh` is green, the existing `tests/test_state*.gd` still pass, and the PR explains the entry fee, the fee-taking rule and the prize ids. Open the PR; do not merge.
