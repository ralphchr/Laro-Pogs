# Task: feat/screens (phase 2)

**Branch:** `feat/screens` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §5–§6, `scripts/core/`, `scripts/state/game_state.gd`, this brief.
**You own:** `scripts/screens/`, `scenes/screens/`, `tests/test_screens*.gd`.

## Build
Three full-screen menus. Each is a `Control` scene with a script (`class_name`), `func open() -> void`, and `signal closed`. Each closes on `ui_cancel` or a Close button, and is fully usable with keyboard and controller (focus starts on a sensible button). They read and change the game **only through `GameState`**, and refresh on `GameState.changed`.

Share one **`scenes/screens/screens_theme.tres`**: warm and readable, like a 90s sari-sari ledger or a pad of paper. Use the default font, big enough to read from a couch.

### `SariSariScreen` (`scenes/screens/sari_sari_screen.tscn`)
- Shows the bag's value (`GameState.bag_value()`).
- **Blind pack:** the price and a Buy button (disabled when unaffordable). Buying reveals the 3 pogs one by one: colour swatch, name, rarity, with a little pop for rare or better.
- **Slammers:** `GameState.slammer_stock()` with bigat and gilid shown as bars, the price and a Buy button.
- A line from Aling Bining at the top, e.g. "O, anong bibilhin mo, iho/iha?". Keep it neutral; use "anak" if unsure of gender.

### `MagboboteScreen` (`scenes/screens/magbobote_screen.tscn`)
- The junk counts by kind (`GameState.junk`), and the commons each kind is worth.
- **Ibenta lahat** (sell all) → `GameState.trade_all_junk()`, then shows what was received. Disabled when there's no junk.

### `BagScreen` (`scenes/screens/bag_screen.tscn`)
- The header shows the player's name and `GameState.reputation_title()`.
- Two lists: **Playing bag** and **Album**, with move buttons between them (`move_to_bag` / `move_to_album`), sorted by rarity. A short note: "Album pogs are safe. Only bag pogs can be staked or spent."
- **Slammers:** the owned ones with stat bars; Equip → `GameState.equip_slammer()`, with the equipped one marked.

### Demo
`scenes/screens/screens_demo.tscn`: fills `GameState`'s plain variables (`bag`, `album`, `junk`, `slammers`, `player_name`) with sample data, then opens each screen on keys 1–3.

On `main`, `GameState`'s *methods* are stubs (buying and trading return nothing until `feat/slice-logic` merges). Code against the documented contract and don't work around the stubs; integration tests the real thing after both merge.

## Tests (`tests/test_screens.gd`)
- Each scene instantiates with the right script class.
- After `open()` with sample `GameState` data, the bag screen lists the right number of rows in each list.
- The buy and sell buttons are disabled when unaffordable or when there's no junk (with stub methods returning 0, `bag_value()` is 0, so Buy must be disabled; assert that).

Tests run synchronously. No `await`. Restore `GameState`'s variables after each test.

## Done when
`tests/run.sh` is green, the demo screens were checked with the **godot-visual-verification** skill (look at the frames), the PR is open, and CI is green.
