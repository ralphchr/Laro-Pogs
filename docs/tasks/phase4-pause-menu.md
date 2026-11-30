# Task: feat/pause-menu (phase 4, wave A)

**Branch:** `feat/pause-menu` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §6 and §11, `docs/PHASE4.md`, `scripts/audio/audio.gd` (`set_bus_volume`, `bus_volume`, bus names), `scripts/flow/scene_flow.gd`, `scripts/flow/world.gd`, `scripts/state/game_state.gd` (`save_game`), `scripts/screens/menu_screen.gd` and `scenes/screens/screens_theme.tres` (look), `scripts/title/title.gd`, this brief.
**You own:** `scripts/menus/` and `scenes/menus/` (new), `tests/test_pause*.gd`, `tests/test_settings*.gd`, and a few lines in `scripts/flow/world.gd` (open the pause menu) and `scripts/title/title.gd` (a Settings button). `feat/audio` adds one-line music calls to `world.gd` and `title.gd` at the same time: keep your edits small, and rebase onto the latest `origin/main` before your PR. Don't touch `scripts/core/` or `project.godot` (the `pause` action already exists: Esc and controller Start).

## Build
1. **Settings** (`scripts/menus/settings.gd`, `class_name Settings`, static):
   - music volume, SFX volume and fullscreen, stored in `user://settings.cfg` with `ConfigFile`
   - `load_and_apply()` at startup, applied through `Audio.set_bus_volume` and `DisplayServer`
   - a missing or broken file falls back to defaults (both volumes 0.8, windowed)
   - call `load_and_apply` once, from the title screen's `_ready`
2. **Settings screen** (`scenes/menus/settings_menu.tscn`): two sliders and a fullscreen toggle, applied live and saved on close. It uses the screens theme and works fully with keyboard and controller. It opens from the title screen (a new Settings button) and from the pause menu.
3. **Pause menu** (`scenes/menus/pause_menu.tscn`):
   - opens with the `pause` action while the player is free on the street or in an area (not during dialogue, a menu or a match)
   - pauses the game tree
   - buttons:
     - **Resume**
     - **Bag** (opens the bag screen)
     - **Settings**
     - **Save and quit to title** (`GameState.save_game()`, then the title scene through `SceneFlow`)
   - `ui_cancel` or `pause` resumes
   - no other options: no load slots or manual save slots (GDD §11; autosave stays the rule; this save is the same one slot)

Put the clamping and default logic in static functions so they can be tested.

## Tests
- `tests/test_settings*.gd`: defaults, the clamping of out-of-range values, a save and load round trip (use a temp path), and a broken file falls back to the defaults.
- `tests/test_pause*.gd`: the scenes instantiate; the pause menu's button list is exactly the four above.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: the pause menu over the street, the settings screen, and the title with its new button. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit in groups: a few meaningful commits per branch, each a coherent group of related changes, with conventional messages; not one per file. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR. Never force-push.

## Done when
`tests/run.sh` is green, the menus were checked on screen, the PR is open, and CI is green. Do not merge.
