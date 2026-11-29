class_name Tournament
extends RefCounted
## The fiesta tournament run in progress (GDD §6): entry fee, bracket, no-risk matches, prizes.
## Pure logic. GameState owns the one instance (null when none), saves it and hands out the prizes.

## Story flag set when the player wins the tournament.
const WON_FLAG := &"won_fiesta_tournament"
## The entry fee in commons (GDD §5 pog values: common 1, uncommon 3, rare 10, legendary 30).
## 20 is the price of the Tingga slammer, the dearest in the store: a real sink, but a new game's
## 14-pog bag (worth 29) can already pay it, so the tournament never needs grinding.
const ENTRY_FEE := 20
## [id, name, rarity, face colour]. Deliberately not in PogCatalogue, so no blind pack or shop can give it.
const _PRIZE_POG: Array = [&"hari_ng_fiesta", "Hari ng Fiesta", PogData.Rarity.LEGENDARY, "ff7a1a"]
## [id, name, bigat, gilid]. A little better than any store slammer, still a trade-off.
const _PRIZE_SLAMMER: Array = [&"pamato_ng_kampeon", "Pamato ng Kampeon", 0.75, 0.6]

## Null until enter succeeds.
var bracket: Bracket
var _rng: RandomNumberGenerator


## Whether the bag can pay the entry fee.
static func can_enter(bag: Array[PogData]) -> bool:
	var value := 0
	for pog: PogData in bag:
		value += GameState.pog_value(pog)
	return value >= ENTRY_FEE


## Takes the fee out of the bag and draws the bracket from the 7 NPCs, using rng for the draw and for
## every later result. Fee rule, as GameState's store prices: pogs go lowest rarity first until the fee is
## covered, no change is given, so the last pog may overpay. Move a rare to the album to keep it safe.
## False, with the bag untouched, if the bag is too poor, this tournament has started already, or the NPCs
## are not 7 different ones that play pogs.
func enter(bag: Array[PogData], npcs: Array[NpcData], rng: RandomNumberGenerator) -> bool:
	if bracket != null or not can_enter(bag):
		return false
	var draw := Bracket.make(npcs, rng)
	if draw == null:
		return false
	var paid := 0
	for rarity: int in PogData.Rarity.size():
		for pog: PogData in bag.duplicate():
			if paid < ENTRY_FEE and pog.rarity == rarity:
				bag.erase(pog)
				paid += GameState.pog_value(pog)
	bracket = draw
	_rng = rng
	return true


## Always false: a tournament match never takes staked pogs from the bag or gives the opponent's.
func stake_at_risk() -> bool:
	return false


func opponent_for_player() -> StringName:
	return bracket.opponent_for_player()


func is_over() -> bool:
	return bracket.is_over()


func player_won() -> bool:
	return bracket.player_won_tournament()


## Records the player's match in the bracket and nothing else: no pogs move. Returns a line for the
## result screen. The match controller calls this instead of GameState.apply_match_result.
func apply_match_result(won: bool) -> String:
	var played := bracket.round_name()
	bracket.report_player_result(won, _rng)
	if bracket.player_won_tournament():
		return "Champion! You won the fiesta tournament."
	if bracket.is_over():
		return "Knocked out in the %s. You can enter again later." % played
	return "%s won! Next up: %s." % [played, bracket.round_name()]


## A new pog each call: the unique legendary prize.
func prize_pog() -> PogData:
	return PogData.make(_PRIZE_POG[0], _PRIZE_POG[1], _PRIZE_POG[2], Color.html(_PRIZE_POG[3]))


## A new slammer each call: the unique prize.
func prize_slammer() -> SlammerData:
	return SlammerData.make(_PRIZE_SLAMMER[0], _PRIZE_SLAMMER[1], _PRIZE_SLAMMER[2], _PRIZE_SLAMMER[3])


## Plain JSON for the save file.
func to_dict() -> Dictionary:
	return {"bracket": bracket.to_dict()}


## From to_dict. Only call with data that passed is_valid_dict. Results from now on use a fresh rng.
static func from_dict(data: Dictionary) -> Tournament:
	var tournament := Tournament.new()
	tournament.bracket = Bracket.from_dict(data["bracket"])
	tournament._rng = RandomNumberGenerator.new()
	tournament._rng.randomize()
	return tournament


## Whether from_dict can rebuild a tournament in progress from this save entry.
static func is_valid_dict(data: Variant) -> bool:
	return (data is Dictionary and Bracket.is_valid_dict(data.get("bracket"))
			and not Bracket.from_dict(data["bracket"]).is_over())
