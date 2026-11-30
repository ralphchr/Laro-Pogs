# Phase 4 plan: polish and release (GDD §10)

The GDD is the law; §11 is the cut list. Phase 3 (content) passed its check on 2026-11-30: tests green, all six rivals, seven areas, the tournament, the ending and the post-game merged, every area seen on screen.

**Standing rule from the owner:** when a phase is done, check it and continue to the next phase without asking. Owner-only choices get a clearly marked **PROVISIONAL** placeholder and go in `docs/HANDOFF.md`'s "owner decides" list; they don't block work.

## Waves
| Wave | What | Briefs |
|---|---|---|
| **A: look, sound, menus** (done, merged: PRs #42–#44) | Pog face art drawn in code, as a PROVISIONAL stand-in for the GDD's AI-made and curated faces. Audio: the bus layout, placeholder sound effects made in code, and a music player for files the owner adds (GDD §8: real pog recordings and royalty-free music come from the owner). A pause menu with settings (volumes, fullscreen) and quit to title. | `phase4-pog-faces.md`, `phase4-audio.md`, `phase4-pause-menu.md` |
| **B: feel and release** (now) | Game feel on the slam (`phase4-slam-feel.md`). A whole-game playthrough test and a balance report, with no balance changes (`phase4-playthrough.md`). A Windows export and an itch.io-ready build: **waits for the owner's OK to download Godot's export templates** (about 1 GB). | `phase4-slam-feel.md`, `phase4-playthrough.md`; export brief after the OK |

## What the owner supplies (not blocking)
- Real pog face art (GDD §7). The code faces read `PogData.face_texture`, so real art drops in.
- Recorded slam sounds and royalty-free music (GDD §8). `Audio` uses files in `audio/sfx/<id>.ogg` and `audio/music/<track>.ogg` when they exist, and falls back to the placeholders.
