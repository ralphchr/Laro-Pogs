# Task: feat/plaza-finale (phase 3, wave 3)

**Branch:** `feat/plaza-finale` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3, §5, §6 (the tournament and the post-game), §7, §11, `docs/PHASE3.md`, `docs/tasks/phase3-school-yard.md` (the area pattern), `scripts/core/`, `scripts/state/game_state.gd` (`can_enter_tournament`, `enter_tournament`, `apply_tournament_result`, `tournament`), `scripts/state/tournament.gd`, `scripts/rules/bracket.gd`, `scripts/flow/`, `scripts/match/match_controller.gd`, `scripts/overworld/` (`area_scene.gd`, `area_exit.gd`, `area_lighting.gd`, `block_kit.gd`, `street*.gd`), `scripts/screens/menu_screen.gd` and one existing screen as a pattern, `scenes/areas/`, `data/areas/`, `data/npcs/`, the `laro-pogs-street-scene` and `godot-dialogue-manager` project skills, `tests/test_tournament*.gd`, `tests/test_areas.gd`, this brief.
**You own:** `scenes/areas/plaza.tscn`, `scripts/overworld/plaza*.gd`, `data/areas/plaza.tres`, `scripts/art/plaza_textures.gd`, `scenes/overworld/street.tscn` and `scripts/overworld/street*.gd` (only to add one exit), `scripts/screens/tournament_screen.gd`, `scenes/screens/tournament_screen.tscn`, `scripts/ending/`, `scenes/ending/`, `scripts/flow/` (SceneFlow and World: tournament match and ending hooks), `scripts/match/` and `scenes/match/` (tournament mode), `data/npcs/plaza_*.tres`, `dialogue/plaza_*.dialogue`, `tests/test_plaza*.gd`, `tests/test_tournament_screen*.gd`, `tests/test_ending*.gd`. Two other agents build the alley and the creek at the same time: never touch their areas, the court, the school yard, `scripts/core/` or `scripts/state/`. Rebase onto the latest `origin/main` before your PR.

## Build
The finale (GDD §6). The tournament **logic** is already merged and tested (`Tournament`, `Bracket`, `GameState` hooks and save). This branch adds the place, the screen, the matches and the ending.

1. **The plaza at fiesta night.** `scenes/areas/plaza.tscn` with lighting `FIESTA_NIGHT`, built like the other areas from `BlockKit`, your new textures (`plaza_textures.gd`) and the `AreaScene` base:
   - the barangay plaza with a covered stage, banderitas (paper flags) strung overhead, a parol or two, food stalls (no real brands), a basketball ring off to the side, folding chairs, a long table where the tournament is played
   - fixed camera, closed in
   - `data/areas/plaza.tres` with `gate_flag = beat_rival_6`, plus a Taglish `closed_hint` that says the fiesta isn't yet and who rules the barangay hall
   - one `AreaExit` from the street (pick an end or a side the court and yard exits don't use) and one back
   - **Rival 6 doesn't exist yet:** gate on the flag anyway; tests and the visual check set it by hand.
2. **The organiser.** One NPC `data/npcs/plaza_host.tres` (an adult, e.g. the barangay kagawad running the fiesta games) with `dialogue/plaza_host.dialogue`:
   - explains the tournament: 8 players, single elimination, 3 matches, an entry fee of `Tournament.ENTRY_FEE` commons, **staked pogs are not at risk**
   - offers to enter (`do SceneFlow.open_screen("tournament")`)
   - different lines once `won_fiesta_tournament` is set
   - 2–3 more `plaza_*` residents for atmosphere, with a few lines each. No other playable minigames (GDD §11).
3. **Tournament screen** (`TournamentScreen`, a `MenuScreen`):
   - shows the bracket (round names and entrants from `Bracket`), the fee and whether the player can enter (`GameState.can_enter_tournament()`)
   - **Enter** picks the 7 opponents (`NpcData` that play pogs: the rivals that exist plus residents with opponents, 7 different ones; say how you pick them) and calls `GameState.enter_tournament(npcs, rng)`
   - **Play next match** asks `SceneFlow` to start the player's next tournament match
   - after the final, shows the result and the prize
   - add `&"tournament"` to the World's screens
4. **Tournament matches.**
   - `SceneFlow` gets one more queued action that starts a match against `GameState.tournament.opponent_for_player()` in **tournament mode**.
   - In the match controller's tournament mode, the staked pogs are **not at risk**: every staked pog goes back to its side after the match, so the player's own pogs return to `GameState.bag`. Don't call `apply_match_result`; call `GameState.apply_tournament_result(won)` instead, then `GameState.save_game()`.
   - The result screen shows the round result and **Back to the plaza**.
   - No house rule; the plaza's surface.
5. **The ending.** When the player wins the final, the next return to the plaza plays a short ending:
   - `scenes/ending/ending.tscn`: a few still beats with text, e.g. the fiesta night, the barangay cheering, the title earned (`GameState.reputation_title()`), the summer ending
   - warm and short, under a minute, skippable
   - then back to the plaza in free roam: the post-game continues (GDD §6)
   - play it once; store that it played in a flag through `GameState.set_flag`
   - no credits roll of real people's names

## Tests
- `tests/test_plaza*.gd`: the plaza instantiates, its markers and exits match, it's walkable and closed in, it's gated by `beat_rival_6`, and the residents load.
- `tests/test_tournament_screen*.gd`: the opponent picker returns 7 different pogs-playing NPCs; the screen instantiates; Enter is disabled when `can_enter_tournament()` is false.
- In tournament mode the player's staked pogs all come back and no pogs are lost (a pure function you test with seeded RNG).
- `tests/test_ending*.gd`: the ending scene instantiates, and the "played" flag stops a second showing.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: a temporary driver sets `beat_rival_6`, gives the bag enough commons, goes from the street to the plaza, talks to the host, opens the tournament screen, enters, plays or forces three match results, and captures the bracket, a tournament match result, the prize and the ending. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit bit by bit, one logical change per commit, conventional messages. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR.

## Done when
`tests/run.sh` is green, the plaza, the screen, a tournament match and the ending were checked on screen, the PR explains your choices (host name and look, how opponents are picked, the ending's beats), and CI is green. Open the PR; do not merge.
