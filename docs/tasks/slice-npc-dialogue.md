# Task: feat/npc-dialogue (phase 2)

**Branch:** `feat/npc-dialogue` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2, §4–§6, `scripts/core/`, `scripts/state/game_state.gd`, `scripts/flow/scene_flow.gd`, `scripts/art/pixel_sprites.gd`, this brief.
**You own:** `addons/dialogue_manager/`, `dialogue/`, `scripts/npc/`, `scenes/npc/`, `data/npcs/`, `tests/test_npc*.gd`, and **only** the plugin's lines in `project.godot` (`[editor_plugins]` and the `DialogueManager` autoload).

## Build

### 1. Install Dialogue Manager v3.10.4 (the owner approved this download)
- Download the tag's source zip from `https://github.com/nathanhoad/godot_dialogue_manager/archive/refs/tags/v3.10.4.zip` into a **new, empty scratch directory** outside the project.
- Copy only `addons/dialogue_manager/` into the project. Don't run anything from the download.
- Enable it in `project.godot`: `[editor_plugins] enabled=PackedStringArray("res://addons/dialogue_manager/plugin.cfg")`, plus the `DialogueManager` autoload the plugin needs (check its `plugin.gd` for the exact name and path).
- Confirm `tests/run.sh` stays green. Addon warnings are excluded from errors by default.

### 2. Dialogue balloon (`scenes/npc/balloon.tscn`)
Start from the plugin's example balloon. Restyle it to be warm and readable: speaker name, text, responses navigable by keyboard and controller (`ui_accept`, `ui_up` / `ui_down`). Use it for every conversation.

### 3. NPC (`scenes/npc/npc.tscn` + `scripts/npc/npc.gd`, `class_name Npc`)
- `@export var data: NpcData`.
- An `AnimatedSprite3D` (billboard, `pixel_size = 1/16`, nearest filtering) using `PixelSprites.character_frames(data.look)`, playing `idle_down`.
- An `Interactable` child (prompt "Kausapin"). On `interacted`:
  - face the player if a position is given
  - emit `talk_started(npc)`
  - show `data.dialogue` from `data.dialogue_start` in the balloon
  - emit `talk_finished(npc)` when the dialogue ends
- Integration listens to those signals to freeze the player.

### 4. NPC data (`data/npcs/<id>.tres`) and dialogue (`dialogue/<id>.dialogue`)
| id | Who | Pogs |
|---|---|---|
| `rival_1` | **Jun-Jun**, the cocky kid who rules this street | `data/opponents/rival_1.tres`, `is_rival`, house rule `TWO_SLAMS` ("dalawang tira"), surface "Semento" 0.0 |
| `aling_bining` | runs the sari-sari store | none |
| `mang_celso` | the magbobote with his kariton | none |
| `kid_1` | a friendly younger kid | `data/opponents/newbie.tres` |
| `kid_2` | a steady player, Jun-Jun's friend | `data/opponents/steady.tres` |

Give each a distinct `CharacterLook` (adults for Aling Bining and Mang Celso).

Dialogue rules: short lines, natural Taglish, warm and funny, 90s kid life, no caricature. Use `GameState` and `SceneFlow` through mutations and conditions:
- **Challengers** (`rival_1`, `kid_1`, `kid_2`): a challenge with a yes/no choice. Yes → `do SceneFlow.request_match("<id>")`.
  - **Jun-Jun** explains his house rule before you play.
  - He has different lines once `GameState.has_flag("beat_rival_1")`, and still challenges you to rematches.
  - The kids mention Jun-Jun, which points the player toward him.
- **Aling Bining:** greeting → `do SceneFlow.open_screen("sari_sari")`. She hints that blind packs can hold rares.
- **Mang Celso:** "Bote, dyaryo!" → `do SceneFlow.open_screen("magbobote")`. He hints that junk is lying around the street.
- **`dialogue/intro.dialogue`:** a short opening narration for the first day of bakasyon: the player wakes up, grabs their pogs, and hears Jun-Jun is unbeaten on this street. Integration plays it on a new game, so it uses `{{GameState.player_name}}`.

### 5. Demo
`scenes/npc/npc_demo.tscn`: the 5 NPCs in a row with a simple camera. Keys 1–5 talk to each one. SceneFlow calls just print, since it's a stub on `main`.

## Tests (`tests/test_npc.gd`)
- Every `data/npcs/*.tres` loads with an id matching its file name, a look and a dialogue resource. It has an `opponent` exactly when it plays pogs. `rival_1` has `is_rival` and `TWO_SLAMS`.
- Every `.dialogue` file loads as a resource without errors, and its `dialogue_start` title exists.
- `npc.tscn` instantiates with an `Interactable` child.

Tests run synchronously. No `await`.

## Done when
`tests/run.sh` is green, the demo plays every conversation (check it with the **godot-visual-verification** skill: screenshot a balloon), the PR is open, and CI is green.
