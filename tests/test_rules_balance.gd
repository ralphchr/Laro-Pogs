extends TestCase
## Balance report: the tuning tool for the prototype gate (GDD §10: 4-8 slams, ~70% wins).

const MATCHES := 500
const STAKE := 5
const SEED := 1990
## Guard so a broken rule fails the test instead of hanging the run.
const LOOP_LIMIT := 200


func test_balance_practiced_player_vs_steady() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var rng := RandomNumberGenerator.new()
	rng.seed = SEED
	var steady := load("res://data/opponents/steady.tres") as OpponentTemplate
	if steady == null:
		check(false, "steady.tres loads")
		return
	# The player's skill is sampled the same way an opponent's is.
	var practiced := OpponentTemplate.new()
	practiced.id = &"practiced"
	practiced.accuracy_mean = 0.70
	practiced.accuracy_spread = 0.10
	var slams: Array[int] = []
	var wins := 0
	var ties := 0
	for _i: int in MATCHES:
		var state := MatchState.new()
		state.opponent = steady
		state.player_slammer = SlammerData.new()
		state.stake_per_side = STAKE
		state.stack = rules.build_stack(
				OpponentAI.pick_stake_pogs(practiced, STAKE, rng),
				OpponentAI.pick_stake_pogs(steady, STAKE, rng), rng)
		state.turn = _first_turn(rng)
		while not state.is_over() and state.slam_count < LOOP_LIMIT:
			var thrower := practiced if state.turn == MatchEnums.Side.PLAYER else steady
			rules.resolve_slam(state, OpponentAI.make_attempt(thrower, rng), rng)
		if not state.is_over() or state.player_won.size() + state.opponent_won.size() != 2 * STAKE:
			check(false, "every match ends with all pogs won")
			return
		slams.append(state.slam_count)
		if state.player_won.size() > state.opponent_won.size():
			wins += 1
		elif state.player_won.size() == state.opponent_won.size():
			ties += 1
	slams.sort()
	@warning_ignore("integer_division")
	var middle := MATCHES / 2
	var median := (slams[middle - 1] + slams[middle]) / 2.0
	var win_rate := float(wins) / MATCHES
	var tie_rate := float(ties) / MATCHES
	print("  BALANCE  %d matches, n=%d, practiced (0.70/0.10, neutral slammer) vs steady, seed %d" % [MATCHES, STAKE, SEED])
	print("  BALANCE  median slams per match: %.1f (min %d, max %d)" % [median, slams[0], slams[-1]])
	print("  BALANCE  player win rate: %.1f%% (ties %.1f%%, losses %.1f%%)" % [
			win_rate * 100.0, tie_rate * 100.0, (1.0 - win_rate - tie_rate) * 100.0])
	check(median >= 3.0 and median <= 10.0, "median slams %.1f is within 3..10" % median)
	check(win_rate >= 0.5 and win_rate <= 0.95, "win rate %.3f is within 0.5..0.95" % win_rate)


## Bato-bato-pik until someone wins; ties replay (GDD §3.1).
func _first_turn(rng: RandomNumberGenerator) -> MatchEnums.Side:
	for _i: int in LOOP_LIMIT:
		var result := MatchRules.bato_bato_pik(OpponentAI.pick_hand(rng), OpponentAI.pick_hand(rng))
		if result != 0:
			return MatchEnums.Side.PLAYER if result > 0 else MatchEnums.Side.OPPONENT
	check(false, "bato-bato-pik never decided")
	return MatchEnums.Side.PLAYER
