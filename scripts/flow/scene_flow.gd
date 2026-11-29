extends Node
## Autoload "SceneFlow". Owner: feat/flow-world. Moves between the title, the street and matches,
## and opens full-screen menus. Dialogue calls it from mutations, e.g. `do SceneFlow.request_match("rival_1")`.
## Those calls run while the balloon is still open, so they are queued and run when it closes.

const TITLE_SCENE := "res://scenes/title/title.tscn"
const WORLD_SCENE := "res://scenes/flow/world.tscn"
const MATCH_SCENE := "res://scenes/match/match.tscn"
const STREET := &"street"

## The area the player is in, shown by the World. It lives in GameState, so it is saved.
var current_area: StringName:
	get:
		return GameState.current_area
	set(value):
		GameState.current_area = value
## The marker under that area's Entries node where the player arrives. Empty means its PlayerSpawn.
var current_entry: StringName = &""
## The NPC of the match being played. Null when the match scene runs on its own (F6 test mode).
var current_npc: NpcData
## True while that match is a fiesta tournament round: the staked pogs are not at risk (GDD §6).
var tournament_match: bool = false
## The run the last tournament match belonged to, so its bracket can still be shown after GameState
## clears a finished one. Null after a new or loaded game; not saved.
var last_tournament: Tournament
## Where the player stood before a match, so the street puts them back there. INF = PlayerSpawn.
var return_position: Vector3 = Vector3.INF
## Set by new_game(): the street plays dialogue/intro.dialogue once when it next opens.
var play_intro: bool = false
## The street currently shown, or null. World sets and clears it.
var world: World

## The call queued during a conversation. It returns whether it ran.
var _pending: Callable


## The NPC with this id (data/npcs/<id>.tres), or null if there is none.
static func npc_data(npc_id: StringName) -> NpcData:
	var path := "res://data/npcs/%s.tres" % npc_id
	if not ResourceLoader.exists(path):
		return null
	return load(path) as NpcData


## The area with this id (data/areas/<id>.tres), or null if there is none.
static func area_data(area_id: StringName) -> AreaData:
	var path := "res://data/areas/%s.tres" % area_id
	if not ResourceLoader.exists(path):
		return null
	return load(path) as AreaData


## Starts a fresh save with the player's name, saves it, and goes to the street with the intro.
func new_game(player_name: String) -> void:
	GameState.new_game(player_name)
	GameState.save_game()
	_enter_world(STREET, true)


## Loads the save and goes to the street. False (and stays put) when there is no readable save.
func continue_game() -> bool:
	if not GameState.load_game():
		return false
	_enter_world(_saved_area(), false)
	return true


## Queues a match against the NPC with this id; it starts when the conversation closes.
func request_match(npc_id: StringName) -> void:
	_pending = _start_match.bind(npc_id)


## Queues the player's next fiesta tournament match; it starts when the conversation or menu closes.
func request_tournament_match() -> void:
	_pending = _start_tournament_match


## Queues a full-screen menu (one of World.SCREENS); it opens when the conversation closes.
func open_screen(screen: StringName) -> void:
	_pending = _show_screen.bind(screen)


## Runs the call queued during a conversation or by a menu. True if one ran.
func run_pending() -> bool:
	if not _pending.is_valid():
		return false
	var queued := _pending
	_pending = Callable()
	return queued.call()


## Goes to the area with this id, arriving at its entry marker. False, and stays put, for an unknown
## area or one whose required flags are not all set yet. The World swaps the area and autosaves; with no World
## (the title, a match) the area is only remembered for the next one.
func travel_to(area_id: StringName, entry: StringName = &"") -> bool:
	var data := area_data(area_id)
	if data == null:
		push_warning("No such area: %s" % area_id)
		return false
	if not is_open(data):
		return false
	_remember_area(area_id, entry)
	if world:
		world.show_area()
	return true


## Leaves the match scene for the area it started in, at return_position. The match has already saved.
func return_to_street() -> void:
	current_npc = null
	tournament_match = false
	_change_scene(WORLD_SCENE)


func _enter_world(area_id: StringName, with_intro: bool) -> void:
	play_intro = with_intro
	last_tournament = null
	_remember_area(area_id, &"")
	_change_scene(WORLD_SCENE)


## Notes where the player is; the next save keeps the area.
func _remember_area(area_id: StringName, entry: StringName) -> void:
	current_area = area_id
	current_entry = entry
	return_position = Vector3.INF


## The area a loaded save was in; the street when it has no such area or it can't be entered.
func _saved_area() -> StringName:
	var data := area_data(GameState.current_area)
	if data and is_open(data):
		return data.id
	return STREET


## False for an unknown id, so the player isn't left frozen waiting for a match.
func _start_match(npc_id: StringName) -> bool:
	var npc := npc_data(npc_id)
	if npc == null:
		push_error("No NPC to play a match against: %s" % npc_id)
		return false
	current_npc = npc
	tournament_match = false
	return_position = world.player.global_position if world else Vector3.INF
	_change_scene(MATCH_SCENE)
	return true


## False with no tournament under way or an unknown opponent, so the player isn't left frozen.
func _start_tournament_match() -> bool:
	if GameState.tournament == null or not _start_match(GameState.tournament.opponent_for_player()):
		return false
	# The match scene only loads at the end of the frame, so it sees this.
	tournament_match = true
	return true


## False without a street or for an unknown screen, so the player isn't left frozen.
func _show_screen(screen: StringName) -> bool:
	if world == null or not World.SCREENS.has(screen):
		push_error("Can't open the screen: %s" % screen)
		return false
	world.open_screen(screen)
	return true


## Deferred: a queued match starts while the closing balloon is still leaving the old scene.
func _change_scene(path: String) -> void:
	get_tree().change_scene_to_file.call_deferred(path)


## Whether every flag the area needs is set.
static func is_open(data: AreaData) -> bool:
	return data.required_flags().all(func(flag: StringName) -> bool: return GameState.has_flag(flag))
