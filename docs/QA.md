# QA: core path (Phase 5 Task B1)

Branch `fix/qa-core`, 2026-12-01. Areas, house rules, the tournament and the ending are B2's report (`docs/QA-areas.md`).

## How it was run
A temporary autoload driver (never committed) sent key, joypad button and left-stick events through `Input.parse_input_event`. Godot 4.6.2 ran windowed at 1280×720 with `--write-movie` at a fixed 10 fps and the owner's INKORIA font present; the driver saved the frames of interest and they were read by eye. It used its own save file. Setting flags and writing broken save files was done directly, as setup. The full keyboard run was made before the hint-position and button-link fixes; the controller run was repeated after them.

| Run | What it played |
|---|---|
| Keyboard | title, new game with a typed name, intro, walk, junk, magbobote, sari-sari (blind pack, slammer), bag, Jun-Jun's match (stake, hand, slams), result, street, pause (How to play, Credits, Settings, bag), save and quit, Continue |
| Controller | the same, with joypad events only |
| Junk | every one of the street's 6 pickups |
| Inputs | title focus, LB/RB zoom, declining a kid, closing a shop with A, a refused stake, backing out of a match, the top-pog picker (opened on its own), volume sliders, scrolling in the bag |
| Save and load | Continue on the street, in the court, after the fiesta (ending, then not replayed); optional fields missing; an extra field; unknown and locked area; each of 6 required fields missing; empty name; no slammers; bad tournament; empty, truncated and non-object files; recovering by New game |
| `1920×1080` & no-font fallback (`qa/remaining-coverage`) | `1920×1080` with `INKORIA.ttf` (`1.3×`) and `1280×720` without `INKORIA.ttf` (`1.0×` fallback): `Title` (with Continue, How to play, Credits), `HowToPlay`, `Credits` (INKORIA credit line present only with font), `PauseMenu`, `SettingsMenu`, `BagScreen` (`Sets` scrolled), `TournamentScreen`, `Ending` (Beats 2–3), and first-time match hints (`hint_stake`, `hint_hand`, `hint_slam` above power meter) |

## Found and fixed
Each has a regression test in `tests/test_qa_core.gd`.

| Severity | Where | Reproduce (before the fix) | Fix |
|---|---|---|---|
| **Severe** | Stake picker | With a controller, challenge Jun-Jun (stake 3–5). The stick and D-pad go from the pog list into the number field and on to Confirm; −, + and Auto-pick can't be reached, so only n = 1 can be staked. Jun-Jun refuses it and the picker has no way back: **softlock**. Arrow keys did the same (only Tab got through). | The number field takes focus by mouse click only; −, +, Auto-pick are linked left to right. |
| **Severe** | Title | With a controller, press New game: "Type your name first", and there is no way to type. **A controller-only player can't start the game.** | A controller press on an empty name fills in "Jojo" and asks for New game again. Keyboard and mouse behave as before. |
| Moderate | Match, first slam | The first-time hint strip covered the power meter until the first press. | The slam hint sits above the meter. The stake and hand hints don't move. |
| Minor | Stake picker | Esc / B did nothing; once opened there was no way back. | Back returns to the pre-match screen. Nothing is staked. |
| Minor | Continue | A save with `"player_name": ""` loaded, then was swapped for the demo "Tester" game. | Rejected like any broken save: "Couldn't read the save." |

## Found, not fixed

| Severity | Where | What | Owner |
|---|---|---|---|
| Moderate | Bag screen (`scripts/screens/`) | The Sets list (208 px in a 136 px view with INKORIA) never scrolls by keyboard or controller: it holds nothing focusable. The last sets can only be seen with a mouse wheel. | **fixed** in #78 (`%SetsScroll` focusable & scrollable with `ui_up`/`ui_down`) |
| Minor | Bag screen (`scripts/screens/`) | Tab / I / Y open the bag but don't close it (Esc / B and Close do). | **fixed** in #78 (`open_bag` closes visible `BagScreen`) |
| Minor | Match | No pause or quit during a match: Esc / Start do nothing. Closing the window loses only the unfinished match (the stake is still in the last save). A new feature, so left alone. | owner's call |
| Minor | Match | Esc / B do nothing on the pre-match and result screens; their buttons work. | **fixed** in #76 (Esc / B now leave, like the leave button) |

## Checked and fine
- No `SCRIPT ERROR` from the game in any run. (Godot's leaked-resource messages appear when the driver quits.)
- Pog counts added up after every match played: bag = before − stake + won, and won pogs of both sides + stack = 2n.
- Trading junk, buying a pack and a slammer, moving pogs between bag and album: counts as expected.
- All 6 street junk pickups can be reached. Two are blocked head-on (the water pump and the jeepney) and need a step round.
- How to play and Credits open and close by controller from the title and the pause menu; focus returns to the button used.
- The player was freed after every dialogue and menu, and A on a Close button did not reopen the talk.
- No clipped text on the screens read, other than the scrolling lists above.
- At `1920×1080` (with `INKORIA.ttf`) and at `1280×720` without `INKORIA.ttf` (`FontSetup.scale() == 1.0`): `Title`, `HowToPlay`, `Credits` (`"Interface font: INKORIA."` shown only when `INKORIA.ttf` exists), `PauseMenu`, `SettingsMenu`, `BagScreen` (`Sets` scrolled to `Legends 0/8`), `TournamentScreen`, `Ending` (Beats 2–3), and first-time match hints (`hint_stake`, `hint_hand`, `hint_slam` above the power meter) all render with zero clipping, overlap, or `SCRIPT ERROR`/`Parse`/`SHADER` errors.

## Not checked
- A physical controller (events were synthetic): real button mapping, stick drift and dead zones.
- Sound: nothing was listened to.
- Mouse input and fullscreen.
- Holding a direction to repeat.
- A save write interrupted half way (power loss).
