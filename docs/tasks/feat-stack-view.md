# Task: feat/stack-view

**Branch:** `feat/stack-view` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3.3–§3.4 and §7, `scripts/core/`, this brief. Skip the rest of the repo.
**You own:** `scripts/stack/`, `scenes/stack/`, `tests/test_stack*.gd`. Edit nothing else.

## Build
Fill in the stubs in `scripts/stack/`. Keep their signatures exactly. Grey-box only: plain materials, no textures or art.

### StackView (`scenes/stack/stack_view.tscn`)
- Root `Node3D` holding a **fixed** `Camera3D` (a close-up looking down at roughly 50°), a `DirectionalLight3D`, a simple `WorldEnvironment` and a grey ground plane.
- `show_stack(stack)`: one thin `CylinderMesh` per pog (radius about 0.2, height about 0.02), stacked with index 0 on top. Each has a tiny random yaw jitter (cosmetic). The top face uses `pog.color`; the back is a uniform grey. Face-down means the grey back is up.
- `play_outcome(outcome)`, using **Tweens only, no physics bodies**, about 1.5 s or less:
  - A slammer disc drops onto the stack, landing off-centre according to `1 - outcome.attempt.aim_accuracy`.
  - Then each pog in `outcome.stack_before` animates according to `outcome.landings[i]`:
    - `FACE_DOWN` → a small hop, then it settles back into the stack
    - `FACE_UP` → flies out, flips 180° and lands nearby
    - `EDGE` → flies out and lands tilted up on its edge
    - `KNOCKED_AWAY` → slides or flies far from the stack
  - When everything has landed, emit `outcome_finished`.
- `get_stack_screen_rect()`: project the stack's top centre and radius through the camera (`unproject_position`) into a screen `Rect2`.

### TuningPanel (`scenes/stack/tuning_panel.tscn`)
- `bind(tuning)` **builds one slider per exported number** of `MatchTuning` automatically from `get_property_list()` (respecting each property's range hint), so new tunables appear without code changes. Edits apply live.
- A **Print values** button prints every current value, ready to copy into the defaults.
- F1 toggles visibility. Only `_unhandled_input` may consume F1.

### Demo
`scenes/stack/stack_demo.tscn`: shows a stack of 10. **Space** plays a random fake `SlamOutcome`, then shows the remaining stack, so a human can judge the animation with F6. The tuning panel is attached.

## Tests (`tests/test_stack.gd`)
- `show_stack` with 10 pogs creates 10 pog nodes; calling it again with 4 leaves exactly 4.
- Each scene instantiates and its root has the right script class.
- The tuning panel's `bind` creates one control per exported numeric property of `MatchTuning`.

Tests run synchronously. No `await`, and don't assert on animation timing.

## Done when
`tests/run.sh` is green locally, the demo scene runs and looks right, the PR is open, and CI is green.
