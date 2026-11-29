# Task: feat/slice-logic (phase 2)

**Branch:** `feat/slice-logic` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3–§6, `scripts/core/`, `scripts/state/game_state.gd`, `scripts/rules/`, this brief.
**You own:** `scripts/state/`, `scripts/rules/`, `data/opponents/`, `tests/test_state*.gd`, `tests/test_rules*.gd`.

## Build

### 1. `GameState` (fill in the stub in `scripts/state/game_state.gd`)
Keep every signature and doc comment. Emit `changed` after every mutation.

Economy numbers for the slice (constants grouped at the top of the file):

| Thing | Value |
|---|---|
| Pog value, in commons | common 1, uncommon 3, rare 10, legendary 30 |
| `new_game` | 10 commons, 3 uncommons, 1 rare in the bag; starter slammer "Lumang pamato" (bigat 0.5 / gilid 0.5), equipped |
| Blind pack | 3 pogs for 4. Odds: common 70%, uncommon 22%, rare 7%, legendary 1% |
| Slammer stock | "Bakal" 0.85 / 0.15 for 12; "Goma" 0.2 / 0.8 for 10; "Tingga" 0.7 / 0.5 for 20 |
| Junk trade (commons per item) | bote 2, dyaryo 1, tansan 1 |
| Safety net | if the bag is empty after a match: 5 commons |

- **Paying:** remove pogs from the **bag only**, lowest value first, until the paid value ≥ the price. No change is given. If `bag_value()` < price, buy nothing.
- **Pog catalogue:** add `scripts/state/pog_catalogue.gd` with ~16 designs (id, name, rarity, colour), all original Filipino-life themes: jeepney, sorbetes cart, parol, sampaguita, tsinelas, carabao, banca, halo-halo, sipa, kalesa, bahay kubo, tricycle, sari-sari, and so on. Mostly commons, a few uncommons, 2 rares, 1 legendary. Blind packs and generated stakes draw from it. Pogs are instances: two copies of a design are two `PogData`s with the same `id`.
- **`reputation_title`:** 0 rivals beaten → "Baguhan", 1–2 → "Kilala sa kanto", 3–5 → "Sikat sa purok", 6 → "Alamat ng barangay". Count `beat_rival_<n>` flags.
- **`opponent_stake`:** the NPC's held pogs (`npc_pogs[npc.id]`) first, then catalogue commons, n in total.
- **`apply_match_result`:**
  - `state.player_won` → bag.
  - Pogs the NPC won that are **rare or better and came from the player** → `npc_pogs[npc.id]`.
  - Held pogs the player won back leave `npc_pogs`.
  - A rival win (player won more) sets `beat_<npc.id>`.
  - Then run the safety net.
  - Return the line to show, or "".
  - The staked pogs were already removed from the bag by the caller.
- **Save:** JSON at `SAVE_PATH` with `"version": 1`, using `PogData.to_dict()` / `SlammerData.to_dict()`. `load_game` restores everything; a missing or broken file returns false and leaves the state untouched. Keep the equipped slammer as an index into `slammers`.

### 2. House rule `TWO_SLAMS` (`scripts/rules/match_rules.gd`)
In `resolve_slam`, increment `state.slams_this_turn`. Pass the turn and reset it to 0 only when it reaches the slams per turn: 2 for `TWO_SLAMS`, 1 otherwise. Keep everything else the same.

## Tests (`tests/test_state.gd`; add house-rule cases to `tests/test_rules.gd`)
- `new_game` contents.
- Pay lowest first; can't afford → no change.
- Blind pack: 3 pogs and the price paid.
- Slammer buy and equip.
- Junk trade values, and junk cleared after a trade.
- `apply_match_result`: rares kept by the NPC, held pogs staked again then won back, rival flag set, safety net.
- Save → load round trip of every field (use a temp path; restore the state afterwards).
- Broken JSON → false.
- `TWO_SLAMS` alternates every 2 slams; `NONE` alternates every slam.
- The `GameState` autoload node exists during tests. Reset it with `new_game` at the start of each test.

Tests run synchronously. No `await`.

## Done when
`tests/run.sh` is green, the PR is open (note any "Contract change needed"), and CI is green.
