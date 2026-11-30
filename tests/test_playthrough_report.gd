extends TestCase
## The balance report behind docs/BALANCE.md. Many seeded whole-game runs of a practiced player
## (accuracy 0.70, spread 0.10) in three styles; prints the numbers as Markdown tables ("BALANCE" lines).
## The test run keeps it short. For the numbers in the doc, run with more:
##   PLAYTHROUGH_RUNS=300 GODOT=... bash tests/run.sh

const Sim := preload("res://tests/test_playthrough_sim.gd")
const DEFAULT_RUNS := 20
const BASE_SEED := 7000
const RIVALS: Array[StringName] = [&"rival_1", &"rival_2", &"rival_3", &"rival_4", &"rival_5", &"rival_6"]
## How the simulated player plays: the name, then random_stake and buys_iron.
const STYLES: Array[Array] = [
	["careful", false, false],
	["bold", true, false],
	["geared", false, true],
]
## The test fails only when the game is broken, not when the numbers move: a practiced player should win
## the fiesta in nearly every run.
const MIN_FIESTA_RUNS := 0.95


func test_balance_report() -> void:
	var runs := DEFAULT_RUNS
	if OS.get_environment("PLAYTHROUGH_RUNS").is_valid_int():
		runs = OS.get_environment("PLAYTHROUGH_RUNS").to_int()
	var started := Time.get_ticks_msec()
	for style: Array in STYLES:
		var sim := Sim.new()
		sim.random_stake = style[1]
		sim.buys_iron = style[2]
		for i: int in runs:
			sim.play_run(BASE_SEED + i, RIVALS, Sim.TRY_CAP)
		for failure: String in sim.failures:
			failures.append("%s: %s" % [style[0], failure])
		check(sim.fiesta_won_runs >= runs * MIN_FIESTA_RUNS, "%s: the fiesta is won in %d of %d runs" % [style[0], sim.fiesta_won_runs, runs])
		_print(String(style[0]), sim, runs)
		sim.finish()
	print("  BALANCE  the report took %.1f s" % ((Time.get_ticks_msec() - started) / 1000.0))


func _print(style: String, sim: Sim, runs: int) -> void:
	print("  BALANCE")
	print("  BALANCE  ### Style '%s': %d runs, seeds %d to %d" % [style, runs, BASE_SEED, BASE_SEED + runs - 1])
	print("  BALANCE  | match | pogs a side | mean slams | under 4 | 4 to 8 | over 8 | win % (all) | win % (decided) | tries to win | not beaten |")
	print("  BALANCE  |---|---|---|---|---|---|---|---|---|---|")
	for id: StringName in RIVALS:
		_row(sim, SceneFlow.npc_data(id).display_name, String(id))
		_row(sim, "%s (post-game)" % SceneFlow.npc_data(id).display_name, "%s_post" % id)
	_row(sim, "Residents", "resident")
	_row(sim, "Fiesta rounds", "tournament")
	var fiesta := sim.tally("fiesta_entries")
	print("  BALANCE  fiesta entries to win: mean %.2f, fiesta won in %d of %d runs" % [_mean(fiesta.tries), sim.fiesta_won_runs, runs])
	print("  BALANCE  | bag size | mean | min | max |  value mean |")
	print("  BALANCE  |---|---|---|---|---|")
	for label: String in sim.bag_sizes:
		var sizes: Array = sim.bag_sizes[label]
		print("  BALANCE  | %s | %.1f | %d | %d | %.1f |" % [label, _mean(sizes), sizes.min(), sizes.max(), _mean(sim.bag_values[label])])
	print("  BALANCE  per run: packs bought %.2f (max %d); safety-net refills %.2f (max %d); smallest bag %.1f (min %d); matches played only to win pogs back %.1f (max %d)" % [
			_mean(sim.packs_bought), sim.packs_bought.max(), _mean(sim.safety_nets), sim.safety_nets.max(),
			_mean(sim.smallest_bag), sim.smallest_bag.min(), _mean(sim.grind_matches), sim.grind_matches.max()])


func _row(sim: Sim, label: String, key: String) -> void:
	var t := sim.tally(key)
	if t.matches == 0:
		return
	var decided := t.wins + t.losses
	print("  BALANCE  | %s | %.1f | %.2f | %.0f%% | %.0f%% | %.0f%% | %.1f%% | %.1f%% | %s | %d |" % [
			label, float(t.stake) / t.matches, float(t.slams) / t.matches, 100.0 * t.too_short / t.matches,
			100.0 * t.in_target / t.matches, 100.0 * t.too_long / t.matches,
			100.0 * t.wins / t.matches, 100.0 * t.wins / maxi(decided, 1),
			"%.2f" % _mean(t.tries) if not t.tries.is_empty() else "-", t.unbeaten])


func _mean(values: Array) -> float:
	if values.is_empty():
		return 0.0
	var total := 0.0
	for value: Variant in values:
		total += float(value)
	return total / values.size()
