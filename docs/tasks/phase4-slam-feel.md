# Task: feat/slam-feel (phase 4, wave B)

**Branch:** `feat/slam-feel` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3.2–§3.4, `docs/PHASE4.md`, `scripts/stack/stack_view.gd`, `scenes/stack/stack_view.tscn`, `scripts/stack/stack_demo.gd`, `scripts/audio/audio.gd` (`SFX_SLAM` is already played), the `game-feel` skill if available, this brief.
**You own:** `scripts/stack/`, `scenes/stack/`, `tests/test_stack*.gd`. Don't touch `scripts/match/`, `scripts/rules/` or `scripts/core/`. Rebase onto the latest `origin/main` before your PR.

## Build
Make the slam feel like a real *thwack*, without changing any outcome (rules decide, animation only shows):
- **Hit-stop:** a very short freeze (about 50–80 ms) at the moment the slammer hits the stack. Freeze the tween, not the whole game.
- **Camera shake:** small, quick, scaled by `outcome.attempt.power_accuracy` and by how many pogs flipped. Never big enough to blur the pixel art.
- **Dust puff:** a few pixel-dust particles at the hit point.
- **Squash:** the stack squashes slightly on impact.
- Every strength and duration is a `const` in `stack_view.gd`, grouped and named.
- Respect a reduced-motion setting if `Settings` has one; otherwise keep the shake small enough that none is needed.

## Tests (`tests/test_stack*.gd`)
- The shake strength is a pure function: 0 for a whiff, rising with power and pogs flipped, and capped.
- An outcome still emits `outcome_finished` exactly once, with the feel effects on.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill on the stack demo: frames before, at and after the hit, for a weak and a strong slam. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit in groups: a few meaningful commits per branch, each a coherent group of related changes, with conventional messages; not one per file. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR. Never force-push.

## Done when
`tests/run.sh` is green, the frames were checked, the PR is open, and CI is green. Do not merge.
