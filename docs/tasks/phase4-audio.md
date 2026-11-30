# Task: feat/audio (phase 4, wave A)

**Branch:** `feat/audio` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §8, `docs/PHASE4.md`, `scripts/audio/audio.gd` (the contract), `default_bus_layout.tres`, the `audio-design` skill if available, the files where calls go (below), this brief.
**You own:** `scripts/audio/`, `audio/` (new folder; a `README.md` saying where the owner puts files), `tests/test_audio*.gd`, and **one-line `Audio.play_sfx` / `Audio.play_music` calls** in: `scripts/match/match_controller.gd`, `scripts/stack/stack_view.gd`, `scripts/screens/menu_screen.gd`, `scripts/overworld/junk_pickup.gd`, `scripts/flow/world.gd`, `scripts/title/title.gd`. Other agents edit `stack_view.gd`, `menu_screen.gd` and `world.gd` at the same time: add only call lines, and rebase onto the latest `origin/main` before your PR. Don't touch `scripts/core/` or `project.godot`.

## Build
GDD §8: the slam's *thwack* matters most. Real recordings and royalty-free music come from the owner later, so this branch makes it all work with **placeholders made in code**.

1. **`Audio` (fill in the stub, keeping its API):**
   - A small pool of `AudioStreamPlayer`s on the `SFX` bus, and two players on the `Music` bus for crossfades.
   - Each id loads `res://audio/sfx/<id>.ogg` or `.wav` if it exists. Otherwise it uses a short **sound synthesized in code** (`AudioStreamWAV` built from generated samples):
     - slam: a punchy low thud with a cardboard snap
     - flip: a light flutter
     - win_pog: a bright tick
     - UI sounds: soft clicks
     - pickup and buy: small chimes
   - Slight random pitch per play, so repeats don't sound robotic.
   - Music plays `res://audio/music/<track>.ogg` if present, else silence. **No generated music.**
   - Volumes: `set_bus_volume` and `bus_volume`, linear to decibels.
2. **Calls:**
   - Matches:
     - the slam lands: `SFX_SLAM`
     - pogs flip: `SFX_FLIP`
     - a pog is won: `SFX_WIN_POG`
   - UI:
     - menu buttons: confirm and back
     - focus changes: move, if cheap
   - Junk pickups: `SFX_PICKUP`. Buying in the shop: `SFX_BUY`.
   - Music:
     - the title: `MUSIC_TITLE`
     - the street and areas: `MUSIC_STREET`
     - a match: `MUSIC_MATCH`
     - the plaza: `MUSIC_FIESTA`
   - Keep each call one line, and never let a sound decide anything.
3. **`audio/README.md`:** the exact file names the owner can drop in to replace each placeholder.

## Tests (`tests/test_audio*.gd`)
- Every SFX id makes a non-empty stream.
- A missing music file plays nothing and logs no error.
- `set_bus_volume(…, 0.5)` reads back about 0.5.
- An unknown id does nothing.

Tests run synchronously. No `await`.

## Check (required)
Run a match and the street windowed with a temporary driver (godot-visual-verification skill), and confirm from the log that the sounds play with no errors. Describe how each placeholder sounds in the PR. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit in groups: a few meaningful commits per branch, each a coherent group of related changes, with conventional messages; not one per file. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR. Never force-push.

## Done when
`tests/run.sh` is green, the sounds play without errors, the PR lists every call site and is marked PROVISIONAL for the sounds, and CI is green. Do not merge.
