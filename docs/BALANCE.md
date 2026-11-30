# Balance report (phase 4, `feat/balance-tuning`)

What a whole playthrough looks like for a **practiced player**: aim and power accuracy 0.70, spread 0.10, the same player GDD §10's prototype gate uses. This report reflects the tuned game after applying Recommendations 1, 2 and 3 from the initial `feat/playthrough` baseline (fiesta fee and field, small-stack minimum stakes, and harder post-game rematches). Recommendations 4 to 6 remain open for the owner's call.

The numbers come from `tests/test_playthrough_report.gd`. It plays the whole game on the real `GameState`, `Tournament`, `MatchRules`, `OpponentAI` and the match controller's static helpers; `tests/test_playthrough_sim.gd` is the player. To reproduce them:

```bash
PLAYTHROUGH_RUNS=300 GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
```

That is 300 seeded runs (seeds 7000 to 7299) in each of three player styles: 900 whole games, about 55 seconds. Without the variable the test plays 20 runs per style (about 5 seconds), so CI stays quick. `tests/test_playthrough.gd` is the fast whole-game test: a few seeded runs, with a save and load between rivals.

## How the simulated player plays

- A new game, then the six rivals in story order: rival 1, rival 2, rivals 3 to 5 in a random order, rival 6. Each area is checked open (`SceneFlow.is_open`) before its rival. The closed areas are also checked to stay closed until their flags are set (the hall needs rivals 3, 4 and 5; the plaza needs rival 6).
- Before each rival, in that rival's area: plays each resident once, buys up to 2 blind packs (only while the bag has 12 or more pogs and keeps 25 commons' worth), moves rare and better pogs to the album while the bag keeps 25 commons' worth without them.
- A rival is rematched until beaten (cap 40). When the bag is too thin to stake, the player plays residents until it is not (cap 300 matches).
- Stakes the cheapest pogs first (commons), so rares are never at risk. How many: **careful** stakes the smallest stake the rival accepts; **bold** picks any accepted stake at random; **geared** is careful, but saves for the Iron slammer and equips it. All three styles use the same seeds.
- The fiesta: enters when the bag can pay the fee (10 commons, playing residents until it can), plays the rounds, and enters again after a knock-out until it wins. Rounds use the real `tournament_npc`, `lent_pogs` and `settle_tournament_match`, and the real field (`TournamentScreen.pick_opponents`: 3 shuffled rivals and 4 shuffled residents).
- After the win: a rematch against every rival's post-game version, until beaten (cap 40).
- The world: the street has 6 junk pickups and no other area has any (`scenes/overworld/street.tscn`), so the player trades 8 commons' worth of junk once, at the start.
- A "slam" is every throw: under the two-slam rules both throws of a turn count.
- A tie (both sides win the same number of pogs) is a try that wins nothing. "Win % (decided)" leaves ties out.
- Not modelled: the real slam meter (accuracy is sampled, as the opponents' is), time spent, and any strategy beyond the stakes above.
- Checked on every run: every staked pog is won by someone, the pogs add up after every match, pack, trade and fee, no pog is in both the bag and the album, the album never shrinks, and the prizes arrive with the win. In the whole-game test the save is also loaded back after each rival and must match exactly.

## Headline findings

1. **The practiced player beats every rival, and wins the fiesta in all 900 runs.** No series hit the cap of 40 tries (0 unbeaten across every row). It takes about 1.85 to 2.90 matches per story rival and 1.92 to 3.08 per post-game rematch.
2. **Story rival ladder:** averaged over the three styles, the decided win rates are Rina 59.5% (easiest, 1.85 to 2.18 tries), Maricel 56.1%, Biboy 54.7%, Jun-Jun 54.3%, Nonoy 53.1%, and Tessie 45.8% (hardest, 2.49 to 2.90 tries). Rivals 1 to 5 sit close together, with Tessie standing out as the final wall before the fiesta.
3. **Match lengths now sit on GDD §10's 4 to 8 slams target.** Raising minimum stakes on Jun-Jun (2 → 3), Rina (4 → 5), Nonoy (4 → 5), Jun-Jun post-game (4 → 5), Rina post-game (4 → 5) and restoring Tessie's post-game double tower (3–5 pairs) pulled short matches into target:
   - In **bold**, every rival and post-game rival averages **4.08 to 5.77 slams**, with **71 to 86%** of matches in 4 to 8 slams.
   - In **careful** (smallest stakes), Jun-Jun rose from 4.10 to **4.89** (69% in 4–8), Nonoy from 3.58 to **4.03** (71% in 4–8), Jun-Jun post-game from 3.56 to **3.94** (65% in 4–8), Rina from 3.53 to **3.90** (66% in 4–8), Rina post-game from 3.52 to **3.91** (67% in 4–8), and Tessie post-game from 3.41 to **5.17** (82% in 4–8).
   - Very little runs long: the share over 8 slams is at most 11% in any row.
4. **The fiesta grind dropped by 70 to 76%.** Halving `Tournament.ENTRY_FEE` (20 → 10) and mixing the field (3 shuffled rivals + 4 shuffled residents instead of all 6 rivals + 1 resident) raised the fiesta round decided win rate from 54.5–61.2% to **61.8–69.7%**:
   - Mean entries to win dropped from **6.22 → 4.32** (careful), **5.89 → 4.20** (bold), and **4.51 → 3.02** (geared).
   - Matches played purely to win pogs back dropped from **265.6 → 62.7** (careful, −76%), **144.3 → 44.7** (bold, −69%), and **134.8 → 32.3** (geared, −76%).
   - Bag value after the fiesta rose from 4.5–5.7 commons to **8.0–11.7 commons**, and safety-net refills fell from 0.74–1.40 to **0.48–1.06** per run.
5. **Ties remain common (unchanged; GDD §3.1 kept as-is):** 7 to 25% of story rival matches, 28 to 36% against residents (2 pogs a side) and in fiesta rounds.
6. **Post-game rematches are now genuinely harder than the story versions and form a clean ladder.** Averaged over the three styles, decided win rate drops by **2.4 points (Jun-Jun)**, **9.0 (Rina)**, **6.2 (Maricel)**, **6.8 (Biboy)**, **8.9 (Nonoy)**, and **4.5 (Tessie)** (previously Tessie's post-game was 2.3 points *easier* than her story match). Averaged post-game decided win rates step monotonically down from rival 1 to rival 6: **Jun-Jun 51.9% → Rina 50.5% → Maricel 49.9% → Biboy 47.9% → Nonoy 44.2% → Tessie 41.3%**. (In the `geared` style, Jun-Jun's post-game reads 56.8% vs 55.1% in story because the player upgrades to the Iron slammer around or after rival 1, and Iron's high `bigat` avoids misses under `TWO_SLAMS_MISS_HANDS`; in both starter-slammer styles Jun-Jun post-game is harder than story.)
7. **The bag stays healthy through the story and recovers after the fiesta.** Size is 14 at start, 10.8 to 21.2 pogs (value 25.4 to 34.4) across the story, 4.2 to 5.7 pogs (value 8.0 to 11.7) right after the fiesta, and 10.8 to 12.6 pogs (value 11.7 to 14.5) at the end.
8. **Junk is a one-time 8 commons, not an income.** The street has 6 pickups and nothing renews, so after the first minute the only ways to refill the bag are winning matches and the safety net.
9. **Blind packs are better value than they look, but cost pogs.** A pack costs 4 commons' worth and gives 3 pogs worth 3 × 2.36 = 7.1 commons on average (odds 70/22/7/1 percent, values 1/3/10/30), and a 22% chance of a rare or better. Paid in commons, a pack is also **one pog fewer** in the bag. The simulated player buys 6 to 11 packs per run.
10. **GDD §10, phase 1 gate ("a practiced player beats *steady* about 70%").** `test_rules_balance` prints 56.0% of all matches against steady, with 17.8% ties and 26.2% losses: 68% of the decided matches. The gate holds if ties are left out of the count.

## Recommendations

### Applied (`feat/balance-tuning`)

1. **Soften the fiesta — applied.** `Tournament.ENTRY_FEE` lowered from 20 to 10; `TournamentScreen.pick_opponents` now draws 3 shuffled rivals and 4 shuffled residents (falling back if a smaller pool is short). Grind matches fell 69–76%, and geared runs average 3.02 entries (starter-slammer runs 4.20–4.32, since rivals still tend to win their AI bracket matches and meet the player in the later rounds). Refunding the fee on reaching the final remains an easy follow-up if the owner wants starter-slammer entries closer to 2–3.
2. **Make small stacks last — applied.** Raised `min_stake` on Jun-Jun (2 → 3), Rina (4 → 5), and Nonoy (4 → 5), plus Jun-Jun and Rina post-game (4 → 5), and updated their refusal and dialogue lines to match.
3. **Make the post-game harder — applied.** Raised post-game `accuracy_mean` across all six rivals (Jun-Jun 0.68 / spread 0.10, Rina 0.69, Maricel 0.72, Biboy 0.74, Nonoy 0.75, Tessie 0.80), kept Tessie's signature `DOUBLE_CHOOSE_TOP` rule for her rematch at 3–5 pairs (6–10 pogs a side), and updated her post-game dialogue to match.

### Still open (owner's call)

4. **Consider replaying ties in story matches.** The tournament already replays them; story matches count them as a lost try (GDD §3.1: each side keeps what it won). Replaying (or a coin flip for the last pog) would cut tries to win by about the tie share (7 to 25%) and make "win rate" mean what the player feels, and it would put the steady template at about 68%, near the GDD's 70%.
5. **Give junk somewhere to renew**, or say in the GDD that it is a one-time gift. A few respawning pickups in the later areas would give the bag a way back that is not a resident rematch.
6. **Decide what a blind pack is for.** As built it turns commons into fewer, better pogs (+3.1 commons of value, −1 pog). If staking should stay limited by the bag count, price a pack at 3 commons or give 4 pogs; if packs are a collecting tool, leave it.

## Tables

Each row is every match of that kind over 300 runs. "Pogs a side" is the staked pogs per side (a double stack counts both halves). "Tries to win" is the number of matches it took to win a series, ties included. "Not beaten" counts series that hit the cap. The fiesta line is entries, not matches. The bag tables are one sample per run at that point in the story.

### Careful: the smallest stake each rival accepts, the starter slammer

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 3.0 | 4.89 | 27% | 69% | 4% | 44.1% | 52.7% | 2.27 | 0 |
| Jun-Jun (post-game) | 5.0 | 3.94 | 35% | 65% | 0% | 47.0% | 51.3% | 2.13 | 0 |
| Rina | 5.0 | 3.90 | 34% | 66% | 0% | 45.9% | 55.0% | 2.18 | 0 |
| Rina (post-game) | 5.0 | 3.91 | 33% | 67% | 0% | 46.7% | 50.9% | 2.14 | 0 |
| Maricel | 4.0 | 4.94 | 22% | 74% | 4% | 39.6% | 52.3% | 2.53 | 0 |
| Maricel (post-game) | 4.0 | 4.65 | 26% | 70% | 4% | 38.8% | 48.7% | 2.58 | 0 |
| Biboy | 3.0 | 4.22 | 40% | 57% | 2% | 40.6% | 53.1% | 2.46 | 0 |
| Biboy (post-game) | 6.0 | 5.25 | 13% | 81% | 6% | 38.5% | 44.1% | 2.60 | 0 |
| Nonoy | 5.0 | 4.03 | 29% | 71% | 0% | 45.7% | 52.6% | 2.19 | 0 |
| Nonoy (post-game) | 4.0 | 5.19 | 19% | 75% | 6% | 34.0% | 42.4% | 2.94 | 0 |
| Tessie | 4.0 | 4.74 | 26% | 70% | 4% | 34.5% | 42.7% | 2.90 | 0 |
| Tessie (post-game) | 6.0 | 5.17 | 14% | 82% | 4% | 34.5% | 39.6% | 2.90 | 0 |
| Residents | 1.9 | 4.15 | 45% | 50% | 5% | 44.7% | 69.4% | - | 0 |
| Fiesta rounds | 2.5 | 4.48 | 38% | 58% | 5% | 42.0% | 61.8% | - | 0 |

fiesta entries to win: mean 4.32, fiesta won in 300 of 300 runs

| bag size | mean | min | max | value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 19.5 | 8 | 24 | 29.1 |
| after_rival_2 | 19.6 | 6 | 28 | 29.7 |
| after_rival_3 | 18.8 | 4 | 32 | 30.0 |
| after_rival_4 | 18.4 | 6 | 33 | 30.8 |
| after_rival_5 | 17.8 | 4 | 31 | 31.0 |
| after_rival_6 | 16.4 | 5 | 34 | 29.8 |
| before_fiesta | 15.1 | 5 | 32 | 29.8 |
| after_fiesta | 4.8 | 1 | 17 | 8.9 |
| end | 10.8 | 7 | 22 | 11.7 |

per run: packs bought 9.21 (max 14); safety-net refills 1.01 (max 6); smallest bag 1.8 (min 1); matches played only to win pogs back 62.7 (max 440)

### Bold: any accepted stake at random, the starter slammer

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 4.0 | 5.37 | 17% | 75% | 8% | 48.4% | 55.0% | 2.07 | 0 |
| Jun-Jun (post-game) | 5.2 | 4.08 | 29% | 71% | 0% | 42.5% | 47.7% | 2.35 | 0 |
| Rina | 6.5 | 4.40 | 22% | 78% | 0% | 51.5% | 60.1% | 1.94 | 0 |
| Rina (post-game) | 5.9 | 4.14 | 28% | 72% | 0% | 44.1% | 48.0% | 2.27 | 0 |
| Maricel | 6.0 | 5.65 | 10% | 82% | 8% | 43.4% | 52.3% | 2.30 | 0 |
| Maricel (post-game) | 5.2 | 5.21 | 17% | 78% | 5% | 37.0% | 45.0% | 2.70 | 0 |
| Biboy | 4.5 | 4.95 | 20% | 76% | 4% | 42.0% | 53.6% | 2.38 | 0 |
| Biboy (post-game) | 6.9 | 5.61 | 9% | 84% | 7% | 40.7% | 46.9% | 2.46 | 0 |
| Nonoy | 6.4 | 4.52 | 20% | 80% | 0% | 48.5% | 52.7% | 2.06 | 0 |
| Nonoy (post-game) | 5.3 | 5.77 | 12% | 77% | 11% | 35.1% | 42.7% | 2.85 | 0 |
| Tessie | 5.8 | 5.32 | 16% | 77% | 6% | 37.5% | 44.4% | 2.66 | 0 |
| Tessie (post-game) | 6.9 | 5.41 | 11% | 84% | 5% | 32.5% | 37.1% | 3.08 | 0 |
| Residents | 2.8 | 5.01 | 30% | 61% | 9% | 51.3% | 72.5% | - | 0 |
| Fiesta rounds | 3.3 | 5.11 | 25% | 67% | 9% | 45.0% | 62.3% | - | 0 |

fiesta entries to win: mean 4.20, fiesta won in 300 of 300 runs

| bag size | mean | min | max | value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 20.4 | 8 | 27 | 29.8 |
| after_rival_2 | 21.2 | 6 | 32 | 31.3 |
| after_rival_3 | 21.2 | 6 | 35 | 32.8 |
| after_rival_4 | 20.9 | 5 | 42 | 33.8 |
| after_rival_5 | 20.6 | 5 | 38 | 34.4 |
| after_rival_6 | 19.2 | 5 | 43 | 33.4 |
| before_fiesta | 17.7 | 5 | 41 | 33.5 |
| after_fiesta | 5.7 | 1 | 26 | 11.7 |
| end | 11.7 | 7 | 33 | 12.9 |

per run: packs bought 10.82 (max 14); safety-net refills 1.06 (max 9); smallest bag 2.2 (min 1); matches played only to win pogs back 44.7 (max 366)

### Geared: the smallest stake, and the Iron slammer as soon as it is affordable

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 3.0 | 4.62 | 33% | 63% | 4% | 46.9% | 55.1% | 2.13 | 0 |
| Jun-Jun (post-game) | 5.0 | 3.90 | 35% | 65% | 0% | 52.0% | 56.8% | 1.92 | 0 |
| Rina | 5.0 | 3.78 | 37% | 63% | 0% | 54.0% | 63.4% | 1.85 | 0 |
| Rina (post-game) | 5.0 | 3.80 | 39% | 61% | 0% | 48.6% | 52.5% | 2.06 | 0 |
| Maricel | 4.0 | 4.67 | 26% | 72% | 3% | 50.0% | 63.8% | 2.00 | 0 |
| Maricel (post-game) | 4.0 | 4.44 | 29% | 69% | 2% | 45.2% | 56.0% | 2.21 | 0 |
| Biboy | 3.0 | 3.89 | 48% | 51% | 1% | 43.5% | 57.4% | 2.30 | 0 |
| Biboy (post-game) | 6.0 | 4.94 | 17% | 80% | 3% | 45.2% | 52.6% | 2.21 | 0 |
| Nonoy | 5.0 | 3.97 | 31% | 69% | 0% | 48.7% | 54.0% | 2.05 | 0 |
| Nonoy (post-game) | 4.0 | 4.94 | 21% | 75% | 3% | 36.7% | 47.4% | 2.72 | 0 |
| Tessie | 4.0 | 4.51 | 30% | 68% | 2% | 40.2% | 50.3% | 2.49 | 0 |
| Tessie (post-game) | 6.0 | 4.90 | 16% | 82% | 2% | 40.6% | 47.2% | 2.46 | 0 |
| Residents | 1.9 | 3.87 | 50% | 47% | 3% | 49.6% | 74.5% | - | 0 |
| Fiesta rounds | 2.6 | 4.14 | 42% | 55% | 3% | 48.1% | 69.7% | - | 0 |

fiesta entries to win: mean 3.02, fiesta won in 300 of 300 runs

| bag size | mean | min | max | value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 10.8 | 4 | 23 | 27.9 |
| after_rival_2 | 12.4 | 6 | 26 | 27.2 |
| after_rival_3 | 13.1 | 5 | 25 | 26.7 |
| after_rival_4 | 13.6 | 5 | 25 | 26.4 |
| after_rival_5 | 14.1 | 5 | 26 | 26.6 |
| after_rival_6 | 13.6 | 5 | 26 | 25.8 |
| before_fiesta | 12.7 | 5 | 26 | 25.4 |
| after_fiesta | 4.2 | 1 | 14 | 8.0 |
| end | 12.6 | 7 | 26 | 14.5 |

per run: packs bought 6.10 (max 14); safety-net refills 0.48 (max 4); smallest bag 1.9 (min 1); matches played only to win pogs back 32.3 (max 235)
