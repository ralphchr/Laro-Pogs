# Balance report (phase 4, `feat/playthrough`)

What a whole playthrough looks like for a **practiced player**: aim and power accuracy 0.70, spread 0.10, the same player GDD §10's prototype gate uses. This branch only measures and reports. **No game code or data was changed.** Every recommendation below is the owner's call.

The numbers come from `tests/test_playthrough_report.gd`. It plays the whole game on the real `GameState`, `Tournament`, `MatchRules`, `OpponentAI` and the match controller's static helpers; `tests/test_playthrough_sim.gd` is the player. To reproduce them:

```bash
PLAYTHROUGH_RUNS=300 GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
```

That is 300 seeded runs (seeds 7000 to 7299) in each of three player styles: 900 whole games, about 240 seconds. Without the variable the test plays 20 runs per style (about 15 seconds), so CI stays quick. `tests/test_playthrough.gd` is the fast whole-game test: a few seeded runs, with a save and load between rivals.

## How the simulated player plays

- A new game, then the six rivals in story order: rival 1, rival 2, rivals 3 to 5 in a random order, rival 6. Each area is checked open (`SceneFlow.is_open`) before its rival. The closed areas are also checked to stay closed until their flags are set (the hall needs rivals 3, 4 and 5; the plaza needs rival 6).
- Before each rival, in that rival's area: plays each resident once, buys up to 2 blind packs (only while the bag has 12 or more pogs and keeps 25 commons' worth), moves rare and better pogs to the album while the bag keeps 25 commons' worth without them.
- A rival is rematched until beaten (cap 40). When the bag is too thin to stake, the player plays residents until it is not (cap 300 matches).
- Stakes the cheapest pogs first (commons), so rares are never at risk. How many: **careful** stakes the smallest stake the rival accepts; **bold** picks any accepted stake at random; **geared** is careful, but saves for the Iron slammer and equips it. All three styles use the same seeds.
- The fiesta: enters when the bag can pay the fee (playing residents until it can), plays the rounds, and enters again after a knock-out until it wins. Rounds use the real `tournament_npc`, `lent_pogs` and `settle_tournament_match`, and the real field (`TournamentScreen.pick_opponents`: all six rivals and one resident).
- After the win: a rematch against every rival's post-game version, until beaten (cap 40).
- The world: the street has 6 junk pickups and no other area has any (`scenes/overworld/street.tscn`), so the player trades 8 commons' worth of junk once, at the start.
- A "slam" is every throw: under the two-slam rules both throws of a turn count.
- A tie (both sides win the same number of pogs) is a try that wins nothing. "Win % (decided)" leaves ties out.
- Not modelled: the real slam meter (accuracy is sampled, as the opponents' is), time spent, and any strategy beyond the stakes above.
- Checked on every run: every staked pog is won by someone, the pogs add up after every match, pack, trade and fee, no pog is in both the bag and the album, the album never shrinks, and the prizes arrive with the win. In the whole-game test the save is also loaded back after each rival and must match exactly.

## Headline findings

1. **The practiced player beats every rival, and wins the fiesta in all 900 runs.** No series hit the cap of 40 tries. It takes about 2 to 2.8 matches per rival.
2. **Easiest rival: Rina (rival 2).** Decided win rate 59.8% averaged over the three styles, 1.9 to 2.3 tries. **Hardest: Tessie (rival 6).** 47.1% and 2.4 to 2.75 tries, the most of any rival in two of the three styles (Biboy edges it in the geared style). Among rivals 3 to 5 the order is Nonoy (52.6%, hardest), Biboy (53.5%), Maricel (56.9%); Jun-Jun is 56.5%. The order is roughly the intended one, but the ladder is flat: rivals 1 to 5 sit within about 7 points of each other, and only rival 6 stands out.
3. **Matches are too short, not too long (GDD §10: 4 to 8 slams).** At the smallest stake the mean is under 4 for Rina (3.5), Nonoy (3.6), and the post-game versions of Jun-Jun (3.5 to 3.7), Rina (3.4 to 3.8) and Tessie (3.4 to 4.0). Jun-Jun and Biboy are on the line (3.9 to 4.1). About half the matches against rivals 1, 2 and 5 end in 3 slams or fewer, and so do 43 to 48% of resident matches at their 2-pog stakes. Very little runs long: the share over 8 slams is at most 10% in any row.
4. **The fiesta is the balance problem.** The fee is 20 commons per entry, and the player wins a round in 55 to 61% of the decided matches, so three wins in a row is about 1 in 6 (1 / 0.55^3). It took **4.5 to 6.2 entries** to win. Every knocked-out run costs the whole bag: from about 12 to 18 pogs before the fiesta to **about 4 pogs worth about 5 commons** after the fee (20 commons is 20 pogs when they are all commons). The player then plays **135 to 265 matches per run purely to win pogs back** (up to 1154 in one run) before the next entry. This is the only place where the practiced player has to grind.
5. **Ties are common**: 7 to 25% of the matches against rivals, 27 to 36% against residents (2 pogs a side) and in the fiesta. A tie leaves everyone where they started. The win rate over all matches reads 36 to 52% against rivals; the win rate over decided matches is 44 to 62%.
6. **Post-game rematches are barely harder than the story match.** Against the story version the decided win rate falls only 0.6 points (Nonoy), 3.3 (Biboy), 3.5 (Jun-Jun), 4.9 (Maricel) and 7.1 (Rina), and **rises 2.3 points for Tessie**. All six rematches sit at 49 to 53%, essentially a coin flip for a practiced player, and the first win still takes about 2 to 2.7 tries.
7. **The bag stays healthy until the fiesta.** Its size is 14 at the start and 10 to 21 pogs (value 25 to 35) across the story (the low end is the geared style, which spends 12 commons on Iron). The smallest bag at a story checkpoint is 3 to 7 pogs. The floor of 1 pog shows at the after-fiesta checkpoint, and the 5-common safety net fires 0.7 to 1.4 times per run (at most 8). The bag ends the game at 11 to 13 pogs.
8. **Junk is a one-time 8 commons, not an income.** The street has 6 pickups and nothing renews, so after the first minute the only ways to refill the bag are winning matches and the safety net.
9. **Blind packs are better value than they look, but cost pogs.** A pack costs 4 commons' worth and gives 3 pogs worth 3 x 2.36 = 7.1 commons on average (odds 70/22/7/1 percent, values 1/3/10/30), and a 22% chance of a rare or better. Paid in commons, a pack is also **one pog fewer** in the bag. The simulated player buys 6 to 11 packs per run, which keeps the bag's value flat while its count falls. Staking uses count, not value, so this nudges the player toward a thin bag.
10. **GDD §10, phase 1 gate ("a practiced player beats *steady* about 70%").** `test_rules_balance` prints 56.0% of all matches against steady, with 17.8% ties and 26.2% losses: 68% of the decided matches. The gate holds if ties are left out of the count. It is the same ties effect as finding 5.

## Recommendations (not applied)

1. **Soften the fiesta.** A good target is about 2 to 3 entries to win. Entries are about 1 / p^3, where p is the chance to win a round: p = 0.55 gives 6, 0.62 gives 4.2, 0.70 gives 2.9. In order of preference: (a) fill the field with residents and only 2 or 3 rivals instead of all six (`TournamentScreen.pick_opponents`), which raises p without touching a rival; (b) halve `Tournament.ENTRY_FEE` to 10; (c) refund the fee when the player reaches the final. Rough estimate, not simulated: (a) alone takes p to about 0.62 and entries to about 4, and (b) halves what each entry costs, and so the grind.
2. **Make small stacks last.** Raise the smallest stake of rival 1 (2 to 3 or 4), rival 2 (4 to 5 or 6) and rival 5 (4 to 5). The bold style shows it works: Rina at 6.1 pogs a side is 4.3 slams with 73% of matches in 4 to 8, against 3.5 slams and 50% at 4 pogs.
3. **Make the post-game harder.** The +0.03 accuracy bump (rival 6: +0.01) is lost in the noise. Try +0.06 for rivals 1 to 5 and keep rival 6's post-game rule at least as hard as its story rule (the swap from the double stack with chosen top to two slams with a handed-over stack makes Tessie *easier* here).
4. **Consider replaying ties in story matches.** The tournament already replays them; story matches count them as a lost try. Replaying (or a coin flip for the last pog) would cut tries to win by about the tie share (7 to 25%) and make "win rate" mean what the player feels, and it would put the steady template at about 68%, near the GDD's 70%.
5. **Give junk somewhere to renew**, or say in the GDD that it is a one-time gift. A few respawning pickups in the later areas would give the bag a way back that is not a resident rematch.
6. **Decide what a blind pack is for.** As built it turns commons into fewer, better pogs (+3.1 commons of value, -1 pog). If staking should stay limited by the bag count, price a pack at 3 commons or give 4 pogs; if packs are a collecting tool, leave it.

## Tables

Each row is every match of that kind over 300 runs. "Pogs a side" is the staked pogs per side (a double stack counts both halves). "Tries to win" is the number of matches it took to win a series, ties included. "Not beaten" counts series that hit the cap. The fiesta line is entries, not matches. The bag tables are one sample per run at that point in the story.

### Careful: the smallest stake each rival accepts, the starter slammer

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 2.0 | 4.10 | 44% | 53% | 3% | 41.2% | 53.8% | 2.43 | 0 |
| Jun-Jun (post-game) | 4.0 | 3.56 | 48% | 52% | 0% | 41.8% | 47.6% | 2.39 | 0 |
| Rina | 4.0 | 3.53 | 50% | 50% | 0% | 44.4% | 56.9% | 2.25 | 0 |
| Rina (post-game) | 4.0 | 3.52 | 48% | 52% | 0% | 45.9% | 51.4% | 2.18 | 0 |
| Maricel | 4.0 | 4.98 | 22% | 73% | 5% | 44.6% | 56.0% | 2.24 | 0 |
| Maricel (post-game) | 4.0 | 4.87 | 20% | 77% | 3% | 37.5% | 48.1% | 2.67 | 0 |
| Biboy | 3.0 | 4.13 | 42% | 57% | 1% | 37.8% | 50.3% | 2.65 | 0 |
| Biboy (post-game) | 6.0 | 5.31 | 13% | 82% | 6% | 40.2% | 46.7% | 2.49 | 0 |
| Nonoy | 4.0 | 3.58 | 47% | 53% | 0% | 44.0% | 50.7% | 2.27 | 0 |
| Nonoy (post-game) | 4.0 | 5.40 | 15% | 77% | 8% | 40.1% | 51.8% | 2.50 | 0 |
| Tessie | 4.0 | 4.71 | 27% | 70% | 3% | 36.4% | 45.3% | 2.75 | 0 |
| Tessie (post-game) | 4.0 | 3.41 | 54% | 46% | 0% | 44.4% | 48.4% | 2.25 | 0 |
| Residents | 2.0 | 4.25 | 43% | 52% | 5% | 44.4% | 68.8% | - | 0 |
| Fiesta rounds | 2.6 | 4.45 | 37% | 59% | 4% | 38.5% | 54.5% | - | 0 |

fiesta entries to win: mean 6.22, fiesta won in 300 of 300 runs  

| bag size | mean | min | max |  value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 19.5 | 12 | 24 | 29.0 |
| after_rival_2 | 19.6 | 7 | 27 | 29.8 |
| after_rival_3 | 18.8 | 5 | 29 | 30.3 |
| after_rival_4 | 17.9 | 5 | 31 | 30.6 |
| after_rival_5 | 17.3 | 4 | 29 | 30.8 |
| after_rival_6 | 15.9 | 5 | 30 | 29.5 |
| before_fiesta | 14.6 | 5 | 28 | 29.5 |
| after_fiesta | 4.2 | 1 | 12 | 5.2 |
| end | 10.9 | 5 | 22 | 10.9 |

per run: packs bought 9.42 (max 14); safety-net refills 1.37 (max 8); smallest bag 1.3 (min 1); matches played only to win pogs back 265.6 (max 1154)  

### Bold: any accepted stake at random, the starter slammer

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 3.5 | 5.04 | 26% | 67% | 7% | 50.3% | 59.3% | 1.99 | 0 |
| Jun-Jun (post-game) | 4.3 | 3.65 | 47% | 53% | 0% | 49.4% | 54.4% | 2.02 | 0 |
| Rina | 6.1 | 4.29 | 27% | 73% | 0% | 51.6% | 60.4% | 1.94 | 0 |
| Rina (post-game) | 5.0 | 3.82 | 40% | 60% | 0% | 50.0% | 53.8% | 2.00 | 0 |
| Maricel | 6.0 | 5.68 | 10% | 81% | 9% | 45.2% | 54.2% | 2.21 | 0 |
| Maricel (post-game) | 5.2 | 5.24 | 13% | 81% | 5% | 39.5% | 47.9% | 2.53 | 0 |
| Biboy | 4.5 | 4.89 | 21% | 75% | 4% | 45.7% | 58.5% | 2.19 | 0 |
| Biboy (post-game) | 6.8 | 5.54 | 9% | 84% | 7% | 43.2% | 50.4% | 2.32 | 0 |
| Nonoy | 5.9 | 4.38 | 26% | 74% | 0% | 47.6% | 52.4% | 2.10 | 0 |
| Nonoy (post-game) | 5.3 | 5.93 | 9% | 81% | 10% | 36.9% | 45.7% | 2.71 | 0 |
| Tessie | 5.7 | 5.30 | 15% | 78% | 7% | 37.2% | 43.7% | 2.69 | 0 |
| Tessie (post-game) | 5.3 | 3.99 | 32% | 68% | 0% | 42.1% | 45.7% | 2.38 | 0 |
| Residents | 3.1 | 5.23 | 26% | 63% | 10% | 52.3% | 72.1% | - | 0 |
| Fiesta rounds | 3.3 | 4.89 | 27% | 67% | 6% | 40.5% | 55.3% | - | 0 |

fiesta entries to win: mean 5.89, fiesta won in 300 of 300 runs  

| bag size | mean | min | max |  value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 20.6 | 7 | 27 | 30.0 |
| after_rival_2 | 21.3 | 7 | 34 | 31.6 |
| after_rival_3 | 21.1 | 6 | 38 | 33.1 |
| after_rival_4 | 20.9 | 5 | 42 | 34.1 |
| after_rival_5 | 20.9 | 5 | 41 | 35.3 |
| after_rival_6 | 19.5 | 5 | 43 | 34.1 |
| before_fiesta | 17.8 | 5 | 40 | 34.2 |
| after_fiesta | 4.0 | 1 | 20 | 5.7 |
| end | 11.4 | 5 | 27 | 11.7 |

per run: packs bought 10.75 (max 14); safety-net refills 1.40 (max 8); smallest bag 1.5 (min 1); matches played only to win pogs back 144.3 (max 787)  

### Geared: the smallest stake, and the Iron slammer as soon as it is affordable

| match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |
|---|---|---|---|---|---|---|---|---|---|
| Jun-Jun | 2.0 | 3.85 | 50% | 47% | 3% | 45.0% | 56.5% | 2.22 | 0 |
| Jun-Jun (post-game) | 4.0 | 3.51 | 48% | 52% | 0% | 51.1% | 57.1% | 1.96 | 0 |
| Rina | 4.0 | 3.45 | 54% | 46% | 0% | 49.3% | 62.1% | 2.03 | 0 |
| Rina (post-game) | 4.0 | 3.41 | 55% | 45% | 0% | 47.8% | 53.0% | 2.09 | 0 |
| Maricel | 4.0 | 4.62 | 27% | 70% | 2% | 48.4% | 60.5% | 2.07 | 0 |
| Maricel (post-game) | 4.0 | 4.50 | 29% | 69% | 2% | 47.7% | 60.1% | 2.10 | 0 |
| Biboy | 3.0 | 3.93 | 46% | 53% | 1% | 39.1% | 51.8% | 2.56 | 0 |
| Biboy (post-game) | 6.0 | 5.08 | 15% | 81% | 3% | 45.5% | 53.5% | 2.20 | 0 |
| Nonoy | 4.0 | 3.59 | 46% | 54% | 0% | 47.5% | 54.8% | 2.10 | 0 |
| Nonoy (post-game) | 4.0 | 4.90 | 23% | 73% | 4% | 47.0% | 58.6% | 2.13 | 0 |
| Tessie | 4.0 | 4.43 | 29% | 69% | 2% | 42.4% | 52.4% | 2.36 | 0 |
| Tessie (post-game) | 4.0 | 3.38 | 57% | 43% | 0% | 49.3% | 54.2% | 2.03 | 0 |
| Residents | 2.0 | 3.96 | 48% | 49% | 4% | 49.5% | 74.4% | - | 0 |
| Fiesta rounds | 2.6 | 4.17 | 42% | 55% | 3% | 43.6% | 61.2% | - | 0 |

fiesta entries to win: mean 4.51, fiesta won in 300 of 300 runs  

| bag size | mean | min | max |  value mean |
|---|---|---|---|---|
| start | 14.0 | 14 | 14 | 29.0 |
| after_rival_1 | 10.6 | 3 | 22 | 28.5 |
| after_rival_2 | 12.1 | 5 | 25 | 28.1 |
| after_rival_3 | 12.2 | 5 | 25 | 27.7 |
| after_rival_4 | 12.9 | 4 | 26 | 27.4 |
| after_rival_5 | 12.8 | 4 | 25 | 26.7 |
| after_rival_6 | 12.8 | 5 | 23 | 25.7 |
| before_fiesta | 12.1 | 5 | 21 | 25.2 |
| after_fiesta | 4.0 | 1 | 7 | 4.5 |
| end | 12.6 | 5 | 23 | 13.1 |

per run: packs bought 6.25 (max 14); safety-net refills 0.74 (max 4); smallest bag 1.6 (min 1); matches played only to win pogs back 134.8 (max 809)
