# Task: feat/match-rules

**Branch:** `feat/match-rules` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3–§4, `scripts/core/`, this brief. Skip the rest of the repo.
**You own:** `scripts/rules/`, `data/opponents/`, `tests/test_rules*.gd`. Edit nothing else.

## Build
Fill in the stubs in `scripts/rules/match_rules.gd` and `scripts/rules/opponent_ai.gd`. Keep their signatures exactly.

### MatchRules
- `build_stack`: concatenate both stakes and shuffle them with the given `rng` (Fisher–Yates using `rng`, not `Array.shuffle()`, so results are seeded). Index 0 = top.
- `flip_probability`:
  ```
  skill         = aim_accuracy * power_accuracy
  slammer_bonus = slammer.bigat * tuning.bigat_strength - slammer.gilid * tuning.gilid_penalty
  top           = tuning.top_bonus * max(0, 1 - index_from_top / tuning.top_bonus_depth)
  p = clamp(tuning.base_p + skill * tuning.skill_weight + slammer_bonus + surface_bonus + top, tuning.min_p, tuning.max_p)
  ```
- `resolve_slam` (for `state.turn`, using `state.slammer_for(state.turn)` and `state.surface_bonus`):
  - Roll every pog against its `flip_probability`.
  - Not flipped → `FACE_DOWN`. Flipped → `FACE_UP`, `EDGE` or `KNOCKED_AWAY`. Which one is cosmetic, so a local weighted pick is fine (e.g. 70/10/20).
  - Remove the won pogs from `state.stack`, keeping the order of the rest. Append them to `player_won` or `opponent_won`.
  - `slam_count += 1`, then pass the turn.
  - Fill every `SlamOutcome` field. `stack_before` is a copy taken before any change.
- `bato_bato_pik`: bato beats gunting, gunting beats papel, papel beats bato.

### OpponentAI
- `accepts_stake`: true when `min_stake <= n <= max_stake`.
- `pick_stake_pogs`: n generated commons with unique ids and varied colours (prototype only).
- `make_attempt`: aim and power are each `clamp(rng.randfn(accuracy_mean, accuracy_spread), 0, 1)`.
- `pick_hand`: uniform random.

### Data
Create 4 `OpponentTemplate` resources in `data/opponents/` (`newbie.tres`, `steady.tres`, `risky.tres`, `sharp.tres`), each with an embedded `SlammerData`. Starting values (mean / spread / stake range):

| Template | Mean | Spread | Stake |
|---|---|---|---|
| newbie | 0.35 | 0.20 | 1–3 |
| steady | 0.55 | 0.15 | 2–5 |
| risky | 0.50 | 0.30 | 4–8 |
| sharp | 0.75 | 0.10 | 3–6 |

## Tests (`tests/test_rules.gd`, plus `tests/test_rules_balance.gd`)
- `flip_probability`: clamped to `min_p..max_p`; rises with skill; the top bonus fades with depth; bigat raises it and gilid lowers it.
- `resolve_slam`: pogs are conserved (stack + both won piles = 2n); the turn alternates; `landings.size() == stack_before.size()`; `won` equals the non-`FACE_DOWN` pogs; the same seed gives the same result.
- All 9 bato-bato-pik pairs; the `accepts_stake` bounds; the `make_attempt` mean over 2000 samples is within 0.05 of `accuracy_mean` (before clamping effects, so use a mid-range template).
- **Balance report** (`test_rules_balance.gd`): simulate 500 full matches, n = 5, of a "practiced player" (accuracy 0.70, spread 0.10, neutral slammer) vs `steady`, with seeded RNG. Print the median slams per match and the player's win rate (most pogs at the end). Assert loosely: median slams 3–10, win rate 0.5–0.95. This report is the tuning tool for the prototype gate (GDD §10: 4–8 slams, ~70% wins).

Tests run synchronously. No `await`.

## Done when
`tests/run.sh` is green locally, the PR is open with the balance report numbers pasted in the description, and CI is green.
