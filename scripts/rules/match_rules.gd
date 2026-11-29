class_name MatchRules
extends RefCounted
## Owner: feat/match-rules. Pure match logic, no nodes (GDD §3.1, §3.3).

## How a won pog can be shown, and how often. Cosmetic only: all of them are won.
const _WON_LANDINGS: Array[MatchEnums.Landing] = [
	MatchEnums.Landing.FACE_UP, MatchEnums.Landing.EDGE, MatchEnums.Landing.KNOCKED_AWAY,
]
const _WON_LANDING_WEIGHTS: Array[float] = [0.7, 0.1, 0.2]

## Each hand mapped to the hand it beats.
const _BEATS: Dictionary = {
	MatchEnums.Hand.BATO: MatchEnums.Hand.GUNTING,
	MatchEnums.Hand.GUNTING: MatchEnums.Hand.PAPEL,
	MatchEnums.Hand.PAPEL: MatchEnums.Hand.BATO,
}

## Slams a turn takes under each house rule that changes it; every other rule takes one.
const _SLAMS_PER_TURN: Dictionary = {MatchEnums.HouseRule.TWO_SLAMS: 2, MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS: 2}

## How many pogs each chosen n becomes under each house rule that changes the stake; every other rule takes n.
const _STAKE_MULTIPLIER: Dictionary = {MatchEnums.HouseRule.DOUBLE_STACK: 2, MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP: 2}

## House rules where a slam that wins nothing hands the rest of the stack to the other side.
const _MISS_HANDS_STACK_RULES: Array[MatchEnums.HouseRule] = [
	MatchEnums.HouseRule.MISS_HANDS_STACK, MatchEnums.HouseRule.TWO_SLAMS_MISS_HANDS,
]

## House rules where the player's staked pogs keep the order they chose, on top of the stack.
const _PLAYER_ORDERS_TOP_RULES: Array[MatchEnums.HouseRule] = [
	MatchEnums.HouseRule.CHOOSE_TOP, MatchEnums.HouseRule.DOUBLE_CHOOSE_TOP,
]

var tuning: MatchTuning


func _init(p_tuning: MatchTuning) -> void:
	tuning = p_tuning


## Pogs each side stakes when the player picks n, under house_rule (the stake picker's n counts pairs for DOUBLE_STACK).
static func stake_size(house_rule: MatchEnums.HouseRule, n: int) -> int:
	return n * _STAKE_MULTIPLIER.get(house_rule, 1)


## Whether the player chooses the order of their staked pogs before the stack is built.
static func player_orders_top(house_rule: MatchEnums.HouseRule) -> bool:
	return house_rule in _PLAYER_ORDERS_TOP_RULES


## Both sides' staked pogs shuffled into one face-down stack. Index 0 = top.
## Under CHOOSE_TOP nothing is shuffled: the player's pogs, in the order given, sit on top of the opponent's.
func build_stack(player_pogs: Array[PogData], opponent_pogs: Array[PogData], rng: RandomNumberGenerator,
		house_rule: MatchEnums.HouseRule = MatchEnums.HouseRule.NONE) -> Array[PogData]:
	var stack: Array[PogData] = player_pogs.duplicate()
	stack.append_array(opponent_pogs)
	if player_orders_top(house_rule):
		return stack
	# Fisher-Yates by hand: Array.shuffle() ignores the seeded rng.
	for i: int in range(stack.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swapped := stack[i]
		stack[i] = stack[j]
		stack[j] = swapped
	return stack


## Chance (min_p..max_p) that the pog at index_from_top ends not face-down.
func flip_probability(attempt: SlamAttempt, slammer: SlammerData, surface_bonus: float, index_from_top: int) -> float:
	var skill := attempt.aim_accuracy * attempt.power_accuracy
	var slammer_bonus := slammer.bigat * tuning.bigat_strength - slammer.gilid * tuning.gilid_penalty
	var depth_fraction := float(index_from_top) / tuning.top_bonus_depth
	var top := tuning.top_bonus * maxf(0.0, 1.0 - depth_fraction)
	return clampf(
			tuning.base_p + skill * tuning.skill_weight + slammer_bonus + surface_bonus + top,
			tuning.min_p, tuning.max_p)


## Resolves one slam by state.turn: rolls every pog, moves won pogs to that side,
## removes them from the stack, increments slam_count and, after the turn's last slam
## (see state.house_rule), passes the turn.
func resolve_slam(state: MatchState, attempt: SlamAttempt, rng: RandomNumberGenerator) -> SlamOutcome:
	var outcome := SlamOutcome.new()
	outcome.slammer_side = state.turn
	outcome.attempt = attempt
	outcome.stack_before = state.stack.duplicate()
	var slammer := state.slammer_for(state.turn)
	var remaining: Array[PogData] = []
	for i: int in outcome.stack_before.size():
		var pog := outcome.stack_before[i]
		if rng.randf() < flip_probability(attempt, slammer, state.surface_bonus, i):
			var pick := rng.rand_weighted(PackedFloat32Array(_WON_LANDING_WEIGHTS))
			outcome.landings.append(_WON_LANDINGS[pick])
			outcome.won.append(pog)
		else:
			outcome.landings.append(MatchEnums.Landing.FACE_DOWN)
			remaining.append(pog)
	state.stack = remaining
	var player_slammed := state.turn == MatchEnums.Side.PLAYER
	var pile := state.player_won if player_slammed else state.opponent_won
	pile.append_array(outcome.won)
	if outcome.won.is_empty() and state.house_rule in _MISS_HANDS_STACK_RULES:
		# The miss gives the rest away, which also ends the match: the stack is empty.
		outcome.handed_over = state.stack.duplicate()
		(state.opponent_won if player_slammed else state.player_won).append_array(state.stack)
		state.stack = []
	state.slam_count += 1
	state.slams_this_turn += 1
	if state.slams_this_turn >= _SLAMS_PER_TURN.get(state.house_rule, 1):
		state.slams_this_turn = 0
		state.turn = MatchEnums.Side.OPPONENT if player_slammed else MatchEnums.Side.PLAYER
	return outcome


## 1 if a wins, -1 if b wins, 0 on a tie (replay).
static func bato_bato_pik(a: MatchEnums.Hand, b: MatchEnums.Hand) -> int:
	if a == b:
		return 0
	return 1 if _BEATS[a] == b else -1
