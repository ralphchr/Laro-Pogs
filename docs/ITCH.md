# itch.io page draft

For the owner to paste. **Nothing here has been created or uploaded:** no itch.io account, no page, no build. The game has not been exported (see the Build section of the README).

## Before a public or paid release

- **The interface font INKORIA is personal-use only.** It is not in the repo (`assets/fonts/local/` is git-ignored) and `export_presets.cfg` leaves it out of the export, so a build falls back to Godot's default font. Publishing or selling a build that includes INKORIA needs the author's permission, or another font. To make a personal build that has it, remove `assets/fonts/local/*` from the preset's exclude filter first.
- The faces and sounds are provisional, made in code (see below). The real art and recordings are the owner's to supply.

## Title

Laro, Pogs!

## Tagline

Walk the barangay, slam for keeps, win the fiesta tournament.

## Short description (the card text)

A single-player pixel-art game about a 1990s Filipino summer vacation, played one pog slam at a time.

## Description

It's summer vacation in a barangay in the 1990s. You walk the neighborhood, talk to the residents, and challenge kids to a game of pogs, **for keeps**.

You play with your own pogs, so every match risks something: win and the pogs you flip are yours, lose and they go to the other kid. Build your collection, fill the album, and beat the six rivals who each own a corner of the barangay and play by their own house rules. Then take on the fiesta tournament.

- **The slam is the game.** Two presses: lock the aim, then stop the power meter on the sweet spot. Skill sets the odds, luck decides within them.
- **Pogs are the only money.** Trade junk to the magbobote, open blind packs at the sari-sari store, and buy or win new slammers.
- **A lived-in barangay.** Seven areas to explore, from the street and the basketball court to the creek, the alley and the barangay hall.
- **3 to 5 hours** for one run, then free roam: rematch the rivals on harder house rules and finish the album.

Single-player. Windows. Keyboard, mouse or controller. One save slot (autosaves after every match and every area change).

## Controls

| Action | Keyboard and mouse | Controller |
|---|---|---|
| Move | WASD or arrow keys | Left stick or D-pad |
| Talk, use, confirm | E, Space or Enter | A |
| Slam (lock the aim, then stop the power meter) | Left click, Space or Enter | A |
| Open the bag and album | I or Tab | Y |
| Zoom the street camera | Mouse wheel, or Z and X | Right and left shoulder buttons |
| Pause menu (volumes, fullscreen, quit to title) | Esc | Start |
| Back out of a screen | Esc | B |

## What's provisional

- **Pog faces** are drawn in code as stand-ins for the final art.
- **Sound effects** are made in code. The real recorded slam sounds and the music are still to come (the game plays files dropped into `audio/` when they exist).
- Everything else, including the music slot, may change before a final release.

## Screenshots to take

1. A match close-up at the moment of a slam: the stack mid-scatter, pogs flipping.
2. The aim circle drifting over the stack (first press).
3. The power meter near the sweet spot (second press).
4. The street at golden hour with the player and the sari-sari store.
5. A dialogue with a rival (rival 1 or 2), balloon on screen.
6. The stake picker, showing the pogs chosen from the Playing bag.
7. The album screen with a set partly filled in.
8. The sari-sari store menu.
9. A different area with its own surface and mood: the creek, the alley or the barangay hall.
10. The fiesta plaza at night with the tournament bracket.
11. The title screen.

Tips: 1280x720 or larger, nearest-neighbor scaling, no UI debug panels. Pick one as the cover image (itch.io recommends 630x500).

## Page settings to choose

- Kind of project: Downloadable. Platform: Windows.
- Genre: Card game, or Adventure. Tags: pixel art, singleplayer, 2.5D, Filipino, nostalgia, controller.
- Pricing: owner's call. See the font note above before charging.
