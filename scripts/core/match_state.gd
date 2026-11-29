class_name MatchState
extends RefCounted
## The full state of one match in progress (GDD §3.1). Mutated only by MatchRules.

var opponent: OpponentTemplate
var player_slammer: SlammerData
## Pogs per side (n); the stack starts at 2n.
var stake_per_side: int = 0
## Added to every pog's flip probability; set by the area's surface (GDD §4).
var surface_bonus: float = 0.0
## The rival's house rule (GDD §4); NONE for regular NPCs.
var house_rule: MatchEnums.HouseRule = MatchEnums.HouseRule.NONE
## Shared stack, face-down. Index 0 = top.
var stack: Array[PogData] = []
var player_won: Array[PogData] = []
var opponent_won: Array[PogData] = []
var turn: MatchEnums.Side = MatchEnums.Side.PLAYER
var slam_count: int = 0
## Slams taken in the current turn (house rules such as TWO_SLAMS use it).
var slams_this_turn: int = 0


func is_over() -> bool:
	return stack.is_empty()


func slammer_for(side: MatchEnums.Side) -> SlammerData:
	return player_slammer if side == MatchEnums.Side.PLAYER else opponent.slammer
