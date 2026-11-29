# Task: feat/postgame (phase 3, wave 4)

**Branch:** `feat/postgame` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §4 and §6 (post-game), `docs/PHASE3.md`, `scripts/core/npc_data.gd` (`postgame_house_rule`, `postgame_opponent`), `scripts/core/match_enums.gd`, `scripts/rules/match_rules.gd`, `scripts/state/tournament.gd` (`WON_FLAG`), `scripts/match/match_controller.gd`, `data/npcs/rival_*.tres`, `data/opponents/rival_*.tres`, `dialogue/rival_1.dialogue` … `rival_5.dialogue`, the `godot-dialogue-manager` and `balance-sim-win-rate` project skills, `tests/test_match*.gd`, `tests/test_rules_balance.gd`, this brief.
**You own:** `scripts/match/` and `scenes/match/` (post-game wiring only), `data/npcs/rival_1.tres` … `rival_5.tres` (only the post-game fields), new `data/opponents/rival_*_postgame.tres`, `dialogue/rival_1.dialogue` … `rival_5.dialogue` (add post-game lines only), `tests/test_postgame*.gd`. **Not** rival 6: the hall agent sets rival 6's post-game fields. Don't touch `scripts/core/`, `scripts/state/` or `scripts/stack/`. Two other agents work at the same time (the hall, and the stack animation). Rebase onto the latest `origin/main` before your PR.

## Build
GDD §6: after the ending, "rivals can be rematched with harder versions of their house rules."

1. **Wiring.** When `GameState.has_flag(Tournament.WON_FLAG)`, a match against an NPC uses its `postgame_house_rule` (if not `NONE`) and its `postgame_opponent` (if set) instead of the normal ones. Put the choice in one static function (e.g. `MatchController.effective_rules(npc, won_tournament) -> NpcData`) so it can be tested. The pre-match text says it's the harder rematch. Beating a rival again sets no new story flag and changes nothing else.
2. **Harder versions for rivals 1–5.** For each, set `postgame_house_rule` from the **existing** rules (no new enum values), a harder variant of their own rule. For example: Jun-Jun's `TWO_SLAMS` becomes `TWO_SLAMS_MISS_HANDS`; Rina's `MISS_HANDS_STACK` becomes `TWO_SLAMS_MISS_HANDS`; Maricel's `DOUBLE_STACK` becomes `DOUBLE_CHOOSE_TOP`. Choose the rest yourself. Also give each a `postgame_opponent` (`data/opponents/rival_N_postgame.tres`): a little more accurate, with stakes that keep matches at about 4–8 slams. **All choices are PROVISIONAL, owner may veto:** list them in a table in the PR, with balance-sim numbers per rival.
3. **Dialogue.** In each of `rival_1` … `rival_5.dialogue`, add a branch for `GameState.has_flag("won_fiesta_tournament")`: they know you won the fiesta and challenge you to the harder rematch, in their own voice (match each rival's existing trait), still with `do SceneFlow.request_match("<id>")`. Keep every existing line working.

## Tests (`tests/test_postgame*.gd`)
- `effective_rules`: before the flag, the normal rule and opponent; after it, the post-game ones; a `NONE` or null field falls back to the normal one.
- Rivals 1–5 each have a post-game rule different from their normal one, and a post-game opponent that loads.
- A seeded simulated post-game match against each rival finishes and the pogs add up.
- Every dialogue still compiles.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: with a temporary driver that sets `won_fiesta_tournament`, talk to two rivals and capture the post-game line and the pre-match card showing the harder rule. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit bit by bit, one logical change per commit, conventional messages. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR.

## Done when
`tests/run.sh` is green, the rematch was checked on screen, the PR lists every provisional choice with numbers, and CI is green. Do not merge.
