# Task: feat/title (slice integration)

**Branch:** `feat/title` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §1–§2, `scripts/flow/scene_flow.gd`, `scripts/state/game_state.gd` (`has_save`), `scripts/art/pixel_textures.gd` and `scripts/art/pixel_font.gd` (to reuse the palette and pixel font), `scenes/screens/screens_theme.tres`, this brief.
**You own:** `scripts/title/`, `scenes/title/`, `tests/test_title*.gd`.

## Build
**`scenes/title/title.tscn` + `scripts/title/title.gd`.** The first thing the player sees. Integration makes it the main scene after merging.

**Look:**
- Warm golden-hour colours from the `PixelTextures` palette, with the big title **"Laro, Pogs!"** in the pixel font and the subtitle "Isang bakasyon sa barangay".
- A small decoration drawn in code, e.g. a stack of pogs or a row of pog circles in the palette, gently bobbing. Nothing busy.
- Use `screens_theme.tres` for the controls.

**Controls**, fully usable with keyboard and controller (focus starts on Continue if there's a save, otherwise on the name field):
- A name field with the placeholder "Your name", at most 12 characters.
- **New game:** with an empty name, show "Type your name first" and keep focus on the field. Otherwise call `SceneFlow.new_game(name.strip_edges())`. Enter in the field does the same.
- **Continue**, shown only when `GameState.has_save()`: call `SceneFlow.continue_game()`. If that returns false, show "Couldn't read the save. Start a new game."
- Starting a new game while a save exists overwrites it (one save slot, GDD §6). Ask first with a simple "Start over? Your old save will be replaced." Yes / No.

Put the name rules in a static function (`clean_name(text) -> String`) so they can be tested.

## Tests (`tests/test_title.gd`)
- `clean_name`: trims spaces, caps at 12 characters, returns "" for spaces only.
- `title.tscn` instantiates with the right script.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill: run `title.tscn` and look at the frames with and without a save. Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the frames were checked, the PR is open, and CI is green.
