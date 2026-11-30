class_name Bracket
extends RefCounted
## The fiesta tournament bracket (GDD §6): single elimination, 8 players, 3 rounds.
## Pure logic. The player's matches are played elsewhere; this only advances the draw.

## The player's slot id.
const PLAYER_ID := &"player"
const FIELD_SIZE := 8
## Round names, first round to final.
const ROUND_NAMES: Array[String] = ["Quarterfinals", "Semifinals", "Finals"]
## Strength used for an id the bracket has no strength for (never happens with a valid save).
const _DEFAULT_STRENGTH := 0.5

## Entrants of every round so far. _rounds[r] holds round r's players; slots 2k and 2k+1 play each other,
## and _rounds[r + 1][k] is the winner. Index 0 is the seeded draw.
var _rounds: Array[Array] = []
## Rounds the player has won. The current round while the player is still in.
var _round: int = 0
var _player_alive: bool = true
## NPC id -> strength, 0..1.
var _strength: Dictionary[StringName, float] = {}


## The player plus 7 NPCs, shuffled into the 8 slots with rng. Returns null unless 7 NPCs with a
## distinct id and an opponent template are given.
static func make(npcs: Array[NpcData], rng: RandomNumberGenerator) -> Bracket:
	if npcs.size() != FIELD_SIZE - 1:
		return null
	var bracket := Bracket.new()
	var draw: Array[StringName] = [PLAYER_ID]
	for npc: NpcData in npcs:
		if npc.opponent == null or draw.has(npc.id):
			return null
		draw.append(npc.id)
		bracket._strength[npc.id] = strength_of(npc.opponent)
	# Fisher-Yates with the passed rng: Array.shuffle() uses the global generator.
	for i: int in range(draw.size() - 1, 0, -1):
		var j := rng.randi_range(0, i)
		var swap := draw[i]
		draw[i] = draw[j]
		draw[j] = swap
	bracket._rounds.append(draw)
	return bracket


## How well an NPC plays, 0..1: its mean accuracy.
static func strength_of(template: OpponentTemplate) -> float:
	return template.accuracy_mean


## Chance that a beats b in a match between two NPCs.
static func win_chance(strength_a: float, strength_b: float) -> float:
	var total := strength_a + strength_b
	return 0.5 if total <= 0.0 else strength_a / total


func round_count() -> int:
	return ROUND_NAMES.size()


## Rounds the player has won so far.
func rounds_won() -> int:
	return _round


## "Quarterfinals", "Semifinals" or "Finals": the round the player is in, or went out in.
func round_name() -> String:
	return ROUND_NAMES[mini(_round, ROUND_NAMES.size() - 1)]


## The player's next opponent, or &"" when the run is over.
func opponent_for_player() -> StringName:
	if is_over():
		return &""
	var entrants := _rounds[_round]
	return entrants[entrants.find(PLAYER_ID) ^ 1]


func is_over() -> bool:
	return not _player_alive or _round >= round_count()


func player_won_tournament() -> bool:
	return _player_alive and _round >= round_count()


## Records the player's match. The rest of the round is decided by strength using rng.
## A loss ends the run. Ignored once the bracket is over.
func report_player_result(won: bool, rng: RandomNumberGenerator) -> void:
	if is_over():
		return
	var entrants := _rounds[_round]
	var winners: Array[StringName] = []
	for pair: int in entrants.size() / 2:
		var a: StringName = entrants[pair * 2]
		var b: StringName = entrants[pair * 2 + 1]
		if a == PLAYER_ID or b == PLAYER_ID:
			winners.append(PLAYER_ID if won else (b if a == PLAYER_ID else a))
		else:
			var chance := win_chance(_strength.get(a, _DEFAULT_STRENGTH), _strength.get(b, _DEFAULT_STRENGTH))
			winners.append(a if rng.randf() < chance else b)
	_rounds.append(winners)
	if won:
		_round += 1
	else:
		_player_alive = false


## Everyone in the given round (0 = quarterfinals), in bracket order. Empty for a round not reached.
func entrants(round_index: int) -> Array[StringName]:
	var found: Array[StringName] = []
	if round_index >= 0 and round_index < _rounds.size():
		found.assign(_rounds[round_index])
	return found


## Plain JSON for the save file.
func to_dict() -> Dictionary:
	var rounds: Array = []
	for round_ids: Array[StringName] in _rounds:
		rounds.append(round_ids.map(func(id: StringName) -> String: return String(id)))
	return {"rounds": rounds, "round": _round, "player_alive": _player_alive, "strength": _strength.duplicate()}


## From to_dict. Only call with data that passed is_valid_dict.
static func from_dict(data: Dictionary) -> Bracket:
	var bracket := Bracket.new()
	for entry: Array in data["rounds"]:
		var round_ids: Array[StringName] = []
		for id: String in entry:
			round_ids.append(StringName(id))
		bracket._rounds.append(round_ids)
	bracket._round = int(data["round"])
	bracket._player_alive = data["player_alive"]
	for id: String in data["strength"]:
		bracket._strength[StringName(id)] = float(data["strength"][id])
	return bracket


## Whether from_dict can rebuild a consistent bracket from this save entry.
static func is_valid_dict(data: Variant) -> bool:
	if not (data is Dictionary and data.get("rounds") is Array and data.get("strength") is Dictionary
			and data.get("player_alive") is bool and _is_number(data.get("round"))):
		return false
	var rounds: Array = data["rounds"]
	var alive: bool = data["player_alive"]
	var round_index := int(data["round"])
	# In: round r is under way and rounds 0..r exist. Out in round r: round r + 1 holds that round's winners.
	if (round_index != data["round"] or round_index < 0 or round_index > ROUND_NAMES.size()
			or (not alive and round_index >= ROUND_NAMES.size())
			or rounds.size() != round_index + (1 if alive else 2)):
		return false
	for r: int in rounds.size():
		if not (rounds[r] is Array and rounds[r].size() == FIELD_SIZE >> r
				and rounds[r].all(func(id: Variant) -> bool: return id is String)):
			return false
		if r > 0 and not rounds[r].all(func(id: String) -> bool: return rounds[r - 1].has(id)):
			return false
	if not (rounds[0].has(String(PLAYER_ID)) and data["strength"].values().all(_is_number)):
		return false
	return not alive or round_index >= ROUND_NAMES.size() or rounds[round_index].has(String(PLAYER_ID))


static func _is_number(value: Variant) -> bool:
	return value is float or value is int
