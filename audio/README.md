# Audio files

Drop your files in here with these exact names (all lower case). The game picks them up on the next
run; no code changes. Open the project in the Godot editor once, so it imports them.

## Sound effects: `audio/sfx/`

Each can be `.ogg` or `.wav`. If both exist, the `.ogg` is used. Without a file, the game plays a
**PROVISIONAL** placeholder made in code (`scripts/audio/sfx_synth.gd`).

| File | Plays when | Placeholder |
|---|---|---|
| `slam.ogg` / `slam.wav` | the slammer hits the stack: **the most important sound** (GDD §8) | low thud with a cardboard snap |
| `flip.ogg` / `flip.wav` | a slam flips pogs face-up | light flutter |
| `win_pog.ogg` / `win_pog.wav` | a slam wins pogs | bright tick |
| `ui_move.ogg` / `ui_move.wav` | the keys or d-pad move between buttons | very soft click |
| `ui_confirm.ogg` / `ui_confirm.wav` | a button is pressed | soft click |
| `ui_back.ogg` / `ui_back.wav` | a menu is closed or left | soft, lower click |
| `pickup.ogg` / `pickup.wav` | junk is picked up | two-note chime, rising |
| `buy.ogg` / `buy.wav` | something is bought at the sari-sari store | three-note chime, rising |

Every play is pitched up or down a little (up to 6%), so one recording per sound is enough. Trim
silence from the start of a file, or the sound will lag behind the picture.

## Music: `audio/music/`

`.ogg` only. Tracks loop and crossfade. A missing track is silence: there is no placeholder music.

| File | Plays on |
|---|---|
| `title.ogg` | the title screen |
| `street.ogg` | the street and every other area except the plaza |
| `match.ogg` | a match |
| `fiesta.ogg` | the plaza (fiesta) |

Use music you have the rights to (royalty-free, AI-generated or commissioned).
