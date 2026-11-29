# Task: feat/pog-catalogue (phase 3, wave 2)

**Branch:** `feat/pog-catalogue` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §5, `docs/PHASE3.md`, `scripts/core/pog_data.gd`, `scripts/core/slammer_data.gd`, `scripts/state/pog_catalogue.gd`, `scripts/state/game_state.gd` (bag, album, `move_to_album`, slammers, blind packs, `_SHOP_SLAMMERS`, save), `scripts/state/tournament.gd` (the prize pog and slammer), `scripts/screens/bag_screen.gd`, `scenes/screens/bag_screen.tscn`, `tests/test_state*.gd`, `tests/test_screens*.gd`, this brief.
**You own:** `scripts/state/pog_catalogue.gd`, `scripts/state/album_sets.gd` (new), `scripts/screens/bag_screen.gd`, `scenes/screens/bag_screen.tscn`, `tests/test_catalogue*.gd`, `tests/test_album*.gd`, and **small additive edits** to `scripts/state/game_state.gd` for the hooks below. Another agent (`feat/rival-2`) also makes a small additive edit to `game_state.gd` (a `current_area` field and its save entry): keep your edits in separate regions, rebase onto the latest `main` before your PR, and do not reformat or reorder existing code. Do not edit `scripts/core/`.

## Build (GDD §5)
1. **The catalogue grows to 60–100 designs** (aim for about 72) in `PogCatalogue`. Keep the four rarities and the existing 16 designs and their ids (saves refer to them). A suggested spread: about 36 common, 20 uncommon, 12 rare, 4 legendary. Designs are 90s Filipino things a kid would know: vehicles, food and sorbetes, street games, nature and animals, fiesta, home and school. **No real brands, real people or franchise characters.** A pog is `[id, name, rarity, face colour]` for now: pog face art is a later phase.
2. **Album sets.** `AlbumSets` (`class_name AlbumSets`, `RefCounted`): about 6 themed sets of 6–12 designs each (for example transport, food, folk games, nature, fiesta, legends). Each set has an id, a name and a reward. Rules:
   - A set is complete when the **album** (not the bag) holds at least one pog of every design in the set.
   - The reward is given **once**, automatically, when the last design lands in the album. Remember it with a flag `set_<id>` so it cannot be given twice, and so a load does not repeat it.
   - Rewards: a slammer for 2–3 of the sets (GDD §5: 6–8 slammers in total, bought or won; the shop has 3 and the tournament prize is 1, so add **2–3** here, with distinct stats, none better than the champion's `pamato_ng_kampeon`), and for the other sets a small gift of pogs into the bag (say what you chose and why in the PR). Rewards must never be randomly drawn.
   - The tournament's prize pog `hari_ng_fiesta` belongs to the legends set (it is not in the shop or blind packs, so that set is finished after the fiesta). Make `AlbumSets` know it without adding it to the blind-pack tables.
3. **Hooks in `GameState`:** after a pog moves to the album (`move_to_album`, and the tournament prize going into the album), check for completed sets and grant rewards, emitting `changed`. Provide `GameState.set_progress(set_id) -> Vector2i` (have, need) and `completed_sets()`. A message for the player ("Set complete: <name>! You got <reward>.") must reach the screen: return it from the hook or keep a `last_set_message` the bag screen shows once.
4. **The bag screen** gets a "Sets" section: each set with its progress (e.g. "Transport 5/8") and a marker when done. Same cream theme (`screens_theme.tres`), controller and keyboard friendly (no new focus traps), and no layout that pushes the existing bag, album and slammer lists off screen at 1280x720 (scroll if needed).
5. **Economy sanity:** blind packs and NPC stakes pick from the whole catalogue by rarity. Check that more designs does not make the odds or the values different (rarity odds are unchanged) and that finishing a set takes real effort across the story, not one lucky pack.
6. **Save:** nothing new is needed beyond the flags and the pogs themselves. An old save still loads.

## Tests
- Catalogue: 60–100 designs, unique ids, the rarity counts, every old id still exists, every set's designs exist, no design is in two sets (or say why), colours parse.
- Album sets: completing a set grants its reward once; moving pogs back to the bag does not take it away or grant it twice; a save and load does not repeat the reward; progress counts only the album; a set with a missing design is not complete.
- Slammers: the total a full game can own is 6–8 and ids are unique.
- Bag screen: instantiates and shows the sets (a screens test), and does not break the existing screens tests.

Use a seeded `RandomNumberGenerator` wherever there is randomness. Tests run synchronously.

## Visual check (required)
Use the **godot-visual-verification** skill: open the bag screen with a mid-way album and with one set just completed, at 1280x720. Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the bag screen was checked on screen, the PR lists every design by set and rarity (so the owner can review the names) and explains the rewards, and CI is green. Open the PR; do not merge.
