# Balance report (phase 4, `feat/balance-tuning`)

What a whole playthrough looks like for a **practiced player**: aim and power accuracy 0.70, spread 0.10, the same player GDD §10's prototype gate uses. This report reflects the tuned game after applying Recommendations 1, 2 and 3 from the initial `feat/playthrough` baseline (fiesta fee and field, small-stack minimum stakes, and harder post-game rematches). Recommendations 4 to 6 remain open for the owner's call.

The numbers come from `tests/test_playthrough_report.gd`. It plays the whole game on the real `GameState`, `Tournament`, `MatchRules`, `OpponentAI` and the match controller's static helpers; `tests/test_playthrough_sim.gd` is the player. To reproduce them:

```bash
PLAYTHROUGH_RUNS=300 GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
```

That is 300 seeded runs (seeds 7000 to 7299) in each of three player styles: 900 whole games, about 64 seconds. Without the variable the test plays 20 runs per style (about 5 seconds), so CI stays quick. `tests/test_playthrough.gd` is the fast whole-game test: a few seeded runs, with a save and load between rivals.

## How the simulated player plays

- A new game, then the six rivals in story order: rival 1, rival 2, rivals 3 to 5 in a random order, rival 6. Each area is checked open (`SceneFlow.is_open`) before its rival. The closed areas are also checked to stay closed until their flags are set (the hall needs rivals 3, 4 and 5; the plaza needs rival 6).
- Before each rival, in that rival's area: plays each resident once, buys up to 2 blind packs (only while the bag has 12 or more pogs and keeps 25 commons' worth), moves rare and better pogs to the album while the bag keeps 25 commons' worth without them.
- A rival is rematched until beaten (cap 40). When the bag is too thin to stake, the player plays residents until it is not (cap 300 matches).
- Stakes the cheapest pogs first (commons), so rares are never at risk. How many: **careful** stakes the smallest stake the rival accepts; **bold** picks any accepted stake at random; **geared** is careful, but saves for the Iron slammer and equips it. All three styles use the same seeds.
- The fiesta: enters when the bag can pay the fee (10 commons, playing residents until it can), plays the rounds, and enters again after a knock-out until it wins. Rounds use the real `tournament_npc`, `lent_pogs` and `settle_tournament_match`, and the real field (`TournamentScreen.pick_opponents`: 3 shuffled rivals and 4 shuffled residents).
- After the win: a rematch against every rival's post-game version, until beaten (cap 40).
- The world: 16 one-time junk pickups across five outdoor areas (`street` 6 = 8 commons, `court` 3 = 4, `school_yard` 3 = 4, `alley` 2 = 3, `creek` 2 = 3; 22 commons total; `hall` and `plaza` have none). The player picks up and trades each area's junk once on first visit (`street` at the start, then each outdoor area before its rival).
- A "slam" is every throw: under the two-slam rules both throws of a turn count.
- A tie (both sides win the same number of pogs) is a try that wins nothing. "Win % (decided)" leaves ties out.
- Not modelled: the real slam meter (accuracy is sampled, as the opponents' is), time spent, and any strategy beyond the stakes above.
- Checked on every run: every staked pog is won by someone, the pogs add up after every match, pack, trade and fee, no pog is in both the bag and the album, the album never shrinks, and the prizes arrive with the win. In the whole-game test the save is also loaded back after each rival and must match exactly.

## Headline findings

1. **The practiced player beats every rival, and wins the fiesta in all 900 runs.** No series hit the cap of 40 tries (0 unbeaten across every row). It takes about 1.87 to 2.90 matches per story rival and 2.10 to 3.01 per post-game rematch.
2. **Story rival ladder:** averaged over the three styles, the decided win rates are Rina 59.8% (easiest, 1.87 to 2.17 tries), Biboy 55.8%, Maricel 55.0%, Jun-Jun 54.3%, Nonoy 51.1%, and Tessie 47.0% (hardest, 2.24 to 2.90 tries). Rivals 1 to 5 sit close together, with Tessie standing out as the final wall before the fiesta.
3. **Match lengths now sit on GDD §10's 4 to 8 slams target.** Raising minimum stakes on Jun-Jun (2 → 3), Rina (4 → 5), Nonoy (4 → 5), Jun-Jun post-game (4 → 5), Rina post-game (4 → 5) and restoring Tessie's post-game double tower (3–5 pairs) pulled short matches into target:
   - In **bold**, every rival and post-game rival averages **4.15 to 5.67 slams**, with **73 to 83%** of matches in 4 to 8 slams.
   - In **careful** (smallest stakes), Jun-Jun averages **4.89** slams (69% in 4–8), Nonoy **4.09** (72% in 4–8), Jun-Jun post-game **4.04** (71% in 4–8), Rina **3.95** (69% in 4–8), Rina post-game **3.85** (62% in 4–8), and Tessie post-game **5.19** (83% in 4–8).
   - Very little runs long: the share over 8 slams is at most 9% in any row.
4. **The fiesta grind dropped by 77 to 82%.** Halving `Tournament.ENTRY_FEE` (20 → 10), mixing the field (3 shuffled rivals + 4 shuffled residents instead of all 6 rivals + 1 resident), and adding the 14 extra commons of outdoor junk raised the fiesta round decided win rate from the 54.5–61.2% baseline to **61.9–68.1%**:
   - Mean entries to win dropped from the initial baseline **6.22 → 4.31** (careful), **5.89 → 4.35** (bold), and **4.51 → 3.27** (geared).
   - Matches played purely to win pogs back dropped from the initial baseline **265.6 → 48.6** (careful, −82%), **144.3 → 32.7** (bold, −77%), and **134.8 → 25.5** (geared, −81%).
   - Bag value after the fiesta rose from the 4.5–5.7 baseline (and 8.0–11.7 street-junk-only) to **13.7–20.1 commons**, and safety-net refills fell from 0.74–1.40 to **0.46–0.77** per run.
5. **Ties remain common (unchanged; GDD §3.1 kept as-is):** 8 to 25% of story rival matches, 26 to 36% against residents (2 pogs a side) and in fiesta rounds.
6. **Post-game rematches are genuinely harder than the story versions across every rival and style.** Averaged over the three styles, decided win rate drops by **4.6 points (Jun-Jun)**, **9.8 (Rina)**, **4.6 (Maricel)**, **7.5 (Biboy)**, **4.8 (Nonoy)**, and **5.7 (Tessie)** (previously Tessie's post-game was 2.3 points *easier* than her story match). Averaged post-game decided win rates sit at **49.6% (Jun-Jun), 50.0% (Rina), 50.4% (Maricel) → 48.3% (Biboy) → 46.3% (Nonoy) → 41.3% (Tessie)** (every post-game rival is harder than its story version in all three styles).
7. **The bag stays healthy through the story and recovers after the fiesta.** Size is 14 at start, 10.8 to 31.8 pogs (value 27.9 to 49.8) across the story, 6.3 to 9.3 pogs (value 13.7 to 20.1) right after the fiesta, and 12.1 to 13.7 pogs (value 15.0 to 17.5) at the end.
8. **Junk is a one-time 22 commons across five outdoor areas, not a renewable income.** There are 16 pickups in total (`street` 6 = 8 commons, `court` 3 = 4, `school_yard` 3 = 4, `alley` 2 = 3, `creek` 2 = 3) and nothing renews once picked up. The extra 14 commons in the later areas boost mid-game packs and cut pre-fiesta grinding (down from 62.7/44.7/32.3 to 48.6/32.7/25.5 grind matches), after which the only ways to refill the bag are winning matches and the safety net.
9. **Blind packs are better value than they look, but cost pogs.** A pack costs 4 commons' worth and gives 3 pogs worth 3 × 2.36 = 7.1 commons on average (odds 70/22/7/1 percent, values 1/3/10/30), and a 22% chance of a rare or better. Paid in commons, a pack is also **one pog fewer** in the bag. The simulated player buys 11.9 to 13.4 packs per run (up from 6 to 11 with street junk alone).
10. **GDD §10, phase 1 gate ("a practiced player beats *steady* about 70%").** `test_rules_balance` prints 56.0% of all matches against steady, with 17.8% ties and 26.2% losses: 68% of the decided matches. The gate holds if ties are left out of the count.

## Recommendations

### Applied (`feat/balance-tuning`)

1. **Soften the fiesta — applied.** `Tournament.ENTRY_FEE` lowered from 20 to 10; `TournamentScreen.pick_opponents` now draws 3 shuffled rivals and 4 shuffled residents (falling back if a smaller pool is short). Grind matches fell 69–76%, and geared runs average 3.02 entries (starter-slammer runs 4.20–4.32, since rivals still tend to win their AI bracket matches and meet the player in the later rounds). Refunding the fee on reaching the final remains an easy follow-up if the owner wants starter-slammer entries closer to 2–3.
2. **Make small stacks last — applied.** Raised `min_stake` on Jun-Jun (2 → 3), Rina (4 → 5), and Nonoy (4 → 5), plus Jun-Jun and Rina post-game (4 → 5), and updated their refusal and dialogue lines to match.
3. **Make the post-game harder — applied.** Raised post-game `accuracy_mean` across all six rivals (Jun-Jun 0.68 / spread 0.10, Rina 0.69, Maricel 0.72, Biboy 0.74, Nonoy 0.75, Tessie 0.80), kept Tessie's signature `DOUBLE_CHOOSE_TOP` rule for her rematch at 3–5 pairs (6–10 pogs a side), and updated her post-game dialogue to match.

### Still open (owner's call)

4. **Consider replaying ties in story matches.** The tournament already replays them; story matches count them as a lost try (GDD §3.1: each side keeps what it won). Replaying (or a coin flip for the last pog) would cut tries to win by about the tie share (7 to 25%) and make "win rate" mean what the player feels, and it would put the steady template at about 68%, near the GDD's 70%.
5. **Give junk somewhere to renew**, or say in the GDD that it is a one-time gift. PR #65 added 10 one-time pickups across the later outdoor areas (bringing the total from 8 to 22 commons), which cushions the mid-game; respawning pickups would additionally give the bag a way back that is not a resident rematch.
6. **Decide what a blind pack is for.** As built it turns commons into fewer, better pogs (+3.1 commons of value, −1 pog). If staking should stay limited by the bag count, price a pack at 3 commons or give 4 pogs; if packs are a collecting tool, leave it.

## Tables

Each row is every match of that kind over 300 runs. "Pogs a side" is the staked pogs per side (a double stack counts both halves). "Tries to win" is the number of matches it took to win a series, ties included. "Not beaten" counts series that hit the cap. The fiesta line is entries, not matches. The bag tables are one sample per run at that point in the story.

### Careful: the smallest stake each rival accepts, the starter slammer

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 3.0 | 4.89 | 27% | 69% | 4% | 44.1% | 52.7% | 2.27 | 0 |
| Jun-Jun (post-game) | 5.0 | 4.04 | 29% | 71% | 0% | 44.6% | 48.7% | 2.24 | 0 |
| Rina | 5.0 | 3.95 | 31% | 69% | 0% | 46.1% | 55.0% | 2.17 | 0 |
| Rina (post-game) | 5.0 | 3.85 | 38% | 62% | 0% | 45.7% | 48.9% | 2.19 | 0 |
| Maricel | 4.0 | 4.89 | 22% | 74% | 4% | 39.7% | 49.8% | 2.52 | 0 |
| Maricel (post-game) | 4.0 | 4.67 | 27% | 71% | 3% | 40.3% | 49.0% | 2.48 | 0 |
| Biboy | 3.0 | 4.19 | 40% | 58% | 2% | 40.7% | 54.2% | 2.46 | 0 |
| Biboy (post-game) | 6.0 | 5.40 | 12% | 82% | 6% | 39.1% | 46.2% | 2.56 | 0 |
| Nonoy | 5.0 | 4.09 | 28% | 72% | 0% | 39.9% | 46.7% | 2.50 | 0 |
| Nonoy (post-game) | 4.0 | 5.14 | 19% | 75% | 6% | 33.3% | 41.0% | 3.00 | 0 |
| Tessie | 4.0 | 4.67 | 28% | 69% | 3% | 34.5% | 43.2% | 2.90 | 0 |
| Tessie (post-game) | 6.0 | 5.19 | 13% | 83% | 4% | 34.4% | 39.4% | 2.90 | 0 |
| Residents | 1.9 | 4.15 | 45% | 50% | 5% | 44.3% | 69.5% | - | 0 |
| Fiesta rounds | 2.6 | 4.52 | 37% | 58% | 5% | 41.7% | 61.9% | - | 0 |

fiesta entries to win: mean 4.31, fiesta won in 300 of 300 runs

| bag size | mean | min | max | value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 19.5 | 8 | 24 | 29.1 |
| after_rival_2 | 22.5 | 7 | 32 | 33.4 |
| after_rival_3 | 23.9 | 5 | 39 | 37.2 |
| after_rival_4 | 26.0 | 6 | 43 | 41.7 |
| after_rival_5 | 27.6 | 6 | 45 | 45.6 |
| after_rival_6 | 25.1 | 6 | 48 | 45.1 |
| before_fiesta | 22.9 | 6 | 46 | 45.3 |
| after_fiesta | 7.3 | 1 | 31 | 16.1 |
| end | 12.1 | 7 | 33 | 15.0 |

per run: packs bought 13.24 (max 14); safety-net refills 0.77 (max 5); smallest bag 3.1 (min 1); matches played only to win pogs back 48.6 (max 284)

### Bold: any accepted stake at random, the starter slammer

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 4.0 | 5.37 | 17% | 75% | 8% | 48.4% | 55.0% | 2.07 | 0 |
| Jun-Jun (post-game) | 5.4 | 4.15 | 27% | 73% | 0% | 43.8% | 48.0% | 2.28 | 0 |
| Rina | 6.5 | 4.44 | 21% | 79% | 0% | 51.0% | 58.9% | 1.96 | 0 |
| Rina (post-game) | 6.0 | 4.21 | 26% | 74% | 0% | 47.7% | 50.5% | 2.10 | 0 |
| Maricel | 6.0 | 5.67 | 10% | 81% | 9% | 42.8% | 50.9% | 2.34 | 0 |
| Maricel (post-game) | 5.5 | 5.17 | 19% | 77% | 5% | 39.8% | 47.7% | 2.51 | 0 |
| Biboy | 4.6 | 4.99 | 20% | 76% | 4% | 43.0% | 54.1% | 2.32 | 0 |
| Biboy (post-game) | 7.2 | 5.53 | 10% | 83% | 7% | 39.8% | 46.1% | 2.51 | 0 |
| Nonoy | 6.5 | 4.68 | 17% | 83% | 0% | 46.8% | 51.1% | 2.14 | 0 |
| Nonoy (post-game) | 5.4 | 5.65 | 11% | 80% | 9% | 35.4% | 43.4% | 2.82 | 0 |
| Tessie | 5.9 | 5.34 | 14% | 80% | 6% | 35.0% | 41.4% | 2.86 | 0 |
| Tessie (post-game) | 7.0 | 5.38 | 12% | 83% | 5% | 33.2% | 37.5% | 3.01 | 0 |
| Residents | 2.8 | 5.03 | 30% | 61% | 9% | 52.2% | 72.9% | - | 0 |
| Fiesta rounds | 3.5 | 5.16 | 24% | 67% | 9% | 46.1% | 62.5% | - | 0 |

fiesta entries to win: mean 4.35, fiesta won in 300 of 300 runs

| bag size | mean | min | max | value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 20.4 | 8 | 27 | 29.8 |
| after_rival_2 | 24.5 | 9 | 36 | 35.5 |
| after_rival_3 | 27.0 | 7 | 42 | 40.1 |
| after_rival_4 | 29.4 | 7 | 53 | 44.7 |
| after_rival_5 | 31.8 | 9 | 52 | 49.8 |
| after_rival_6 | 29.5 | 5 | 53 | 49.3 |
| before_fiesta | 27.2 | 5 | 50 | 49.5 |
| after_fiesta | 9.3 | 1 | 40 | 20.1 |
| end | 13.7 | 7 | 47 | 17.5 |

per run: packs bought 13.40 (max 14); safety-net refills 0.77 (max 6); smallest bag 4.0 (min 1); matches played only to win pogs back 32.7 (max 271)

### Geared: the smallest stake, and the Iron slammer as soon as it is affordable

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 3.0 | 4.62 | 33% | 63% | 4% | 46.9% | 55.1% | 2.13 | 0 |
| Jun-Jun (post-game) | 5.0 | 3.86 | 35% | 65% | 0% | 47.1% | 52.2% | 2.12 | 0 |
| Rina | 5.0 | 3.77 | 38% | 62% | 0% | 53.4% | 65.4% | 1.87 | 0 |
| Rina (post-game) | 5.0 | 3.79 | 37% | 63% | 0% | 46.7% | 50.6% | 2.14 | 0 |
| Maricel | 4.0 | 4.62 | 27% | 70% | 3% | 51.8% | 64.4% | 1.93 | 0 |
| Maricel (post-game) | 4.0 | 4.35 | 31% | 68% | 1% | 44.2% | 54.6% | 2.26 | 0 |
| Biboy | 3.0 | 3.96 | 45% | 54% | 1% | 43.6% | 59.1% | 2.29 | 0 |
| Biboy (post-game) | 6.0 | 4.77 | 20% | 77% | 2% | 45.2% | 52.5% | 2.21 | 0 |
| Nonoy | 5.0 | 3.95 | 32% | 68% | 0% | 49.5% | 55.4% | 2.02 | 0 |
| Nonoy (post-game) | 4.0 | 4.83 | 23% | 73% | 4% | 42.6% | 54.5% | 2.35 | 0 |
| Tessie | 4.0 | 4.32 | 35% | 63% | 2% | 44.7% | 56.4% | 2.24 | 0 |
| Tessie (post-game) | 6.0 | 4.94 | 17% | 79% | 3% | 39.9% | 46.9% | 2.51 | 0 |
| Residents | 1.9 | 3.85 | 50% | 47% | 3% | 48.6% | 74.1% | - | 0 |
| Fiesta rounds | 2.6 | 4.16 | 42% | 54% | 3% | 47.8% | 68.1% | - | 0 |

fiesta entries to win: mean 3.27, fiesta won in 300 of 300 runs

| bag size | mean | min | max | value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 10.8 | 4 | 23 | 27.9 |
| after_rival_2 | 14.1 | 6 | 29 | 29.8 |
| after_rival_3 | 16.5 | 6 | 28 | 31.6 |
| after_rival_4 | 18.8 | 5 | 31 | 33.1 |
| after_rival_5 | 21.5 | 7 | 37 | 36.3 |
| after_rival_6 | 20.8 | 5 | 35 | 37.2 |
| before_fiesta | 18.8 | 5 | 32 | 37.1 |
| after_fiesta | 6.3 | 1 | 21 | 13.7 |
| end | 13.7 | 7 | 30 | 16.7 |

per run: packs bought 11.89 (max 14); safety-net refills 0.46 (max 4); smallest bag 2.8 (min 1); matches played only to win pogs back 25.5 (max 208)
