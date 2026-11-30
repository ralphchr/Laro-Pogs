# Task: feat/pog-faces (phase 4, wave A)

**Branch:** `feat/pog-faces` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §5 and §7, `docs/PHASE4.md`, `scripts/core/pog_data.gd` (`face_texture`, `color`, `rarity`), `scripts/state/pog_catalogue.gd` and `scripts/state/album_sets.gd` (the 72 designs and their sets), `scripts/art/pixel_textures.gd` (palette and helpers), `scripts/stack/stack_view.gd` and `scripts/stack/pog.gdshader`, `scripts/screens/menu_screen.gd` (`pog_chip`), this brief.
**You own:** `scripts/art/pog_faces.gd` (new), `scripts/stack/` and `scenes/stack/` (only to show the face), `scripts/screens/menu_screen.gd` (only `pog_chip`, to show the face), `tests/test_pog_faces*.gd`. `feat/audio` adds one-line sound calls to `stack_view.gd` and `menu_screen.gd` at the same time: keep your edits to the face parts, and rebase onto the latest `origin/main` before your PR. Don't touch `scripts/core/` or `scripts/state/`.

## Build
Pogs are flat coloured discs today. Give every design a face, **drawn in code** like the rest of the game's art. This is a **PROVISIONAL** stand-in: the GDD wants AI-made faces curated by the owner, and those will replace these through `PogData.face_texture`.

- **`PogFaces.texture_for(pog: PogData) -> Texture2D`**: a 32×32 pixel-art face, cached by design id.
  - A simple motif per design that matches its name and set (jeepney, parol, carabao, halo-halo, sipa, and so on). Where a motif per design is too much, use one motif per set, varied by colour and small details from the id.
  - A round rim coloured by rarity. Rare and legendary get a subtle shine (a few highlight pixels, or an animated sheen in the shader).
  - The game's palette, a 1 px outline, readable at small sizes. **No real brands, logos or characters.**
- **Real art wins:** if `pog.face_texture` is set, use it as is.
- **Stack view:** the top face of each pog shows its face texture when face-up (`pog.gdshader`); face-down keeps the plain back.
- **Bag and shop chips:** `MenuScreen.pog_chip` shows the face instead of a flat swatch.

## Tests (`tests/test_pog_faces*.gd`)
- Every catalogue design and the tournament prize get a 32×32 texture.
- Two different designs give different images.
- The same design gives the cached texture.
- A pog with `face_texture` set gets that texture back.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill:
- a grid of all faces (one temporary scene)
- the stack demo with flipped pogs
- the bag screen

Look at them at real size. Never commit the driver, the temporary scene or a modified `project.godot`.

## Owner's git rules (strict)
Commit in groups: a few meaningful commits per branch, each a coherent group of related changes, with conventional messages; not one per file. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR. Never force-push.

## Done when
`tests/run.sh` is green, the faces were checked on screen, the PR shows how motifs map to sets and is marked PROVISIONAL, and CI is green. Do not merge.
