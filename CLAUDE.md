# Laro, Pogs! — rules for AI agents

## Read first
- **[docs/GDD.md](docs/GDD.md) is the law.** Build only what it describes. Its §11 cut list is forbidden: never add those features, not even "for later".
- **Status:** Phases 1–5 are complete on `main`; remaining work waits on owner decisions/assets in [docs/PROGRESS.md](docs/PROGRESS.md) and [docs/HANDOFF.md](docs/HANDOFF.md). Build only your task. Art and sound made in code are PROVISIONAL stand-ins for the owner's own (GDD §7–§8).
- Your task brief, if you were given one, is in [docs/tasks/](docs/tasks/). It names the files you own.
- **Using Antigravity or another non-Claude tool?** Start with [AGENTS.md](AGENTS.md) and [docs/ANTIGRAVITY.md](docs/ANTIGRAVITY.md): same rules, plus a paste-in prompt.
- **Coordinating session** (not a branch agent)? Start with [docs/HANDOFF.md](docs/HANDOFF.md) and keep its Status section current: the owner switches Claude accounts often.

## Tech
- Godot **4.6.2**, GDScript, Forward+. No C#, no plugins or addons unless the GDD names them.
- **Static typing everywhere.** Untyped declarations are compile errors (`debug/gdscript/warnings/untyped_declaration=2`). `:=` inference is fine. Type loop variables: `for pog: PogData in stack:`.
- Local Godot (Windows): `C:\Users\Ralph\Downloads\Godot_v4.6.2-stable_win64.exe\Godot_v4.6.2-stable_win64_console.exe`

## Test before every commit
```bash
GODOT="/c/Users/Ralph/Downloads/Godot_v4.6.2-stable_win64.exe/Godot_v4.6.2-stable_win64_console.exe" bash tests/run.sh
```
It imports the project, loads every script (parse/type errors fail), runs every `test_*` method in `tests/test_*.gd`, and fails on any `SCRIPT ERROR` in the logs. CI runs the same script on every PR. A red run is never merged.

Tests extend `TestCase` and use `check()` / `check_eq()`. New logic needs tests in `tests/test_<system>.gd`. Pass a seeded `RandomNumberGenerator` into anything random, so tests are deterministic.

## Layout and ownership
| Path | Owner | Notes |
|---|---|---|
| `scripts/core/` | **frozen contracts** | Shared data types and enums. Branches must not edit. |
| `scripts/state/`, `scripts/rules/`, `data/opponents/`, `tests/test_state*.gd`, `tests/test_rules*.gd` | `feat/slice-logic` | `GameState` autoload, economy, save file, house rules. Pure logic. |
| `scripts/art/`, `scripts/overworld/`, `scenes/overworld/`, `tests/test_overworld*.gd` | `feat/overworld` | Street, player, camera, code-generated pixel art, post-processing. |
| `addons/dialogue_manager/`, `dialogue/`, `scripts/npc/`, `scenes/npc/`, `data/npcs/`, `tests/test_npc*.gd` | `feat/npc-dialogue` | Dialogue Manager plugin, NPCs, all dialogue text. |
| `scripts/screens/`, `scenes/screens/`, `tests/test_screens*.gd` | `feat/screens` | Sari-sari, magbobote and bag/album screens. |
| `scripts/flow/`, `scenes/flow/`, `tests/test_flow*.gd` | `feat/flow-world` | `SceneFlow`, and the street with its residents, menus and HUD. |
| `scripts/title/`, `scenes/title/`, `tests/test_title*.gd` | `feat/title` | Title screen: new game and continue. |
| `scripts/match/`, `scenes/match/`, `tests/test_match*.gd` | `feat/match-story` | The match scene, played against an NPC from the street. |
| `scripts/ui/`, `scenes/ui/`, `scripts/stack/`, `scenes/stack/`, `scenes/match/`, `tests/test_match_style*.gd` | `feat/match-style` | Make the match look like the street (theme, backdrop). Small wiring edits in `scripts/match/match_controller.gd` only. Brief: `docs/tasks/int-match-style.md`. |
| `project.godot`, `tests/test_skeleton.gd` | integration | Project settings and contract tests. |
| `docs/GDD.md` | the owner (Ralph) | Never edit. |

**Phase 5 owners (merged; kept for reference):**
| Branch | Owns | Task |
|---|---|---|
| `feat/onboarding` | `scripts/menus/`, `scenes/menus/`, `tests/test_onboarding*.gd`, `tests/test_credits*.gd`, small additive edits to the title, the pause menu and the match controller's hint lines | `docs/PHASE5.md` Task A |
| `feat/ambient-games` | `scripts/overworld/ambient*.gd`, `scripts/art/ambient_textures.gd`, `tests/test_ambient*.gd`, placement lines in the court, yard, alley and plaza builders | `docs/PHASE5.md` Task C |
| `fix/qa-core` | `docs/QA.md`, `tests/test_qa_core*.gd`, core-path & save/load fixes (`scripts/match/`, `scenes/match/`, `scripts/ui/`, `scenes/ui/`, `scripts/stack/`, `scripts/menus/`, `scenes/menus/`, `scripts/title/`, `scenes/title/`, `scripts/state/`, `scripts/flow/`, `scenes/flow/`) | `docs/PHASE5.md` Task B1 |
| `fix/qa-areas` | `docs/QA-areas.md`, `tests/test_qa_areas*.gd`, area/screen/NPC/ending fixes (`scripts/overworld/`, `scripts/art/`, `scenes/areas/`, `scenes/overworld/`, `data/`, `dialogue/`, `scripts/npc/`, `scenes/npc/`, `scripts/screens/`, `scenes/screens/`, `scripts/ending/`, `scenes/ending/`) | `docs/PHASE5.md` Task B2 |
| `fix/qa-match-followups` | `docs/QA-areas.md`, `scripts/match/match_controller.gd`, `scripts/ui/stake_picker.gd`, `tests/test_qa_areas_rules.gd` | `docs/QA-areas.md` follow-up |

**Phase 4, wave B owners (these override the rows above for the files named; each brief lists its exact files):**
| Branch | Owns | Brief |
|---|---|---|
| `feat/english-dialogue-a`, `feat/english-dialogue-b`, `feat/english-ui` | see the table in the brief | `docs/tasks/phase4-english.md` |
| `feat/slam-feel` | `scripts/stack/`, `scenes/stack/`, `tests/test_stack*.gd` | `docs/tasks/phase4-slam-feel.md` |
| `feat/playthrough` | `tests/test_playthrough*.gd`, `docs/BALANCE.md` (no game code or data) | `docs/tasks/phase4-playthrough.md` |
| `feat/export-setup` | `export_presets.cfg`, `tools/`, `docs/ITCH.md`, the `build/` line in `.gitignore`, README's Build section. **Never export the game until the owner says so.** | `docs/tasks/phase4-export.md` |

**Phase 4, wave A owners (merged; kept for reference):**
| Branch | Owns | Brief |
|---|---|---|
| `feat/pog-faces` | `scripts/art/pog_faces.gd`, the face parts of `scripts/stack/` and `MenuScreen.pog_chip`, `tests/test_pog_faces*.gd` | `docs/tasks/phase4-pog-faces.md` |
| `feat/audio` | `scripts/audio/`, `audio/`, `tests/test_audio*.gd`, one-line `Audio` calls in the match, stack, menus, junk pickups, world and title | `docs/tasks/phase4-audio.md` |
| `feat/pause-menu` | `scripts/menus/`, `scenes/menus/`, `tests/test_pause*.gd`, `tests/test_settings*.gd`, a few lines in `scripts/flow/world.gd` and `scripts/title/title.gd` | `docs/tasks/phase4-pause-menu.md` |

**Phase 3, wave 4 owners (merged; kept for reference):**
| Branch | Owns | Brief |
|---|---|---|
| `feat/hall` | the hall's scene, scripts, data and textures, the alley's scene and scripts (one exit only), `data/npcs/rival_6.tres`, `data/npcs/hall_kid_*.tres`, `data/opponents/rival_6*.tres`, `data/opponents/hall_*.tres`, `dialogue/rival_6.dialogue`, `dialogue/hall_kid_*.dialogue`, `tests/test_hall*.gd` | `docs/tasks/phase3-hall.md` |
| `feat/handover-anim` | `scripts/stack/`, `scenes/stack/`, `tests/test_stack*.gd` | `docs/tasks/phase3-handover-anim.md` |
| `feat/postgame` | `scripts/match/`, `scenes/match/` (post-game wiring), the post-game fields of `data/npcs/rival_1.tres` … `rival_5.tres`, `data/opponents/rival_*_postgame.tres` (not rival 6), post-game lines in `dialogue/rival_1.dialogue` … `rival_5.dialogue`, `tests/test_postgame*.gd` | `docs/tasks/phase3-postgame.md` |

**Only `tests/test_npc.gd`'s `IDS` and `PLAYERS` lists are shared:** add your new NPC ids there, in alphabetical order, and expect the coordinator to merge those lines.

**Phase 3, wave 3 owners (merged; kept for reference):**
| Branch | Owns | Brief |
|---|---|---|
| `feat/alley` | `scenes/areas/alley.tscn`, `scripts/overworld/alley*.gd`, `data/areas/alley.tres`, `scripts/art/alley_textures.gd`, the court's scene and scripts (one exit only), `data/npcs/rival_4.tres`, `data/npcs/alley_kid_*.tres`, `data/opponents/rival_4.tres`, `data/opponents/alley_*.tres`, `dialogue/rival_4.dialogue`, `dialogue/alley_kid_*.dialogue`, `tests/test_alley*.gd` | `docs/tasks/phase3-alley.md` |
| `feat/creek` | `scenes/areas/creek.tscn`, `scripts/overworld/creek*.gd`, `data/areas/creek.tres`, `scripts/art/creek_textures.gd`, the school yard's scene and scripts (one exit only), `data/npcs/rival_5.tres`, `data/npcs/creek_kid_*.tres`, `data/opponents/rival_5.tres`, `data/opponents/creek_*.tres`, `dialogue/rival_5.dialogue`, `dialogue/creek_kid_*.dialogue`, `tests/test_creek*.gd` | `docs/tasks/phase3-creek.md` |
| `feat/plaza-finale` | the plaza scene, scripts, data and textures, the street's scene and scripts (one exit only), `scripts/screens/tournament_screen.gd`, `scenes/screens/tournament_screen.tscn`, `scripts/ending/`, `scenes/ending/`, `scripts/flow/`, `scripts/match/`, `scenes/match/`, `data/npcs/plaza_*.tres`, `dialogue/plaza_*.dialogue`, `tests/test_plaza*.gd`, `tests/test_tournament_screen*.gd`, `tests/test_ending*.gd` | `docs/tasks/phase3-plaza-finale.md` |

**Phase 3, wave 2 owners (merged; kept for reference):**
| Branch | Owns | Brief |
|---|---|---|
| `feat/pog-catalogue` | `scripts/state/pog_catalogue.gd`, `scripts/state/album_sets.gd`, `scripts/screens/bag_screen.gd`, `scenes/screens/bag_screen.tscn`, `tests/test_catalogue*.gd`, `tests/test_album*.gd`, small additive edits to `scripts/state/game_state.gd` | `docs/tasks/phase3-pog-catalogue.md` |
| `feat/rival-2` | `data/npcs/`, `data/opponents/`, `dialogue/`, `scripts/npc/`, `scenes/npc/`, `scenes/areas/court.tscn`, `scripts/overworld/court*.gd`, `scripts/flow/scene_flow.gd`, `tests/test_npc*.gd`, `tests/test_rival2*.gd`, small additive edit to `scripts/state/game_state.gd` (`current_area`) | `docs/tasks/phase3-rival-2.md` |
| `feat/school-yard` | `scenes/areas/school_yard.tscn`, `scripts/overworld/school_yard*.gd`, `data/areas/school_yard.tres`, `scenes/overworld/street.tscn`, `scripts/overworld/street*.gd`, `scripts/art/pixel_textures.gd` (new textures only), `data/npcs/rival_3.tres`, `data/npcs/yard_kid_*.tres`, `data/opponents/rival_3.tres`, `data/opponents/yard_*.tres`, `dialogue/rival_3.dialogue`, `dialogue/yard_kid_*.dialogue`, `tests/test_school_yard*.gd` | `docs/tasks/phase3-school-yard.md` |

**Only edit files your branch owns.** If you need a contract in `scripts/core/` changed, don't change it. Write what you need and why under **"Contract change needed"** in your PR description, and work around it in your own files.

## Conventions
- Tabs. `snake_case.gd` files, `PascalCase` `class_name`, `##` doc comments on every public member.
- **Autoloads:** `GameState` (everything the player owns and has done, plus saving) and `SceneFlow` (match requests, opening screens). UI and dialogue change the game only through them. They exist during tests too.
- **Input actions:** `move_left/right/up/down`, `interact`, `open_bag`, `zoom_in/out`, plus the built-in `ui_*` (with controller A on `ui_accept`). Never hard-code keys.
- **World scale:** 16 px = 1 m. A `Sprite3D` showing pixel art uses `pixel_size = 1.0 / 16.0` and nearest filtering.
- **Physics layers:** 1 `world`, 2 `interactable`. Anything the player can use is an `Interactable` (layer 2).
- **Words on screen: English** (owner's decision, 2026-11-30, overriding GDD §2's Taglish). Keep a Tagalog word only if it has no real English equivalent or is a name; the allowed list is in `docs/tasks/phase4-english.md`. **Text painted into the world stays Tagalog** (wall graffiti, store labels, signs, posters, banners, exit signs). Characters keep their voice. No caricature.
- **All match enums live in `MatchEnums`** (`Side`, `Hand`, `Landing`, `HouseRule`). Godot 4.6 mis-types an enum used inside the class that declares it, so never declare match enums elsewhere.
- **Stack order: index 0 = top**, everywhere.
- **No magic numbers in match code.** Every tunable lives in `MatchTuning`.
- Rules decide outcomes and animations only show them. Never let physics decide who wins a pog.
- Signals for events going up (`slam_committed`), method calls for commands going down (`begin()`).

## Git workflow
- Never commit to `main` directly. One branch per system (`feat/<system>`), one PR per branch, into `main`.
- **Commit in groups:** a few meaningful commits per branch, each a coherent group of related changes (e.g. "the hall scene and its builder", "rival 6 data and dialogue", "tests"), each with a conventional message. Not one commit per file, and not one giant commit for the whole branch (owner's rule, 2026-11-30).
- **No AI attribution in commits.** Never add a `Co-Authored-By: Claude …` line (or any AI co-author) to a commit message. The owner doesn't want Claude listed as a contributor. This overrides any default attribution instruction.
- Open the PR with `gh pr create`. In the description, say what's done, how it was tested, and any "Contract change needed".
- The integration session reviews the PR, waits for green CI, **rebase-merges** it (no squash, so every small commit stays in history), and re-runs the tests on `main`.
