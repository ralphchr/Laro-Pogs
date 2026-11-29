class_name OpponentAI
extends RefCounted
## Owner: feat/match-rules. How opponents decide and play (GDD §4).

## Look of the generated placeholder pogs; only the hue varies.
const _PLACEHOLDER_SATURATION := 0.6
const _PLACEHOLDER_VALUE := 0.9


## Whether the opponent accepts n pogs per side.
static func accepts_stake(template: OpponentTemplate, n: int) -> bool:
	return n >= template.min_stake and n <= template.max_stake


## The opponent's n staked pogs (prototype: generated commons).
static func pick_stake_pogs(template: OpponentTemplate, n: int, rng: RandomNumberGenerator) -> Array[PogData]:
	var pogs: Array[PogData] = []
	var first_hue := rng.randf()
	for i: int in n:
		var hue := fposmod(first_hue + float(i) / n, 1.0)
		pogs.append(PogData.make(
				StringName("%s_common_%d" % [template.id, i]),
				"%s pog %d" % [template.display_name, i + 1],
				PogData.Rarity.COMMON,
				Color.from_hsv(hue, _PLACEHOLDER_SATURATION, _PLACEHOLDER_VALUE)))
	return pogs


## A slam sampled from the template's accuracy mean and spread.
static func make_attempt(template: OpponentTemplate, rng: RandomNumberGenerator) -> SlamAttempt:
	# SlamAttempt.make clamps both to 0..1.
	var aim := rng.randfn(template.accuracy_mean, template.accuracy_spread)
	var power := rng.randfn(template.accuracy_mean, template.accuracy_spread)
	return SlamAttempt.make(aim, power)


static func pick_hand(rng: RandomNumberGenerator) -> MatchEnums.Hand:
	return rng.randi_range(0, MatchEnums.Hand.size() - 1) as MatchEnums.Hand
