extends TestCase
## Tests for MatchRules, OpponentAI and the opponent templates (GDD §3.3, §4).

const SEED := 1234


func test_flip_probability_formula() -> void:
	var tuning := MatchTuning.new()
	tuning.base_p = 0.10
	tuning.skill_weight = 0.45
	tuning.min_p = 0.05
	tuning.max_p = 0.85
	tuning.top_bonus = 0.15
	tuning.top_bonus_depth = 3
	tuning.bigat_strength = 0.10
	tuning.gilid_penalty = 0.05
	var slammer := SlammerData.make(&"s", "s", 0.6, 0.2)
	var p := MatchRules.new(tuning).flip_probability(SlamAttempt.make(0.8, 0.5), slammer, 0.03, 1)
	check(is_equal_approx(p, 0.46), "expected 0.46, got %f" % p)


func test_flip_probability_is_clamped() -> void:
	var tuning := MatchTuning.new()
	var rules := MatchRules.new(tuning)
	var slammer := SlammerData.new()
	check_eq(rules.flip_probability(SlamAttempt.make(1.0, 1.0), slammer, 5.0, 0), tuning.max_p, "clamps to max_p")
	check_eq(rules.flip_probability(SlamAttempt.make(0.0, 0.0), slammer, -5.0, 20), tuning.min_p, "clamps to min_p")


func test_flip_probability_rises_with_skill() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var slammer := SlammerData.new()
	var none := rules.flip_probability(SlamAttempt.make(0.0, 0.0), slammer, 0.0, 10)
	var half := rules.flip_probability(SlamAttempt.make(0.5, 0.5), slammer, 0.0, 10)
	var full := rules.flip_probability(SlamAttempt.make(1.0, 1.0), slammer, 0.0, 10)
	check(none < half and half < full, "p rises with skill: %f, %f, %f" % [none, half, full])


func test_flip_probability_top_bonus_fades_with_depth() -> void:
	var tuning := MatchTuning.new()
	var rules := MatchRules.new(tuning)
	var attempt := SlamAttempt.make(0.5, 0.5)
	var slammer := SlammerData.new()
	var previous := rules.flip_probability(attempt, slammer, 0.0, 0)
	for index: int in range(1, tuning.top_bonus_depth + 1):
		var p := rules.flip_probability(attempt, slammer, 0.0, index)
		check(p < previous, "p at index %d is below the one above" % index)
		previous = p
	var deep := rules.flip_probability(attempt, slammer, 0.0, tuning.top_bonus_depth + 5)
	check_eq(deep, previous, "no top bonus at or below the depth")


func test_flip_probability_slammer_bigat_raises_gilid_lowers() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var attempt := SlamAttempt.make(0.5, 0.5)
	var neutral := rules.flip_probability(attempt, SlammerData.make(&"n", "n", 0.5, 0.5), 0.0, 10)
	var heavy := rules.flip_probability(attempt, SlammerData.make(&"h", "h", 1.0, 0.5), 0.0, 10)
	var edged := rules.flip_probability(attempt, SlammerData.make(&"e", "e", 0.5, 1.0), 0.0, 10)
	check(heavy > neutral, "bigat raises p")
	check(edged < neutral, "gilid lowers p")


func test_build_stack_shuffles_both_stakes() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var player := _pogs("p", 10)
	var opponent := _pogs("o", 10)
	var unshuffled: Array[PogData] = []
	unshuffled.append_array(player)
	unshuffled.append_array(opponent)
	var stack := rules.build_stack(player, opponent, _rng(SEED))
	check_eq(stack.size(), 20, "stack holds 2n pogs")
	for pog: PogData in unshuffled:
		check(stack.has(pog), "%s is in the stack" % pog.id)
	check(stack != unshuffled, "stack is shuffled")
	check_eq(player.size(), 10, "player stake is untouched")
	check_eq(opponent.size(), 10, "opponent stake is untouched")
	check_eq(rules.build_stack(player, opponent, _rng(SEED)), stack, "same seed, same order")
	check(rules.build_stack(player, opponent, _rng(SEED + 1)) != stack, "other seed, other order")


func test_build_stack_reaches_every_order() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var player := _pogs("p", 2)
	var opponent := _pogs("o", 1)
	var rng := _rng(SEED)
	var orders: Dictionary = {}
	for _i: int in 200:
		orders[str(_ids(rules.build_stack(player, opponent, rng)))] = true
	check_eq(orders.size(), 6, "all 3! orders of three pogs appear")


func test_resolve_slam_invariants_over_whole_matches() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var rng := _rng(SEED)
	var attempt := SlamAttempt.make(0.7, 0.7)
	var seen_landings: Dictionary = {}
	for _i: int in 20:
		var state := _state(rules, 5, rng)
		var all_pogs := state.stack.duplicate()
		while not state.is_over() and state.slam_count < 200:
			var side := state.turn
			var count := state.slam_count
			var before := state.stack.duplicate()
			var player_expected := state.player_won.duplicate()
			var opponent_expected := state.opponent_won.duplicate()
			var outcome := rules.resolve_slam(state, attempt, rng)
			if outcome.landings.size() != before.size():
				check(false, "one landing per pog in stack_before")
				return
			var won: Array[PogData] = []
			var left: Array[PogData] = []
			for index: int in before.size():
				seen_landings[outcome.landings[index]] = true
				if outcome.landings[index] == MatchEnums.Landing.FACE_DOWN:
					left.append(before[index])
				else:
					won.append(before[index])
			if side == MatchEnums.Side.PLAYER:
				player_expected.append_array(won)
			else:
				opponent_expected.append_array(won)
			check_eq(outcome.slammer_side, side, "slammer_side is the side in turn")
			check_eq(outcome.attempt, attempt, "outcome keeps the attempt")
			check_eq(outcome.stack_before, before, "stack_before is the stack before the slam")
			check_eq(outcome.won, won, "won is every pog not face-down")
			check_eq(state.stack, left, "face-down pogs stay, in order")
			check_eq(state.player_won, player_expected, "player pile")
			check_eq(state.opponent_won, opponent_expected, "opponent pile")
			check_eq(state.slam_count, count + 1, "slam_count goes up")
			check(state.turn != side, "turn passes")
			var held: Array[PogData] = []
			held.append_array(state.stack)
			held.append_array(state.player_won)
			held.append_array(state.opponent_won)
			check_eq(held.size(), 10, "pogs are conserved")
			for pog: PogData in all_pogs:
				check(held.has(pog), "%s is not lost" % pog.id)
		check(state.is_over(), "the match ends")
	check_eq(seen_landings.size(), MatchEnums.Landing.size(), "every landing kind appears")


func test_resolve_slam_same_seed_same_result() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var first := _match_log(rules, SEED)
	check_eq(_match_log(rules, SEED), first, "same seed, same match")
	check(_match_log(rules, SEED + 1) != first, "other seed, other match")


func test_resolve_slam_uses_the_slammer_of_the_side_in_turn() -> void:
	var tuning := _bare_tuning()
	tuning.base_p = 0.5
	tuning.bigat_strength = 0.5
	tuning.gilid_penalty = 0.5
	var rules := MatchRules.new(tuning)
	var rng := _rng(SEED)
	var state := _state(rules, 3, rng)
	state.player_slammer = SlammerData.make(&"dud", "Dud", 0.0, 1.0)
	state.opponent.slammer = SlammerData.make(&"ace", "Ace", 1.0, 0.0)
	var attempt := SlamAttempt.make(0.5, 0.5)
	check_eq(rules.resolve_slam(state, attempt, rng).won.size(), 0, "player's p is 0")
	check_eq(rules.resolve_slam(state, attempt, rng).won.size(), 6, "opponent's p is 1")
	check_eq(state.opponent_won.size(), 6, "opponent keeps the pogs")


func test_resolve_slam_applies_surface_bonus() -> void:
	var rules := MatchRules.new(_bare_tuning())
	var rng := _rng(SEED)
	var state := _state(rules, 3, rng)
	state.surface_bonus = 1.0
	check_eq(rules.resolve_slam(state, SlamAttempt.make(0.0, 0.0), rng).won.size(), 6, "surface bonus counts")


func test_resolve_slam_gives_the_top_bonus_to_the_current_top() -> void:
	var tuning := _bare_tuning()
	tuning.top_bonus = 1.0
	tuning.top_bonus_depth = 1
	var rules := MatchRules.new(tuning)
	var rng := _rng(SEED)
	var state := _state(rules, 2, rng)
	for _i: int in 2:
		var top: Array[PogData] = state.stack.slice(0, 1)
		check_eq(top.size(), 1, "there is a top pog")
		check_eq(rules.resolve_slam(state, SlamAttempt.make(0.0, 0.0), rng).won, top, "only the top pog flips")


func test_no_house_rule_passes_the_turn_every_slam() -> void:
	var player := MatchEnums.Side.PLAYER
	var opponent := MatchEnums.Side.OPPONENT
	var log_rows := _turn_log(MatchRules.new(_bare_tuning()), 4)
	check_eq(log_rows, [[player, 0], [opponent, 0], [player, 0], [opponent, 0]], "[slammer, slams_this_turn after]")


func test_two_slams_passes_the_turn_every_second_slam() -> void:
	var player := MatchEnums.Side.PLAYER
	var opponent := MatchEnums.Side.OPPONENT
	var rules := MatchRules.new(_bare_tuning())
	check_eq(_turn_log(rules, 6, MatchEnums.HouseRule.TWO_SLAMS), [
		[player, 1], [player, 0], [opponent, 1], [opponent, 0], [player, 1], [player, 0],
	], "[slammer, slams_this_turn after]")


func test_miss_hands_stack_ends_the_match_for_the_other_side() -> void:
	var rules := MatchRules.new(_bare_tuning())
	for slammer: MatchEnums.Side in [MatchEnums.Side.PLAYER, MatchEnums.Side.OPPONENT]:
		var rng := _rng(SEED)
		var state := _state(rules, 3, rng)
		state.house_rule = MatchEnums.HouseRule.MISS_HANDS_STACK
		state.turn = slammer
		var outcome := rules.resolve_slam(state, SlamAttempt.make(0.0, 0.0), rng)
		var receiver := state.opponent_won if slammer == MatchEnums.Side.PLAYER else state.player_won
		var slammers_pile := state.player_won if slammer == MatchEnums.Side.PLAYER else state.opponent_won
		check(outcome.won.is_empty(), "the slam wins nothing")
		check(state.is_over(), "the match is over")
		check_eq(receiver.size(), 6, "the other side gets the whole stack")
		check_eq(slammers_pile.size(), 0, "the slammer gets nothing")
		check_eq(outcome.stack_before.size(), 6, "the outcome still shows the stack as it was")


func test_a_hit_under_miss_hands_stack_keeps_playing() -> void:
	var tuning := _bare_tuning()
	tuning.base_p = 0.5
	var rules := MatchRules.new(tuning)
	var rng := _rng(SEED)
	var state := _state(rules, 20, rng)
	state.house_rule = MatchEnums.HouseRule.MISS_HANDS_STACK
	# With 40 pogs at p = 0.5 a slam winning nothing is 2^-40, so this seed hits.
	var outcome := rules.resolve_slam(state, SlamAttempt.make(0.5, 0.5), rng)
	check(not outcome.won.is_empty(), "the slam wins something")
	check(not state.is_over(), "the match goes on")
	check_eq(state.player_won, outcome.won, "the slammer keeps what flipped")
	check_eq(state.opponent_won.size(), 0, "nothing handed over")
	check_eq(state.stack.size() + outcome.won.size(), 40, "the rest stays in the stack")


func test_other_rules_let_a_miss_stay_a_miss() -> void:
	var rules := MatchRules.new(_bare_tuning())
	for rule: MatchEnums.HouseRule in [
			MatchEnums.HouseRule.NONE, MatchEnums.HouseRule.TWO_SLAMS,
			MatchEnums.HouseRule.DOUBLE_STACK, MatchEnums.HouseRule.CHOOSE_TOP]:
		var rng := _rng(SEED)
		var state := _state(rules, 3, rng)
		state.house_rule = rule
		rules.resolve_slam(state, SlamAttempt.make(0.0, 0.0), rng)
		check_eq(state.stack.size(), 6, "rule %d: a miss leaves the stack alone" % rule)


func test_combined_rules_act_like_both_parts() -> void:
	var combo := MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS
	var tall := MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP
	check_eq(MatchRules.stake_size(tall, 3), 6, "double-choose-top stakes double")
	check(MatchRules.player_orders_top(tall), "double-choose-top lets the player order the top")
	check_eq(MatchRules.stake_size(combo, 3), 3, "two-slams-miss stakes n")
	check(not MatchRules.player_orders_top(combo), "two-slams-miss keeps the stack as built")
	var player := MatchEnums.Side.PLAYER
	var opponent := MatchEnums.Side.OPPONENT
	var tuning := _bare_tuning()
	tuning.base_p = 0.5
	check_eq(_turn_log(MatchRules.new(tuning), 2, tall), [[player, 0], [opponent, 0]], "double-choose-top takes one slam a turn")
	var rules := MatchRules.new(_bare_tuning())
	var rng := _rng(SEED)
	var state := _state(rules, 3, rng)
	state.house_rule = combo
	var outcome := rules.resolve_slam(state, SlamAttempt.make(0.0, 0.0), rng)
	check(state.is_over(), "two-slams-miss: a miss hands the stack over")
	check_eq(outcome.handed_over.size(), 6, "the outcome lists the handed-over pogs")
	check_eq(state.opponent_won, outcome.handed_over, "they went to the other side")


func test_handed_over_is_empty_without_a_miss_rule() -> void:
	var rules := MatchRules.new(_bare_tuning())
	var rng := _rng(SEED)
	var state := _state(rules, 3, rng)
	check(rules.resolve_slam(state, SlamAttempt.make(0.0, 0.0), rng).handed_over.is_empty(), "nothing handed over")


func test_double_stack_doubles_both_stakes() -> void:
	for n: int in [1, 3, 5]:
		check_eq(MatchRules.stake_size(MatchEnums.HouseRule.DOUBLE_STACK, n), 2 * n, "double stack stakes 2 x %d" % n)
		for rule: MatchEnums.HouseRule in [
				MatchEnums.HouseRule.NONE, MatchEnums.HouseRule.TWO_SLAMS,
				MatchEnums.HouseRule.MISS_HANDS_STACK, MatchEnums.HouseRule.CHOOSE_TOP]:
			check_eq(MatchRules.stake_size(rule, n), n, "rule %d stakes n" % rule)
	# The opponent's stake is the same doubled number, so the stack is 4n tall.
	var rules := MatchRules.new(MatchTuning.new())
	var doubled := MatchRules.stake_size(MatchEnums.HouseRule.DOUBLE_STACK, 3)
	var stack := rules.build_stack(_pogs("p", doubled), _pogs("o", doubled), _rng(SEED))
	check_eq(stack.size(), 12, "n = 3 builds a stack of 4n")


func test_choose_top_puts_the_chosen_order_on_top() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var player := _pogs("p", 4)
	var chosen: Array[PogData] = [player[2], player[0], player[3], player[1]]
	var opponent := _pogs("o", 4)
	var stack := rules.build_stack(chosen, opponent, _rng(SEED), MatchEnums.HouseRule.CHOOSE_TOP)
	check_eq(stack.size(), 8, "stack holds both stakes")
	check_eq(stack.slice(0, 4), chosen, "the chosen pogs are on top, in that order")
	check_eq(stack.slice(4), opponent, "the opponent's pogs stay as built")
	check(MatchRules.player_orders_top(MatchEnums.HouseRule.CHOOSE_TOP), "choose top asks the player")
	check(not MatchRules.player_orders_top(MatchEnums.HouseRule.TWO_SLAMS), "other rules do not")
	var shuffled := rules.build_stack(chosen, opponent, _rng(SEED), MatchEnums.HouseRule.TWO_SLAMS)
	check(shuffled.slice(0, 4) != chosen or shuffled.slice(4) != opponent, "any other rule still shuffles")


## Seeded whole matches under every rule: they finish, and no pog is made or lost.
func test_matches_under_every_rule_finish_and_conserve_pogs() -> void:
	var rules := MatchRules.new(MatchTuning.new())
	var template := OpponentTemplate.new()
	template.accuracy_mean = 0.55
	template.accuracy_spread = 0.15
	template.slammer = SlammerData.new()
	for rule: MatchEnums.HouseRule in MatchEnums.HouseRule.values():
		var rng := _rng(SEED)
		for _i: int in 30:
			var n := MatchRules.stake_size(rule, 3)
			var state := MatchState.new()
			state.opponent = template
			state.player_slammer = SlammerData.new()
			state.house_rule = rule
			state.stake_per_side = n
			state.stack = rules.build_stack(_pogs("p", n), _pogs("o", n), rng, rule)
			var all_pogs := state.stack.duplicate()
			while not state.is_over() and state.slam_count < 500:
				rules.resolve_slam(state, OpponentAI.make_attempt(template, rng), rng)
			check(state.is_over(), "rule %d: the match finishes" % rule)
			check_eq(state.player_won.size() + state.opponent_won.size(), 2 * n, "rule %d: every pog is won" % rule)
			for pog: PogData in all_pogs:
				check(state.player_won.has(pog) != state.opponent_won.has(pog), "rule %d: %s is won once" % [rule, pog.id])


func test_bato_bato_pik_all_pairs() -> void:
	var bato := MatchEnums.Hand.BATO
	var papel := MatchEnums.Hand.PAPEL
	var gunting := MatchEnums.Hand.GUNTING
	var rows: Array[Array] = [
		[bato, bato, 0], [bato, papel, -1], [bato, gunting, 1],
		[papel, bato, 1], [papel, papel, 0], [papel, gunting, -1],
		[gunting, bato, -1], [gunting, papel, 1], [gunting, gunting, 0],
	]
	for row: Array in rows:
		check_eq(MatchRules.bato_bato_pik(row[0], row[1]), row[2], "hand %d vs %d" % [row[0], row[1]])


func test_accepts_stake_bounds() -> void:
	var template := OpponentTemplate.new()
	template.min_stake = 2
	template.max_stake = 5
	check(not OpponentAI.accepts_stake(template, 1), "below min is refused")
	check(OpponentAI.accepts_stake(template, 2), "min is accepted")
	check(OpponentAI.accepts_stake(template, 5), "max is accepted")
	check(not OpponentAI.accepts_stake(template, 6), "above max is refused")


func test_pick_stake_pogs() -> void:
	var template := OpponentTemplate.new()
	template.id = &"steady"
	var pogs := OpponentAI.pick_stake_pogs(template, 8, _rng(SEED))
	check_eq(pogs.size(), 8, "n pogs")
	var ids: Dictionary = {}
	var colors: Dictionary = {}
	for pog: PogData in pogs:
		ids[pog.id] = true
		colors[pog.color] = true
		check_eq(pog.rarity, PogData.Rarity.COMMON, "pogs are commons")
	check_eq(ids.size(), 8, "ids are unique")
	check_eq(colors.size(), 8, "colours vary")
	var again := OpponentAI.pick_stake_pogs(template, 8, _rng(SEED))
	check_eq(again.map(_color_of), pogs.map(_color_of), "same seed, same colours")


func test_make_attempt_follows_the_template() -> void:
	var template := OpponentTemplate.new()
	template.accuracy_mean = 0.55
	template.accuracy_spread = 0.15
	var rng := _rng(SEED)
	var aim_sum := 0.0
	var power_sum := 0.0
	var differed := false
	for _i: int in 2000:
		var attempt := OpponentAI.make_attempt(template, rng)
		aim_sum += attempt.aim_accuracy
		power_sum += attempt.power_accuracy
		differed = differed or attempt.aim_accuracy != attempt.power_accuracy
	check(absf(aim_sum / 2000.0 - 0.55) < 0.05, "aim mean is %f" % (aim_sum / 2000.0))
	check(absf(power_sum / 2000.0 - 0.55) < 0.05, "power mean is %f" % (power_sum / 2000.0))
	check(differed, "aim and power are sampled separately")


func test_make_attempt_is_clamped() -> void:
	var template := OpponentTemplate.new()
	template.accuracy_mean = 0.5
	template.accuracy_spread = 5.0
	var rng := _rng(SEED)
	for _i: int in 200:
		var attempt := OpponentAI.make_attempt(template, rng)
		check(attempt.aim_accuracy >= 0.0 and attempt.aim_accuracy <= 1.0, "aim in 0..1")
		check(attempt.power_accuracy >= 0.0 and attempt.power_accuracy <= 1.0, "power in 0..1")


func test_pick_hand_is_uniform() -> void:
	var rng := _rng(SEED)
	var counts: Array[int] = [0, 0, 0]
	for _i: int in 3000:
		counts[OpponentAI.pick_hand(rng)] += 1
	for count: int in counts:
		check(absf(count / 3000.0 - 1.0 / 3.0) < 0.05, "hand counts are even: %s" % [counts])


func test_opponent_templates() -> void:
	# file name: [mean, spread, min stake, max stake]
	var expected: Dictionary = {
		&"newbie": [0.35, 0.20, 1, 3],
		&"steady": [0.55, 0.15, 2, 5],
		&"risky": [0.50, 0.30, 4, 8],
		&"sharp": [0.75, 0.10, 3, 6],
	}
	for id: StringName in expected:
		var template := load("res://data/opponents/%s.tres" % id) as OpponentTemplate
		if template == null:
			check(false, "%s.tres loads as OpponentTemplate" % id)
			continue
		var row: Array = expected[id]
		check_eq(template.id, id, "%s id" % id)
		check(not template.display_name.is_empty(), "%s has a name" % id)
		check(is_equal_approx(template.accuracy_mean, row[0]), "%s mean" % id)
		check(is_equal_approx(template.accuracy_spread, row[1]), "%s spread" % id)
		check_eq(template.min_stake, row[2], "%s min stake" % id)
		check_eq(template.max_stake, row[3], "%s max stake" % id)
		check(template.slammer != null, "%s has a slammer" % id)


## A tuning with every outcome term off and no clamping, so one term can be tested alone.
func _bare_tuning() -> MatchTuning:
	var tuning := MatchTuning.new()
	tuning.base_p = 0.0
	tuning.skill_weight = 0.0
	tuning.min_p = 0.0
	tuning.max_p = 1.0
	tuning.top_bonus = 0.0
	tuning.bigat_strength = 0.0
	tuning.gilid_penalty = 0.0
	return tuning


func _rng(seed_value: int) -> RandomNumberGenerator:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	return rng


func _pogs(prefix: String, count: int) -> Array[PogData]:
	var pogs: Array[PogData] = []
	for i: int in count:
		pogs.append(PogData.make(StringName("%s%d" % [prefix, i]), prefix))
	return pogs


func _ids(pogs: Array[PogData]) -> Array[StringName]:
	var ids: Array[StringName] = []
	for pog: PogData in pogs:
		ids.append(pog.id)
	return ids


func _color_of(pog: PogData) -> Color:
	return pog.color


func _state(rules: MatchRules, n: int, rng: RandomNumberGenerator) -> MatchState:
	var state := MatchState.new()
	state.opponent = OpponentTemplate.new()
	state.opponent.slammer = SlammerData.new()
	state.player_slammer = SlammerData.new()
	state.stake_per_side = n
	state.stack = rules.build_stack(_pogs("p", n), _pogs("o", n), rng)
	return state


## Who slammed and the slams left counted in that turn, for a few slams that flip nothing.
func _turn_log(rules: MatchRules, slams: int, house_rule: MatchEnums.HouseRule = MatchEnums.HouseRule.NONE) -> Array:
	var rng := _rng(SEED)
	var state := _state(rules, 3, rng)
	state.house_rule = house_rule
	var rows: Array = []
	for _i: int in slams:
		var outcome := rules.resolve_slam(state, SlamAttempt.make(0.0, 0.0), rng)
		rows.append([outcome.slammer_side, state.slams_this_turn])
	return rows


## Every landing and winner of one seeded match, as text.
func _match_log(rules: MatchRules, seed_value: int) -> Array[String]:
	var rng := _rng(seed_value)
	var state := _state(rules, 5, rng)
	var entries: Array[String] = []
	while not state.is_over() and state.slam_count < 200:
		var outcome := rules.resolve_slam(state, SlamAttempt.make(0.7, 0.7), rng)
		entries.append("%s %s" % [outcome.landings, _ids(outcome.won)])
	return entries
