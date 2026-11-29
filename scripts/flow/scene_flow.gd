extends Node
## Autoload "SceneFlow". Owner: feat/flow-world. Moves between the title, the street and matches,
## and opens full-screen menus. Dialogue calls it from mutations, e.g. `do SceneFlow.request_match("rival_1")`.
## Those calls run while the balloon is still open, so they are queued and run when it closes.
## STUB on main: signatures are the contract; bodies are filled in by feat/flow-world.

const TITLE_SCENE := "res://scenes/title/title.tscn"
const WORLD_SCENE := "res://scenes/flow/world.tscn"
const MATCH_SCENE := "res://scenes/match/match.tscn"

## The NPC of the match being played. Null when the match scene runs on its own (F6 test mode).
var current_npc: NpcData
## Where the player stood before a match, so the street puts them back there. INF = PlayerSpawn.
var return_position: Vector3 = Vector3.INF
## Set by new_game(): the street plays dialogue/intro.dialogue once when it next opens.
var play_intro: bool = false


## The NPC with this id (data/npcs/<id>.tres), or null if there is none.
static func npc_data(npc_id: StringName) -> NpcData:
	return null


## Starts a fresh save with the player's name, saves it, and goes to the street with the intro.
func new_game(player_name: String) -> void:
	pass


## Loads the save and goes to the street. False (and stays put) when there is no readable save.
func continue_game() -> bool:
	return false


## Queues a match against the NPC with this id; it starts when the conversation closes.
func request_match(npc_id: StringName) -> void:
	print("SceneFlow.request_match(%s)" % npc_id)


## Queues a full-screen menu (&"sari_sari", &"magbobote" or &"bag"); it opens when the conversation closes.
func open_screen(screen: StringName) -> void:
	print("SceneFlow.open_screen(%s)" % screen)


## Runs the call queued during a conversation. True if one ran.
func run_pending() -> bool:
	return false


## Leaves the match scene for the street, at return_position. The match has already saved.
func return_to_street() -> void:
	pass
