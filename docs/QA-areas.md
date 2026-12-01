# QA: areas, house rules, tournament and ending (Phase 5 Task B2)

Branch `fix/qa-areas`, 2026-12-01. Core path, keyboard/controller street flow, and save/load are in B1's report ([docs/QA.md](QA.md)).

## How it was run
Three parallel QA passes used temporary autoload drivers (never committed) feeding real key (`W/A/S/D`, `E`, `Tab`, `I`, `Enter`, `Esc`, arrow keys) and joypad (`A`, `Y`, D-pad) events through `Input.parse_input_event`. Godot 4.6.2 ran windowed at 1280×720 with `--write-movie` at a fixed 10 fps and the owner's INKORIA font present locally; captured PNGs were read by eye. Each run used an isolated save file (`user://tmp_qa_b2_*.json`). Story flags and area jumps were set directly only as setup between checks; inside each check, walking, interacting, dialogue choices, menu navigation, staking, ordering, bato-bato-pik, slams, tournament brackets, and the ending used real input events.

| Pass | What it played |
|---|---|
| Bag & Pause (`shots_bag`) | Title → New game ("Jojo") → intro → `Tab`/`I`/Joypad `Y` toggle open/close → D-pad right to Slammers → down into Sets list → scrolled to bottom (`Legends 0/8`) → down to `Close` → up back to Sets → Pause → Bag → `Tab` close |
| Areas, NPCs, Junk & Ambient (`shots_east`, `shots_west`, `shots_plaza`, `shots_alley_fix`) | Closed gates before flags (`court`, `school_yard`, `alley`, `hall`, `plaza`); two-way exits across all 7 areas (`street`, `court`, `school_yard`, `alley`, `creek`, `hall`, `plaza`); all 10 new outdoor junk pickups (`court` 3, `school_yard` 3, `alley` 2, `creek` 2); dialogue + response choices for rivals and residents in every area; ambient groups on screen (`court` `sipa`, `school_yard` `holen` & `patintero`, `alley` `teks`, `plaza` `patintero`) |
| House rules (`rule1`..`rule6`) | Full start-to-finish matches via `interact` + dialogue choice on each rival: `TWO_SLAMS` (`rival_1` Jun-Jun, including `n=1` refusal), `MISS_HANDS_STACK` (`rival_2` Rina, handover), `DOUBLE_STACK` (`rival_3` Maricel, pairs mode + bato-bato-pik tie replay), `CHOOSE_TOP` (`rival_4` Biboy, `TopPicker` keyboard), `TWO_SLAMS_MISS_HANDS` (`rival_5` Nonoy, handover), `DOUBLE_CHOOSE_TOP` (`rival_6` Tessie, `TopPicker` 8-pog controller D-pad/A) |
| Fiesta tournament, Ending & Post-game (`win`, `skip`, `lose`, `thin`) | Full win run (Kagawad Liza → `Enter (10 commons)` → Quarterfinals vs Lando → Semifinals vs Jun-Jun → Finals vs Ruby → automatic 4-still `Ending` → `Back to the plaza` → champion dialogue & board → no replay on re-entry → Jun-Jun post-game rematch card); `Skip` path on `Ending` + Continue save; Quarterfinals loss (`Knocked out`, pogs returned, re-entry enabled); thin-bag lending (`bag = 1` + 3 lent commons, never kept) |

## Found and fixed (B2-owned files)
Each has a regression test in `tests/test_qa_areas_bag.gd` (plus contract tests in `tests/test_qa_areas_rules.gd` and `tests/test_qa_areas_finale.gd`).

| Severity | Where | Reproduce (before the fix) | Fix |
|---|---|---|---|
| **Moderate** | Bag screen (`scenes/screens/bag_screen.tscn`, `scripts/screens/bag_screen.gd`) | Handed off from B1: `%SetsScroll` held nothing focusable, so keyboard/controller could not scroll past the first 5 sets (`Legends` unreachable without mouse wheel). | Made `%SetsScroll` (`FOCUS_ALL`) focusable without adding `BaseButton`s to `%SetsList`, linked from `%SlammerList` bottom and `%Close` top, drew an inset button focus ring inside `ScrollContainer.clip_contents`, and handled `ui_up`/`ui_down` to scroll `Sets` and escape cleanly at top/bottom edges. |
| **Minor** | Bag screen (`scripts/screens/bag_screen.gd`) | Handed off from B1: `open_bag` (`Tab`/`I`/Joypad `Y`) opened `BagScreen` from the street but did not close it; `Tab` was also consumed by `ui_focus_next` before `_unhandled_input`. | Handled `open_bag` when `visible` in `_input` (before `ui_focus_next` eats `Tab`) and `_unhandled_input`, calling `accept_event(); close()` cleanly. |
| **Minor** | Alley (`scripts/overworld/alley_builder.gd`) | A red-can potted plant on the front wall at `(-1.1, 0.7, 2.45)` sat directly in the fixed camera's sightline in front of the `teks` card pile (`(-1.4, 0.1, 1.65)`) and right `teks` kid, hiding most of the pile. | Moved that plant to `(0.5, 0.7, FRONT_WALL_Z)` in the open gap between the `teks` group and the ginger cat; re-verified unobstructed in `shots_alley_fix`. |

## Found and fixed (follow-up `fix/qa-match-followups`)
Each has a regression test in `tests/test_qa_areas_rules.gd` and was visually verified in-engine at 1280×720 with INKORIA 1.3× (`biboy` `CHOOSE_TOP` in `alley`, `tessie` `DOUBLE_CHOOSE_TOP` in `hall`, `StakePicker` refusal clearing, and thin-bag tournament lending).

| Severity | Where | Reproduce (before the fix) | Fix |
|---|---|---|---|
| **High** | Match controller (`scripts/match/match_controller.gd`) | Challenge Biboy (`rival_4`, `CHOOSE_TOP`) or Tessie (`rival_6`, `DOUBLE_CHOOSE_TOP`), confirm stake, then press `Confirm order` in `TopPicker`. `_begin_match()` never called `_top_picker.hide()`, so `TopPicker` stayed visible over the 3D stack, `HandPicker`, `SlamInput`, and the result screen/leave button. | Fixed in `fix/qa-match-followups`: call `_top_picker.hide()` at the start of `_begin_match()`; visually verified unobstructed `HandPicker`, `SlamInput` + 3D stack, and result screens for both Biboy and Tessie. |
| **Low** | Match controller (`scripts/match/match_controller.gd`) | Enter the fiesta with 1 pog short of an opponent's `min_stake` and open the pre-match card: read `"The kagawad lends you 1 commons for this match."` | Fixed in `fix/qa-match-followups`: use `MenuScreen.commons(_lent.size())` so singular reads `"1 common"`. |
| **Low** | Stake picker (`scripts/ui/stake_picker.gd`) | Trigger a stake refusal (`n=1`), then raise `n` via `+`, toggle a pog, or press `Auto-pick commons`: the old refusal text stayed visible until `Confirm` was pressed again. | Fixed in `fix/qa-match-followups`: clear `_refusal.text = ""` in `_on_amount_changed()`, `_on_toggle_changed()`, and `_on_auto_pick()`. |
| **Low** | Match controller (`scripts/match/match_controller.gd`) | Play any non-tournament match in `court`, `school_yard`, `alley`, `creek`, or `hall`: the leave button always said `"Back to the street"`. | Fixed in `fix/qa-match-followups`: look up `SceneFlow.area_data(SceneFlow.current_area)` in `_leave_label()` so non-street areas read `"Back to the <area>"` (e.g. `"Back to the alley"`, `"Back to the barangay hall"`), keeping `"Back to the street"` on street/fallback and `"Back to the plaza"` in tournaments. |

## Found, not fixed
None — all 4 match-UI follow-ups from B2 were fixed and verified in `fix/qa-match-followups`.

## Checked and fine
- Zero `SCRIPT ERROR`, `Parse Error`, or `SHADER` errors across every movie run and `tests/run.sh`.
- Exact pog conservation held across every match (`bag_after == bag_before - staked + player_won`, `player_won + opponent_won == 2 * staked`), tournament rounds always returned staked pogs intact, and lent commons were never kept.
- Every gate (`court`, `school_yard`, `alley`, `hall`, `plaza`), two-way exit, arrival `Entries` marker, outdoor junk pickup, sample NPC dialogue, and ambient street-game group (`court` `sipa`, `school_yard` `holen`/`patintero`, `alley` `teks`, `plaza` `patintero`) worked cleanly with no blocked paths or softlocks.
- Tournament flow (`Quarterfinals` → `Semifinals` → `Finals`), champion prizes (`Fiesta King` in album, `Champion's Pamato` in slammers), all 4 `Ending` stills (`Next`, `Back to the plaza`, `Skip`), one-shot ending guard on re-entry/Continue, knocked-out re-entry, and post-game rematch cards worked cleanly.

## Not checked
- Full in-engine playthrough of post-game matches against rivals 1–6 (only Jun-Jun's post-game dialogue & pre-match card were visited in-engine; all post-game rematch rules and opponent templates are covered by `tests/test_postgame.gd`, `tests/test_hall.gd`, and `tests/test_qa_areas_finale.gd`).
- Second resident NPCs per area (`court_kid_2`, `yard_kid_2`, `alley_kid_2`, `creek_kid_2`, `hall_kid_2`) in-engine (covered by `tests/test_npc.gd` and `tests/test_dialogue_balloon.gd`).
- `max_stake` refusal lines in-engine (covered in headless tests).
- Physical controller hardware, audio output, mouse wheel/click, `1920×1080` in-motion runs, `Ending`'s 9-second auto-advance timer in-engine (covered by `tests/test_ending.gd`), and gameplay without `INKORIA.ttf` (covered in headless CI/tests).
