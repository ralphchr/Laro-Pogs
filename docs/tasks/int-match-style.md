# Task: feat/match-style (make the match look like the street)

**Branch:** `feat/match-style` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3.4 and §7, `scenes/screens/screens_theme.tres` and `scenes/screens/sari_sari_screen.tscn` (the look to match), `scripts/art/` (the palette and pixel textures you may call), `scripts/match/match_controller.gd`, `scenes/match/match.tscn`, `scenes/ui/*.tscn`, `scenes/stack/stack_view.tscn`, `scripts/stack/stack_view.gd`, `scripts/ui/`, this brief.
**You own:** `scenes/match/`, `scenes/ui/`, `scenes/stack/`, `scripts/ui/`, `scripts/stack/`, `tests/test_match_style*.gd`. You may make **small wiring edits** in `scripts/match/match_controller.gd` (e.g. applying a theme or a style variation to the menu it builds). **No logic or rules changes** there.
**Do not touch:** `scripts/core/`, `scripts/rules/`, `scripts/state/`, `scenes/screens/` and `scripts/screens/` (use the theme read-only), `scripts/art/`.

## Why
A scripted playthrough of the slice (2026-11-29) worked end to end, but the match scene still looks like the phase-1 prototype: a flat grey background, flat grey pogs, and default dark Godot buttons and panels. Every street menu (sari-sari, magbobote, bag) is cream paper with a rust border and red buttons. Walking from the street into a match is a sharp style jump. Fix the **look only**.

## Build
1. **Menus and pickers use the street's look.**
   - The pre-match and result menu (`UI/Menu`), the HUD, `StakePicker` and `HandPicker` use the same cream-and-rust style as the street menus: panels, buttons, focus outline, title style, fonts, margins.
   - Reuse `scenes/screens/screens_theme.tres` where you can (load it read-only). If you need extra variations, add `scenes/ui/match_theme.tres` rather than editing the screens theme.
   - The stake picker's pog rows should look like the bag screen's rows (colour swatch with a rarity word) if that is cheap. Otherwise leave the rows plain but themed.
   - The HUD text must stay readable over the 3D view (a themed paper strip or an outline; your call).
2. **The backdrop is a place, not a void.** Replace the flat dark grey background with a ground that feels like the street's surface and golden-hour light. For Jun-Jun's area that is concrete. Draw it with a code-generated pixel texture from `PixelTextures` (tiled, nearest filtering) on a plane under the stack, lit warmly. Keep the camera as it is (fixed angle; GDD §11 forbids camera rotation). Do not add post-processing beyond what the street already uses.
3. **Pogs:** the flat grey pog colour stays for now. Pog face art is a later phase. Only if it is trivial, tint the pog edge or top so the stack reads as pogs. Do not add pog face art.
4. **The slam meter and aim reticle** (`SlamInput`) get the palette: the same sizes and legibility as now, but drawn from the shared palette rather than white-on-black. It must stay easy to read and easy to hit.
5. **Controller and keyboard:** every focus, `ui_accept` and `ui_cancel` behaviour stays exactly as it is. Controller A still maps to `ui_accept`.
6. The tuning panel (F-key debug panel) may keep its default look. It is a dev tool.

## Rules to keep
- Do not rename or remove nodes the controller or the tests reach by path or unique name (`%Less`, `%AutoPick`, `%Confirm`, `%Bato`, `UI/Menu/Panel/Box/Title`, and so on). Add nodes freely.
- Static typing everywhere. Tabs. English UI text. No new cut-list features (GDD §11).
- No magic numbers in match code. Look constants may be named constants in the UI scripts.

## Tests
- `tests/run.sh` must stay green. The existing `tests/test_match.gd` and the UI and stack tests must still pass.
- Add `tests/test_match_style.gd`: the match scene instantiates; the menu, stake picker and hand picker each carry the street theme (or `match_theme`); the backdrop node exists; a story match can still be set up and `_challenge` still builds its buttons. Tests run synchronously, so no `await`.

## Visual check (required)
Use the **godot-visual-verification** skill at 1280x720. A temporary driver sets `SceneFlow.current_npc = SceneFlow.npc_data(&"rival_1")` after `GameState.new_game("Test")`, then captures: the pre-match menu, the stake picker, the hand picker, a slam in progress (aim and power), and the result menu. Compare against a street menu: do they feel like one game? Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the five screens above are checked on screen, and the PR says what changed and what you saw. Do not merge.
