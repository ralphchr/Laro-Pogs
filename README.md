# Laro, Pogs!

A single-player, 2.5D pixel-art game about a 1990s Filipino summer vacation: walk the barangay, challenge kids to pogs **for keeps**, beat six rivals, and win the fiesta tournament.

- Design: [docs/GDD.md](docs/GDD.md)
- Rules for AI agents: [CLAUDE.md](CLAUDE.md)
- Picking up the work in a new session: [docs/HANDOFF.md](docs/HANDOFF.md)
- Engine: Godot 4.6.2 (GDScript)

Run the tests:

```bash
GODOT=/path/to/godot bash tests/run.sh
```

## Build

Godot 4.6.2's export templates are installed, and `export_presets.cfg` has one preset, "Windows Desktop" (x86_64, `.pck` embedded in the `.exe`, no code signing). **The game has not been exported yet.** When the owner decides, run:

```bash
GODOT=/path/to/godot_console.exe bash tools/export.sh
```

It writes `build/windows/LaroPogs.exe` (git-ignored) and stops with an error if the templates are missing. The draft itch.io page is in [docs/ITCH.md](docs/ITCH.md).
