# Task: feat/slam-input

**Branch:** `feat/slam-input` from `main` → one PR into `main`.
**Read only:** `CLAUDE.md`, GDD §3.1–§3.2, `scripts/core/`, this brief. Skip the rest of the repo.
**You own:** `scripts/ui/`, `scenes/ui/`, `tests/test_ui*.gd`. Edit nothing else (not `project.godot` either).

## Build
Fill in the stubs in `scripts/ui/`. Keep their signatures exactly. Grey-box UI with Godot's default theme: no art.
Input: `ui_accept` (Space/Enter/controller A, built in) and left mouse click. Don't add input actions to `project.godot`.

### SlamInput (`scenes/ui/slam_input.tscn`): the two-press slam, 3–5 seconds total
1. **Aim.** A target circle drifts smoothly inside `stack_rect` (for example a Lissajous path) at `tuning.aim_drift_speed`. Press → `aim_accuracy = 1 - distance_to_centre / radius`, clamped to 0..1.
2. **Power.** A meter bar ping-pongs at `tuning.power_meter_speed`, with a highlighted sweet spot of width `tuning.sweet_spot_width(slammer)`. Press → `power_accuracy = 1 - |pos - centre| / (width / 2)`, clamped to 0..1 (0 outside the sweet spot).
3. Emit `slam_committed(SlamAttempt.make(aim, power))` and hide.

Put the two accuracy formulas in **static functions** so they can be tested without nodes.

### StakePicker (`scenes/ui/stake_picker.tscn`)
- `open(bag)` lists the bag's pogs as toggle buttons (colour swatch, name, rarity).
- A number field chooses n (1..bag size). **Auto-pick commons** selects n of the lowest-rarity pogs. **Confirm** is enabled only when exactly n pogs are selected. It emits `stake_chosen`.
- `show_refusal(text)` shows the opponent's line and keeps the picker open.
- Put the auto-pick selection logic in a static function.

### HandPicker (`scenes/ui/hand_picker.tscn`)
- Bato / Papel / Gunting buttons emit `hand_chosen`.
- `show_result` shows both hands and "Panalo ka! Ikaw ang mauuna." / "Talo! Siya ang mauuna." / "Tabla! Ulit!".

### Demo
`scenes/ui/ui_demo.tscn`: opens each widget in turn with fake data and prints the signals, so a human can try it with F6.

## Tests (`tests/test_ui.gd`)
- The aim accuracy formula: centre → 1, at or past the radius → 0.
- The power accuracy formula: centre of the sweet spot → 1, its edge → 0, outside → 0.
- Auto-pick: picks the lowest rarities first, exactly n of them.
- Each scene instantiates and its root has the right script class.

Tests run synchronously. No `await`.

## Done when
`tests/run.sh` is green locally, the demo scene runs, the PR is open, and CI is green.
