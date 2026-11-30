# Task: feat/export-setup (phase 4, wave B)

**Branch:** `feat/export-setup` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §1 and §9, `docs/PHASE4.md`, `project.godot`, `README.md`, the `godot-export` and `itch-publish` skills if available, this brief.
**You own:** `export_presets.cfg` (new), `tools/` (new), `docs/ITCH.md` (new), the `.gitignore` line for `build/`, and a short "Build" section in `README.md`. Don't touch game code, `project.godot` or `scripts/`.

**The owner said: do NOT export the game yet.** This branch only prepares the export. Never run `--export-release`, `--export-debug` or `--export-pack`, and never produce a `.exe` or `.pck`.

## Build
**The owner approved downloading Godot 4.6.2's official export templates** (about 1 GB).
- Get `Godot_v4.6.2-stable_export_templates.tpz` from the official Godot release on GitHub (`github.com/godotengine/godot/releases/tag/4.6.2-stable`), into a new, empty scratch directory outside the project.
- The `.tpz` is a zip. Extract its `templates/` contents to `%APPDATA%\Godot\export_templates\4.6.2.stable\`.
- Run nothing from it. Confirm the Windows templates (`windows_release_x86_64.exe` and `windows_debug_x86_64.exe`) are there, and report the folder size.

1. **`export_presets.cfg`:** one preset "Windows Desktop", x86_64, the `.pck` embedded in the `.exe`. Export path `build/windows/LaroPogs.exe`. Product name "Laro, Pogs!". No code signing. Write it so the editor and the command line both accept it; checking that Godot loads the project with it (`--headless --import`, tests green) is enough. **Don't export.**
2. **`tools/export.sh`:** the future one-command export (`--headless --export-release "Windows Desktop" build/windows/LaroPogs.exe`), using the `GODOT` variable as `tests/run.sh` does. It fails loudly if the templates are missing, and has a comment at the top: *"Run only when the owner says to export."* **Don't run its export line.** You may test only the missing-templates check, by pointing it at an empty templates folder before the export line runs. Add `build/` to `.gitignore`.
3. **`docs/ITCH.md`:** a draft itch.io page for the owner to paste:
   - title, short tagline, a description (the pitch from GDD §1 in plain words)
   - controls (keyboard and controller)
   - what's provisional (code-made faces and sounds)
   - a list of screenshots to take
   - **Create no itch.io account or page, and upload nothing.**
4. **`README.md`:** a short Build section: the templates are installed, the preset exists, and the export runs with `tools/export.sh` when the owner decides.

## Tests
`tests/run.sh` stays green with `export_presets.cfg` present. Say in the PR how you checked the missing-templates failure without exporting.

## Owner's git rules (strict)
Commit in groups: a few meaningful commits per branch, each a coherent group of related changes, with conventional messages; not one per file. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR. Never force-push. Never commit the templates, `build/`, or any exported file.

## Done when
The templates are installed, the preset and script are in the PR, nothing was exported, `tests/run.sh` is green, and CI is green. Do not merge.
