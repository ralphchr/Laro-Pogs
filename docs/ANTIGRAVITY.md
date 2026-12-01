# Continuing Laro, Pogs! in Antigravity

The owner (Ralph) is low on Claude usage, so Antigravity (Gemini agents) continues the work for now. This file is the paste-in prompt and the working rules. [PROGRESS.md](PROGRESS.md) tracks phase/milestone completion at a glance; [HANDOFF.md](HANDOFF.md) holds the detailed history; [../CLAUDE.md](../CLAUDE.md) holds the code rules (they apply to every agent, whatever the tool).

## Prompt to paste into Antigravity

```
You continue my game Laro, Pogs! in C:\Users\Ralph\Documents\Laro, Pogs! (GitHub: ralphchr/Laro-Pogs),
a single-player Godot 4.6.2 game (statically typed GDScript). A Claude Code session works on the same
repo at the same time on a different task, so stay strictly inside your task's files.

READ FIRST: AGENTS.md, docs/ANTIGRAVITY.md (all of it), CLAUDE.md, docs/PHASE5.md (Task B), docs/HANDOFF.md.
Run `git fetch && git checkout main && git pull` first.

YOUR TASK: Phase 5 Task B2 "areas and finale" in docs/PHASE5.md, branch fix/qa-areas. Play the game
through its real UI with real input events (a temporary autoload driver, --write-movie frames you read
yourself; never commit the driver or an edited project.godot): every area and its NPCs, one match per
house rule (TWO_SLAMS, MISS_HANDS_STACK, DOUBLE_STACK, CHOOSE_TOP, TWO_SLAMS_MISS_HANDS,
DOUBLE_CHOOSE_TOP), the fiesta tournament start to finish, the ending, and the plaza's and school
yard's ambient street-game groups on screen. Write docs/QA-areas.md (what you ran, findings by
severity with repro steps, what you fixed, what you could not check). Fix bugs only in the files your
half owns (table in docs/PHASE5.md), each with a regression test in tests/test_qa_areas*.gd.

HOW TO WORK (same rules as the Claude side, strict):
- Use MULTIPLE AGENTS: in the Manager view, split your task into parallel agents (e.g. one per pair
  of areas, one for the house-rule matches, one for the tournament and ending), each in its own
  worktree. Combine their work on fix/qa-areas yourself.
- Commit in GROUPS: a few meaningful commits (e.g. "QA report", "fixes in the court and yard",
  "regression tests"), conventional messages. Not one commit per file, not one giant commit.
- NO AI ATTRIBUTION, ever: no Co-Authored-By line (Gemini, Claude or any AI) in any commit, and no
  "Generated with" footer in the PR. Turn it off if your tool adds one. Check before pushing.
- Never commit to main. Push fix/qa-areas, open a PR with `gh pr create --base main`, wait for green
  CI, then STOP: the Claude Code session reviews and rebase-merges it. Never squash, never force-push.
- Test before every commit:
  GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
- All on-screen text English; text painted into the world stays Tagalog. Never commit the INKORIA
  font (assets/fonts/local/). Never export the game or touch itch.io. Never edit docs/GDD.md.
- Edit files as UTF-8. Ask me before downloads or anything hard to undo.
- When done, report the PR URL and the findings by severity.
```

## State (2026-12-01)
- **Phases 1–5 are merged on `main`** (tests green, CI green, no open PRs, zero open severe/high QA bugs):
  - the match (slam, rules, 3D stack) and the vertical slice
  - phase 3 content: 7 areas, 6 rivals, the fiesta tournament, the ending, post-game rematches, 73 pog designs in 7 album sets
  - phase 4 polish & balance: code-drawn pog faces, placeholder sounds with a music player, pause and settings menus, slam feel, **all text in English**, INKORIA font support, playthrough balance report + applied fiesta/rival/post-game tuning (`docs/BALANCE.md`), outdoor junk, HUD backdrop, Tagalog exit signs, dialogue balloon overflow fix, and export setup
  - phase 5 completion (#71–#79): How to play + Credits + first-time hints, background ambient street games (`sipa`, `holen`, `patintero`, `teks`), and full real-input QA across core path (`docs/QA.md`) and areas/house rules/tournament/ending (`docs/QA-areas.md`) with all severe/high/moderate/low follow-up bugs fixed
- **Nothing has been exported** and no itch.io page exists. The owner said not to export yet.
- **Nobody has hand-played the full game or listened to the placeholder audio yet.** Only scripted real-input visual runs and simulated playthroughs.

## What to do now (no owner decision needed)
All Phase 5 tasks and QA follow-ups are complete. Remaining work waits on the owner's decisions below (or a hand playthrough by the owner).

## Wait for the owner (do not start these)
- **Remaining balance ideas** from `docs/BALANCE.md` (replaying ties, renewable junk, blind pack pricing; fiesta/stakes/post-game tuning is already applied).
- The **provisional** house rules (rivals 5 and 6, all post-game rules), the rivals' and Kagawad Liza's names and looks, the code-drawn pog faces, crouched ambient sprites, and the placeholder sounds. The owner supplies real art, recorded slam sounds and music later.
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
