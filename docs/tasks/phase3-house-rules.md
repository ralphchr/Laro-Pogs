# Task: feat/house-rules (phase 3, wave 1)

**Branch:** `feat/house-rules` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3, §4, `docs/PHASE3.md` ("Design assumptions"), `scripts/core/` (`match_enums.gd`, `match_state.gd`, `npc_data.gd`, `opponent_template.gd`), `scripts/rules/`, `scripts/match/match_controller.gd`, `scripts/ui/stake_picker.gd`, `scripts/state/game_state.gd` (`opponent_stake`, `apply_match_result`), `tests/test_rules*.gd`, this brief.
**You own:** `scripts/rules/`, `scripts/match/`, `scenes/match/`, `scripts/ui/`, `scenes/ui/`, `tests/test_rules*.gd`, `tests/test_match*.gd`, `tests/test_ui*.gd`. Do **not** edit `scripts/core/` (the three enum values already exist), `scripts/state/` (ask for a contract change in the PR if you need one) or the areas and tournament files.

## Build
`MatchEnums.HouseRule` now has `MISS_HANDS_STACK`, `DOUBLE_STACK` and `CHOOSE_TOP` besides `NONE` and `TWO_SLAMS`. Make each one work in a match, the way `TWO_SLAMS` already does: **rules decide outcomes, animations only show them**.

1. **`MISS_HANDS_STACK`:** a slam that wins no pog (`outcome.won` is empty) gives every pog still in the stack to the **other** side, and the match is over. Put the rule in `MatchRules` (a small table or function, like `_SLAMS_PER_TURN`), not in the controller.
2. **`DOUBLE_STACK`:** each side stakes **twice** the chosen n. The stake picker's n counts pairs; the player needs `2 * n` pogs in the bag. The opponent's stake is `2 * n` too (`GameState.opponent_stake` takes the doubled number; do not change it). `can_stake` and the "You need at least N pogs" text must use the doubled numbers. Show the doubled stake in the pre-match text and the picker title.
3. **`CHOOSE_TOP`:** after the player confirms the stake, let them **order** the staked pogs: pick which ones go on top (index 0 = top, everywhere). Add a small themed step (reuse the street theme, `match_theme.tres`, and the stake picker's row look) with "move up / move down" or "put on top" buttons, fully usable with keyboard and controller. `MatchRules.build_stack` takes the player's chosen order instead of shuffling their half. The opponent's pogs stay as built.
4. **Match text:** add the three rules to the controller's house rule text (`"missed slam hands over the stack (talo ang mintis)"` and so on, in the same style). Every `HouseRule` value must have text, with a test that proves it.
5. **Opponent AI:** it needs no new behaviour. It makes the same attempts under every rule.

Keep every number in `MatchTuning`. Pacing constants may stay local.

## Tests
- `tests/test_rules.gd`: a miss under `MISS_HANDS_STACK` ends the match and gives the stack to the other side, from both sides' point of view; a hit does not. `DOUBLE_STACK` doubles both stakes. A built stack with `CHOOSE_TOP` has the chosen pogs on top, in that order.
- `tests/test_match.gd`: `can_stake` and the pre-match text for `DOUBLE_STACK`; a rule text exists for every `HouseRule` value.
- `tests/test_ui.gd`: the ordering step keeps the picked set, moves pogs up and down, and confirms.
- A seeded simulated match under each new rule finishes and the pogs add up (nothing created or lost).
- Balance: run the balance sim (see `tests/test_rules_balance.gd`, and the `balance-sim-win-rate` skill) for each new rule against each template. The new rules must not make a match endless or end in a few slams. Report the numbers (slams per match, win rate, tie rate) in the PR. Do not retune `MatchTuning` without saying so in the PR.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: a temporary driver plays one match under each new rule against a stand-in `NpcData` with that rule. Look at the pre-match text, the ordering step, and the end of a match under `MISS_HANDS_STACK`. Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the three rules are checked on screen, balance numbers are in the PR, and CI is green. Open the PR; do not merge.
