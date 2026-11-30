# Task: feat/playthrough (phase 4, wave B)

**Branch:** `feat/playthrough` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3–§6 and §10, `docs/PHASE3.md`, `scripts/state/` (`GameState`, `Tournament`, `PogCatalogue`, `AlbumSets`), `scripts/rules/` (`MatchRules`, `OpponentAI`, `Bracket`), `scripts/flow/scene_flow.gd` (`is_open`, `npc_data`, `area_data`), `scripts/match/match_controller.gd` (its static helpers), `data/`, `tests/test_rules_balance.gd`, the `balance-sim-win-rate` skill, this brief.
**You own:** `tests/test_playthrough*.gd` and `docs/BALANCE.md` (new). **Change no game code or data:** balance changes are the owner's call, so this branch measures and reports.

## Build
1. **A whole-game test in logic only** (`tests/test_playthrough.gd`), seeded:
   - Start a new game. A simulated "practiced player" (accuracy 0.70, spread 0.10) plays matches against each rival in story order: rival 1, rival 2, rivals 3–5, rival 6. Each area must be open before its rival is played (`SceneFlow.is_open` on the area data).
   - Between rivals, the player may play residents, buy packs and trade junk the way a real player would, so the bag never runs dry. Use the real `GameState` methods.
   - Rematch a rival until it is beaten, with a cap.
   - Then enter and play the fiesta tournament until it is won (`GameState.enter_tournament`, `apply_tournament_result`), then one post-game rematch.
   - Assert the run reaches `won_fiesta_tournament`, the album or bag pogs add up at every step, and no save round trip breaks (`save_game` / `load_game` at a temp path between rivals).
2. **A balance report** (`docs/BALANCE.md`): for every rival and their post-game version, the mean slams per match, the win rate (all matches, and decided only), and the average number of tries to win; plus the bag's size over the run and how many packs were bought. Use a few hundred seeded runs, then say plainly which rival is easiest or hardest, and whether anything breaks the GDD §10 match-length target (4–8 slams). Recommend changes, but don't apply them.

Keep the test fast: one seeded run in the test, and the big runs in a separate test file that prints the report.

## Owner's git rules (strict)
Commit in groups: a few meaningful commits per branch, each a coherent group of related changes, with conventional messages; not one per file. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR. Never force-push.

## Done when
`tests/run.sh` is green (and stays under about a minute longer than before), `docs/BALANCE.md` has the numbers and recommendations, the PR is open, and CI is green. Do not merge.
