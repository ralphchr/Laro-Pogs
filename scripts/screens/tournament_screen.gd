class_name TournamentScreen
extends MenuScreen
## Owner: feat/plaza-finale. The fiesta tournament board (GDD §6): the bracket, the entry fee, the
## way in, the player's next match and, after the final, the result and the prize.

const NPC_DIR := "res://data/npcs"
## Rivals invited to each fiesta field; the remaining places go to pog-playing residents.
const FIELD_RIVALS := 3
## A column of the board is at least this wide, in pixels.
const COLUMN_WIDTH := 220
const PLAYER_COLOR := Color("1f4f9e")

## Draws the field and the bracket. Randomised when the screen is made; tests seed it.
var rng := RandomNumberGenerator.new()

@onready var _info: Label = %Info
@onready var _rounds: HBoxContainer = %Rounds
@onready var _status: Label = %Status
@onready var _enter: Button = %Enter
@onready var _play: Button = %Play


## Every resident of the barangay, in file-name order.
static func residents() -> Array[NpcData]:
	var found: Array[NpcData] = []
	# Not DirAccess: an exported game only lists these files through ResourceLoader.
	for file: String in ResourceLoader.list_directory(NPC_DIR):
		if file.ends_with(".tres"):
			found.append(SceneFlow.npc_data(file.get_basename()))
	return found


## The 7 who join the player: up to FIELD_RIVALS rivals and the rest pog-playing residents, both
## shuffled with p_rng. Falls back to extra rivals or residents when a smaller pool is short of one
## kind. Empty when fewer than 7 residents play.
static func pick_opponents(npcs: Array[NpcData], p_rng: RandomNumberGenerator) -> Array[NpcData]:
	var rivals: Array[NpcData] = []
	var others: Array[NpcData] = []
	for npc: NpcData in npcs:
		if npc.opponent == null:
			continue
		if npc.is_rival:
			rivals.append(npc)
		else:
			others.append(npc)
	_shuffle(rivals, p_rng)
	_shuffle(others, p_rng)
	var places := Bracket.FIELD_SIZE - 1
	var rival_count := mini(rivals.size(), FIELD_RIVALS)
	var other_count := mini(others.size(), places - rival_count)
	var picked: Array[NpcData] = []
	picked.append_array(rivals.slice(0, rival_count))
	picked.append_array(others.slice(0, other_count))
	if picked.size() < places:
		picked.append_array(rivals.slice(rival_count, rival_count + (places - picked.size())))
	if picked.size() < places:
		picked.append_array(others.slice(other_count, other_count + (places - picked.size())))
	if picked.size() < places:
		picked.clear()
	return picked


## Fisher-Yates by hand: Array.shuffle() ignores the seeded rng.
static func _shuffle(list: Array[NpcData], p_rng: RandomNumberGenerator) -> void:
	for i: int in range(list.size() - 1, 0, -1):
		var j := p_rng.randi_range(0, i)
		var swapped := list[i]
		list[i] = list[j]
		list[j] = swapped


## "Fiesta King (legendary pog, in your album) and Champion's Pamato (slammer)".
static func prize_text() -> String:
	var prizes := Tournament.new()
	return "%s (legendary pog, in your album) and %s (slammer)" % [
			prizes.prize_pog().display_name, prizes.prize_slammer().display_name]


func _ready() -> void:
	super()
	rng.randomize()
	_enter.pressed.connect(_on_enter)
	_play.pressed.connect(_on_play)


func _refresh() -> void:
	var running := GameState.tournament
	# A finished run is gone from GameState; the last one played can still be shown.
	var shown: Tournament = running if running != null else SceneFlow.last_tournament
	_info.text = ("8 players · single elimination · 3 matches · staked pogs are not at risk\n"
			+ "Entry fee: pogs worth %s, cheapest first, no change. Your bag is worth %s.") % [
			commons(Tournament.ENTRY_FEE), commons(GameState.bag_value())]
	_build_board(shown)
	_status.text = _status_text(running, shown)
	_enter.text = "Enter (%s)" % commons(Tournament.ENTRY_FEE)
	_enter.visible = running == null
	_enter.disabled = not GameState.can_enter_tournament()
	_play.visible = running != null
	_play.disabled = running == null


## One column per round and one for the champion; the two of a match sit together.
func _build_board(shown: Tournament) -> void:
	clear(_rounds)
	var headings: Array[String] = Bracket.ROUND_NAMES.duplicate()
	headings.append("Champion")
	for round_index: int in headings.size():
		var column := VBoxContainer.new()
		column.custom_minimum_size.x = COLUMN_WIDTH
		column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		_rounds.add_child(column)
		var heading := _clipped_label(headings[round_index])
		heading.theme_type_variation = &"Heading"
		column.add_child(heading)
		# Centred under level headings, so each round sits between the matches that feed it.
		var matches := VBoxContainer.new()
		matches.size_flags_vertical = Control.SIZE_EXPAND_FILL
		matches.alignment = BoxContainer.ALIGNMENT_CENTER
		matches.add_theme_constant_override(&"separation", 12)
		column.add_child(matches)
		var ids: Array[StringName] = []
		if shown != null:
			ids = shown.bracket.entrants(round_index)
		var pair: VBoxContainer
		for slot: int in Bracket.FIELD_SIZE >> round_index:
			if slot % 2 == 0:
				pair = VBoxContainer.new()
				pair.add_theme_constant_override(&"separation", -4)
				matches.add_child(pair)
			var id: StringName = ids[slot] if slot < ids.size() else &""
			var label := _clipped_label(_entrant_name(id))
			label.theme_type_variation = &"Small"
			if id == Bracket.PLAYER_ID:
				label.add_theme_color_override(&"font_color", PLAYER_COLOR)
			pair.add_child(label)


func _status_text(running: Tournament, shown: Tournament) -> String:
	if running != null:
		return "%s: you play %s." % [running.bracket.round_name(),
				_entrant_name(running.opponent_for_player())]
	if GameState.has_flag(Tournament.WON_FLAG):
		return "Champion! Your prize: %s." % prize_text()
	var text := ""
	if shown != null and shown.is_over():
		text = "Knocked out in the %s. " % shown.bracket.round_name()
	if GameState.can_enter_tournament():
		return text + "Win three matches to take %s." % prize_text()
	return text + "You need more pogs to enter. Trade junk or win some from your neighbours."


func _entrant_name(id: StringName) -> String:
	if id == &"":
		return "—"
	if id == Bracket.PLAYER_ID:
		return "%s (you)" % GameState.player_name
	var npc := SceneFlow.npc_data(id)
	return npc.display_name if npc else String(id)


func _on_enter() -> void:
	SceneFlow.last_tournament = null
	if GameState.enter_tournament(pick_opponents(residents(), rng), rng):
		# Enter is hidden now, so a controller needs the focus moved on.
		_focus_first()


func _on_play() -> void:
	SceneFlow.request_tournament_match()
	close()
