# Phase 4 plan: polish and release (GDD §10)

The GDD is the law; §11 is the cut list. Phase 3 (content) passed its check on 2026-11-30: tests green, all six rivals, seven areas, the tournament, the ending and the post-game merged, every area seen on screen.

**Standing rule from the owner:** when a phase is done, check it and continue to the next phase without asking. Owner-only choices get a clearly marked **PROVISIONAL** placeholder and go in `docs/HANDOFF.md`'s "owner decides" list; they don't block work.

## Waves
| Wave | What | Briefs |
|---|---|---|
| **A: look, sound, menus** (now) | Pog face art drawn in code, as a PROVISIONAL stand-in for the GDD's AI-made and curated faces. Audio: the bus layout, placeholder sound effects made in code, and a music player for files the owner adds (GDD §8: real pog recordings and royalty-free music come from the owner). A pause menu with settings (volumes, fullscreen) and quit to title. | `phase4-pog-faces.md`, `phase4-audio.md`, `phase4-pause-menu.md` |
| **B: feel and release** | Game feel on the slam (hit-stop, a small shake, particles), with no change to outcomes. A full-game balance pass and a scripted playthrough test from the title to the ending. A Windows export preset and an itch.io-ready build (the export templates are a download, so ask the owner first). | written when wave A is merged |

## What the owner supplies (not blocking)
- Real pog face art (GDD §7). The code faces read `PogData.face_texture`, so real art drops in.
- Recorded slam sounds and royalty-free music (GDD §8). `Audio` uses files in `audio/sfx/<id>.ogg` and `audio/music/<track>.ogg` when they exist, and falls back to the placeholders.
