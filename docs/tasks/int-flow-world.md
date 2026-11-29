# Task: feat/flow-world (slice integration)

**Branch:** `feat/flow-world` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2, §5, §6, `scripts/core/`, `scripts/flow/scene_flow.gd`, `scripts/state/game_state.gd` (the public functions), `scripts/overworld/street.gd`, `scripts/overworld/block_kit.gd` (`stand_up`, `add_shadow`, `solid`), `scripts/overworld/overworld_player.gd` (`input_enabled`), `scripts/npc/npc.gd`, `scripts/screens/menu_screen.gd`, this brief.
**You own:** `scripts/flow/`, `scenes/flow/`, `tests/test_flow*.gd`.

## Build

### 1. `SceneFlow` (fill in `scripts/flow/scene_flow.gd`)
Keep every signature, constant and doc comment.
- `npc_data`: `data/npcs/<id>.tres`. Check `ResourceLoader.exists` first, so a missing id returns null without an error.
- `new_game`: `GameState.new_game(name)`, `GameState.save_game()`, `play_intro = true`, `return_position = INF`, change to `WORLD_SCENE`.
- `continue_game`: `GameState.load_game()`. On success, `play_intro = false`, `return_position = INF`, change to `WORLD_SCENE`.
- `request_match` / `open_screen`: store one pending `Callable` (the last call wins). Don't print any more.
- `run_pending`: run and clear it.
  - A queued match sets `current_npc`, stores the world's player position in `return_position`, and changes to `MATCH_SCENE`.
  - A queued screen asks the current `World` to open it.
- `return_to_street`: `current_npc = null`, then change to `WORLD_SCENE`.
- SceneFlow needs to know the street currently shown: add `var world: World`. `World` registers itself in `_ready` and clears itself in `_exit_tree`.

### 2. The street with its residents (`scenes/flow/world.tscn` + `scripts/flow/world.gd`, `class_name World`)
- Root `Node3D` "World", with a `CanvasLayer` "UI" holding a HUD `Label`. In `_ready`, instance `scenes/overworld/street.tscn` as a child; it spawns its own player.
- If `SceneFlow.return_position` is finite, put the player there and call the street camera's `snap()`.
- **NPCs:** for every `Marker3D` under the street's `NpcSpots`, load `SceneFlow.npc_data(marker.name)` and skip it if null. Instance `scenes/npc/npc.tscn`, set `data` **before** adding it, then add it at the marker's global position. Set the sprite up the way the street does for the player:
  - set the `Sprite`'s `offset` to zero
  - `BlockKit.stand_up(sprite, h)` and `BlockKit.add_shadow(npc, h)`, where h is 32 px for adults and 24 for kids
  - `BlockKit.solid(npc, Vector3(0.6, 1.4, 0.4), Vector3(0, 0.7, 0))`, so the player can't walk through them
- **Talking:**
  - On `talk_started`: freeze the player (`input_enabled = false`) and call `npc.face(player position)`.
  - On `talk_finished`: if `SceneFlow.run_pending()` ran something, stay frozen (a screen opened or the scene is changing). Otherwise re-enable the player **deferred**, so the closing press can't trigger interact again.
- **Menus:** add `func open_screen(screen: StringName) -> void`. It instances `scenes/screens/{sari_sari_screen,magbobote_screen,bag_screen}.tscn` under UI, freezes the player, calls `open()`, and on `closed` frees the screen and re-enables the player deferred. The **`open_bag`** action opens `&"bag"` whenever the player is free.
- **Intro:** if `SceneFlow.play_intro`, clear it and show `dialogue/intro.dialogue` (title `start`) with `Npc.BALLOON` via `DialogueManager.show_dialogue_balloon_scene`. Keep the player frozen until the balloon leaves the tree.
- **Autosave:** call `GameState.save_game()` once in `_ready`, which counts as an area transition (GDD §6).
- **HUD:** top left, readable over the scene (outlined text):
  - `"{name} · {reputation title}"`
  - `"Bag {n} · Album {n} · Junk {n}"`
  - `"Tab/I: bag"`
  - Refresh it on `GameState.changed`.

### Demo
`world.tscn` should run on its own (F6): if `GameState.player_name` is empty, call `GameState.new_game("Tester")` first.

## Tests (`tests/test_flow.gd`)
- `npc_data` loads all 5 NPC ids and returns null for an unknown one, with no error.
- `request_match` and `open_screen` queue, the last one wins, and `run_pending` with nothing queued returns false. Don't run a queued scene change in tests.
- `world.tscn` instantiates with the right script.
- The `World` instance in the tree is out of scope for these tests: they run before the scene tree starts.

## Visual check (required)
Use the **godot-visual-verification** skill on `world.tscn`. Check that the NPCs stand at their spots with shadows and aren't double-raised, that the HUD is readable, and that a menu opened from a driver shows over the street. Never commit the driver or a modified `project.godot`.

## Done when
`tests/run.sh` is green, the frames were checked, the PR is open, and CI is green.
