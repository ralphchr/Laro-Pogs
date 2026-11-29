# Task: feat/overworld (phase 2)

**Branch:** `feat/overworld` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §2 and §7, `scripts/core/`, `scripts/art/pixel_sprites.gd`, this brief. Look at `scenes/stack/stack_view.tscn` only for how its environment is set up.
**You own:** `scripts/art/`, `scripts/overworld/`, `scenes/overworld/`, `tests/test_overworld*.gd`.

This branch is the **art pipeline test** of the vertical slice (GDD §10). The look to aim for: a warm, golden-hour **tilt-shift diorama**. Chunky blocks with crisp pixel textures, flat pixel characters standing in it, glowing lamps, floating dust and fireflies, a blurred foreground and background. Every texture is **generated in code** (no image files, no downloads), so agents can change the art.

## Build

### Pixel art in code (`scripts/art/`)
- **`PixelTextures`:** static functions returning small `ImageTexture`s (16×16 per tile, limited palette, nearest filtering) for:
  - concrete road with cracks, sidewalk, packed dirt, grass
  - hollow-block wall, painted concrete wall
  - corrugated *yero* roof (rusty and fresh)
  - wood planks, capiz window, window grille
  - a hand-painted sari-sari store sign, and a few signs or posters with **invented** names (no real brands)
- **`PixelSprites.character_frames`:** replace the stub. Keep the signature, the animation names and the scale.
  - Kids are 16×24 px, adults 16×32.
  - 4 directions; idle is 1–2 frames, walk is 4 frames.
  - 1 px dark outline, 2-tone shading, `CharacterLook` colours, 4 hair styles.
  - Cheerful, cartoony, never caricatured.

### The street (`scenes/overworld/street.tscn`, root `Node3D` "Street")
- One 1990s barangay street, about 40 m × 12 m, built from box meshes and blocks using `PixelTextures`. It must include:
  - the player's house (the start)
  - the **sari-sari store**, with a grille window and a counter
  - a **basketball ring nailed to a post** with a chalk court
  - a **poso** (hand water pump)
  - **power poles with sagging, tangled wires**
  - a parked **jeepney**
  - 3–4 more houses with capiz windows and yero roofs
  - plants in tin cans, a bench, a chalk piko grid
- **Lighting preset: golden hour.** A warm `DirectionalLight3D` with long shadows, a few lamp `OmniLight3D`s, and a `WorldEnvironment` with glow, mild fog and warm ambient light.
- **Tilt-shift:** `CameraAttributesPractical` with near and far DOF blur tuned so the player's strip is sharp.
- **Particles:** slow dust motes and a few fireflies.
- **Markers:**
  - `PlayerSpawn` (`Marker3D`).
  - Under `NpcSpots`: `Marker3D`s named exactly `rival_1`, `aling_bining` (by the store counter), `mang_celso` (with his kariton), `kid_1` and `kid_2`. Integration spawns NPCs there; don't build NPCs.
- **Ambient kids:** 2 background kids looping a piko-hopping animation on the chalk grid. No interaction (GDD §2).
- **Junk pickups:** `scenes/overworld/junk_pickup.tscn`, an `Interactable` (prompt "Pulutin") with `@export var kind: StringName` (`&"bote"`, `&"dyaryo"`, `&"tansan"`) and `@export var pickup_id: StringName`. Interacting calls `GameState.add_junk(kind)` and `GameState.set_flag("junk_" + pickup_id)`, then removes it. It doesn't spawn if that flag is set. Place 6 around the street, some tucked away.
- Collision on layer 1 for walls, houses and props.

### Player (`scenes/overworld/player.tscn`, `CharacterBody3D`)
- An `AnimatedSprite3D` (billboard, `pixel_size = 1/16`, nearest filtering) using `PixelSprites` frames from an exported `CharacterLook`.
- 4-direction movement on `move_*` (normalised, about 3.5 m/s), walk and idle animations facing the last direction.
- A reach `Area3D` (mask layer 2) that finds the **nearest** `Interactable` and shows its `prompt` in a `Label3D` above it. `interact` calls `interact()` on it.
- `var input_enabled: bool = true`. While false, the player ignores input and stops; integration sets it during dialogue and menus.
- Put the nearest-pick logic in a static function so it can be tested.

### Camera (`scripts/overworld/street_camera.gd`)
- A **fixed angle**, about 50° down; it follows the player smoothly along the street and is clamped to the street's ends. No rotation (GDD §11).
- `zoom_in` / `zoom_out` between two limits.

### Demo
`street.tscn` runs on its own (F6): it spawns the player at `PlayerSpawn` and is fully walkable.

## Visual check (required)
Follow the **godot-visual-verification** skill: capture frames of the street from a few spots, look at them yourself, and fix what looks off (z-fighting, blur too strong, too dark, sprites blurry or not pixel-crisp). Don't commit the driver. In the PR, describe what the frames showed and what you changed.

## Tests (`tests/test_overworld.gd`)
- Every `PixelTextures` function returns a texture of the expected size.
- `character_frames` has all 8 animations at 16×24 (kid) or 16×32 (adult), and walk has 4 frames.
- `street.tscn` instantiates and has `PlayerSpawn`, all 5 `NpcSpots` and at least 6 junk pickups with unique `pickup_id`s.
- The nearest-interactable function picks the closest.
- A junk pickup interaction adds junk and sets its flag (the `GameState` autoload exists in tests; its methods are stubs on `main`, so if they're still stubs, check the call happened).

Tests run synchronously. No `await`.

## Done when
`tests/run.sh` is green, the frames were checked, the PR is open, and CI is green.
