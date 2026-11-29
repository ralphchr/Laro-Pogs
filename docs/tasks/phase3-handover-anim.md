# Task: feat/handover-anim (phase 3, wave 4)

**Branch:** `feat/handover-anim` from the latest `origin/main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3.4, `scripts/core/slam_outcome.gd` (`handed_over`), `scripts/rules/match_rules.gd` (where `handed_over` is filled), `scripts/stack/stack_view.gd`, `scenes/stack/stack_view.tscn`, `scripts/stack/stack_demo.gd`, `scripts/match/match_controller.gd` (how `play_outcome` and the HUD use the outcome), `tests/test_stack.gd`, this brief.
**You own:** `scripts/stack/`, `scenes/stack/`, `tests/test_stack*.gd`. Don't touch `scripts/match/`, `scripts/core/` or `scripts/rules/`. Two other agents work at the same time (the barangay hall, and the post-game). Rebase onto the latest `origin/main` before your PR.

## Build
Under the `MISS_HANDS_STACK` rules (also `TWO_SLAMS_MISS_HANDS`), a slam that wins nothing hands the whole remaining stack to the other side, and the match ends. `SlamOutcome.handed_over` now lists those pogs, but the stack view doesn't show it: the pogs just vanish when the next `show_stack` runs.

- In `StackView.play_outcome`, after the normal slam animation, if `outcome.handed_over` isn't empty, **slide the remaining stack across the table** to the side of whoever received it (the other side from `outcome.slammer_side`). Do it as one clear, readable move, with a small stagger, all pogs staying face-down. Then emit `outcome_finished`.
- Tweens only, no physics, under about 1 s extra. Rules decide, animation only shows (CLAUDE.md).
- Extend the stack demo with a key that plays a fake miss-hands outcome, so a person can see it with F6.
- Pick the screen direction for "the player's side" and "the opponent's side" consistently with the camera, and say which in the PR.

## Tests (`tests/test_stack*.gd`)
- A pure function giving each handed-over pog's end transform (seeded): every pog ends on the receiving side, past the stack, face-down, and the transforms don't all overlap.
- An outcome with an empty `handed_over` plans no extra move.

Tests run synchronously. No `await`.

## Visual check (required)
Use the **godot-visual-verification** skill on the stack demo: capture frames of a normal slam, and of a miss handing the stack to each side. Never commit the driver or a modified `project.godot`.

## Owner's git rules (strict)
Commit bit by bit, one logical change per commit, conventional messages. **Never add a `Co-Authored-By` line or any Claude/AI attribution** to commits, and no "Generated with Claude Code" in the PR.

## Done when
`tests/run.sh` is green, the frames were checked, the PR is open, and CI is green. Do not merge.
