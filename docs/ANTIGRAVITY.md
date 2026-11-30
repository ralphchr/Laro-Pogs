# Continuing Laro, Pogs! in Antigravity

The owner (Ralph) is low on Claude usage, so Antigravity (Gemini agents) continues the work for now. This file is the paste-in prompt and the working rules. [HANDOFF.md](HANDOFF.md) holds the detailed history; [../CLAUDE.md](../CLAUDE.md) holds the code rules (they apply to every agent, whatever the tool).

## Prompt to paste into Antigravity

```
You continue my game Laro, Pogs! in C:\Users\Ralph\Documents\Laro, Pogs! (GitHub: ralphchr/Laro-Pogs).
It is a single-player Godot 4.6.2 game (statically typed GDScript) about 1990s Filipino pogs played
"for keeps". Read, in this order: AGENTS.md, docs/ANTIGRAVITY.md (all of it), CLAUDE.md,
docs/HANDOFF.md (Status and Next steps), docs/GDD.md. Then do "What to do now" in docs/ANTIGRAVITY.md.

Work on your own. Ask me only when a task needs an owner decision (listed in docs/ANTIGRAVITY.md);
use the Manager view to run several agents in parallel, each on its own branch. Follow every rule in
"Rules" in docs/ANTIGRAVITY.md, especially: no AI attribution in any commit or PR, commit in groups,
never commit to main, never export the game, never commit the font. Before you stop, update the
Status section of docs/HANDOFF.md through a PR you merge.
```

## State (2026-11-30)
- **Phases 1–4 of the plan are merged on `main`** (313 commits, tests green, CI green, no open PRs):
  - the match (slam, rules, 3D stack) and the vertical slice
  - phase 3 content: 7 areas, 6 rivals, the fiesta tournament, the ending, post-game rematches, 73 pog designs in 7 album sets
  - phase 4 polish: code-drawn pog faces, placeholder sounds with a music player, pause and settings menus, slam feel, **all text in English**, the owner's INKORIA font, a whole-game playthrough test with a balance report, and export setup
- **Nothing has been exported** and no itch.io page exists. The owner said not to export yet.
- **Nobody has hand-played the full game yet.** Only scripted and simulated runs.

## What to do now (no owner decision needed)
Run these as separate agents on separate branches, each ending in a PR.
1. **Dialogue box overflow.** The balloon (`scenes/npc/balloon.tscn`, `scripts/npc/dialogue_balloon.gd`) has a fixed height; with the enlarged INKORIA text, a line longer than two rows would overflow the screen. Make the balloon grow upward or scroll, and check the longest lines in `dialogue/*.dialogue`.
2. **On-screen sign-off of what nobody has seen.** With the "Looking at the game" method below, look at the tournament board, a tournament match result and the ending, with INKORIA's larger text, and fix any clipping or overflow you find. Also look at the bag's Sets section, the court with Rina, and the school yard with Maricel. Fix small problems in the same PRs; list bigger ones in HANDOFF.
3. **Housekeeping.** Remote branches `feat/creek` and `feat/plaza-finale` are heads of closed PRs and safe to delete once you've confirmed their commits are on `main` (`git log origin/main..origin/<branch>` shows only the rebased duplicates).

## Wait for the owner (do not start these)
- **Balance changes** from `docs/BALANCE.md` (fiesta fee or field, minimum stakes, a harder post-game, replaying ties, renewable junk). Ask which to apply; the fiesta grind matters most.
- The **provisional** house rules (rivals 5 and 6, all post-game rules), the rivals' and Kagawad Liza's names and looks, the code-drawn pog faces and the placeholder sounds. The owner supplies real pog art, recorded slam sounds and music later.
- **Exporting** the game (`tools/export.sh`) and **publishing** on itch.io.
- Anything in GDD §11 (the cut list).

## Rules
1. **Git:**
   - Never commit to `main`. Branch `feat/<thing>` (or `fix/`, `docs/`) → push → `gh pr create --base main` → wait for green CI → `gh pr merge <n> --rebase --delete-branch`. **Never squash**, never force-push `main`.
   - **Commit in groups:** a few meaningful commits per branch, each a coherent group of related changes, conventional messages (`feat(ui): …`). Not one commit per file, and not one giant commit.
   - **No AI attribution, ever.** No `Co-Authored-By` line of any kind (Gemini, Claude, any AI) in a commit, and no "Generated with …" footer in a PR. If your tool adds one by default, turn it off or remove it before pushing. The owner removed Claude from the contributors list once and wants it that way.
   - Wait on the CI run itself, not on `gh pr checks --watch`: `gh run list --branch <b> --limit 1 --json databaseId`, then `gh run watch <id> --exit-status`.
2. **Tests before every commit:**
   ```bash
   GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
   ```
   A red run is never merged. Tests run in `--script` mode before the scene tree starts: no `await`.
3. **Code:** the conventions in `CLAUDE.md` (static typing everywhere, tabs, no magic numbers in match code, stack index 0 = top, all match enums in `MatchEnums`, GDD §11 cut list forbidden). Edit text files as UTF-8. Only `GameState` and `SceneFlow` change game state from UI and dialogue.
4. **Language:** all text is **English**; keep a Tagalog word only if it has no real English equivalent or is a name (list in `docs/tasks/phase4-english.md`). **Text painted into the world (signs, graffiti, store labels, posters, banners) stays Tagalog.**
5. **Font:** the owner's INKORIA font (`assets/fonts/local/INKORIA.ttf`) is **personal use only**. It is git-ignored and must never be committed, pushed or put in an export. The game uses it only when the file exists (`scripts/ui/font_setup.gd`). A public or paid release needs the author's permission or another font.
6. **Never export** (`--export-*`, `tools/export.sh`) and never create or upload to itch.io until the owner says so.
7. **Looking at the game:** run Godot windowed with the `*_console.exe`, `--write-movie <dir>/x.png --fixed-fps 10 --quit-after <frames>`, driven by a temporary autoload script (back up `project.godot`, add the autoload, restore it, delete the script and its `.uid`). Read the PNGs yourself. **Never commit a driver or a modified `project.godot`.**
8. **Downloads and anything hard to undo** (new dependencies, deleting branches the owner may need, force-pushes): ask first.
9. **Keep `docs/HANDOFF.md` current:** update its Status and Next steps through a PR whenever the state changes. The owner switches tools and accounts often.

## Where things are
- `scripts/core/` data types, `scripts/state/` (`GameState`: economy, save), `scripts/rules/` (match rules, bracket), `scripts/flow/` (`SceneFlow`, `World`), `scripts/match/` (match scene logic), `scripts/overworld/` and `scripts/art/` (areas and code-drawn art), `scripts/screens/` and `scripts/menus/`, `scripts/audio/`, `data/` (NPCs, opponents, areas), `dialogue/` (Dialogue Manager files), `tests/`.
- Briefs of everything built so far: `docs/tasks/`. Plans: `docs/PHASE3.md`, `docs/PHASE4.md`. Balance numbers: `docs/BALANCE.md`. Release draft: `docs/ITCH.md`.
