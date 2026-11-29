extends Node
## Autoload "SceneFlow". Owner: feat/flow-world. Moves between the title, the street and matches,
## and opens full-screen menus. Dialogue calls it from mutations, e.g. `do SceneFlow.request_match("rival_1")`.
## Those calls run while the balloon is still open, so they are queued and run when it closes.

const TITLE_SCENE := "res://scenes/title/title.tscn"
const WORLD_SCENE := "res://scenes/flow/world.tscn"
const MATCH_SCENE := "res://scenes/match/match.tscn"
const STREET := &"street"
## The save file has no field for the area yet, so the current one (unless it is the street) is kept
## as the story flag "area_<id>", which GameState already saves. Contract change needed: a real field.
const AREA_FLAG_PREFIX := "area_"

## The area the player is in, shown by the World.
var current_area: StringName = STREET
## The marker under that area's Entries node where the player arrives. Empty means its PlayerSpawn.
var current_entry: StringName = &""
## The NPC of the match being played. Null when the match scene runs on its own (F6 test mode).
var current_npc: NpcData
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


## Queues a full-screen menu (&"sari_sari", &"magbobote" or &"bag"); it opens when the conversation closes.
func open_screen(screen: StringName) -> void:
	_pending = _show_screen.bind(screen)


## Runs the call queued during a conversation. True if one ran.
func run_pending() -> bool:
	if not _pending.is_valid():
		return false
	var queued := _pending
	_pending = Callable()
	return queued.call()


## Goes to the area with this id, arriving at its entry marker. False, and stays put, for an unknown
## area or one whose gate_flag is not set yet. The World swaps the area and autosaves; with no World
## (the title, a match) the area is only remembered for the next one.
func travel_to(area_id: StringName, entry: StringName = &"") -> bool:
	var data := area_data(area_id)
	if data == null:
		push_warning("No such area: %s" % area_id)
		return false
	if data.gate_flag != &"" and not GameState.has_flag(data.gate_flag):
		return false
	_remember_area(area_id, entry)
	if world:
		world.show_area()
	return true


## Leaves the match scene for the area it started in, at return_position. The match has already saved.
func return_to_street() -> void:
	current_npc = null
	_change_scene(WORLD_SCENE)


func _enter_world(area_id: StringName, with_intro: bool) -> void:
	play_intro = with_intro
	_remember_area(area_id, &"")
	_change_scene(WORLD_SCENE)


## Notes where the player is, in the memory and in the flags that get saved.
func _remember_area(area_id: StringName, entry: StringName) -> void:
	current_area = area_id
	current_entry = entry
	return_position = Vector3.INF
	for flag: StringName in GameState.flags.keys():
		if String(flag).begins_with(AREA_FLAG_PREFIX):
			GameState.flags.erase(flag)
	if area_id != STREET:
		GameState.set_flag(StringName(AREA_FLAG_PREFIX + area_id))


## The area a loaded save was in; the street when the flag is missing or its area can't be entered.
func _saved_area() -> StringName:
	for flag: StringName in GameState.flags:
		var text := String(flag)
		if text.begins_with(AREA_FLAG_PREFIX) and GameState.flags[flag]:
			var data := area_data(StringName(text.trim_prefix(AREA_FLAG_PREFIX)))
			if data and (data.gate_flag == &"" or GameState.has_flag(data.gate_flag)):
				return data.id
	return STREET


## False for an unknown id, so the player isn't left frozen waiting for a match.
func _start_match(npc_id: StringName) -> bool:
	var npc := npc_data(npc_id)
	if npc == null:
		push_error("No NPC to play a match against: %s" % npc_id)
		return false
	current_npc = npc
	return_position = world.player.global_position if world else Vector3.INF
	_change_scene(MATCH_SCENE)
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
