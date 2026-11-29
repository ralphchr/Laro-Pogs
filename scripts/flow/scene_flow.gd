extends Node
## Autoload "SceneFlow". Owner: integration. Moves between the title, the overworld and matches,
## and opens full-screen menus. Dialogue calls it from mutations, e.g. `do SceneFlow.request_match("rival_1")`.
## STUB on main: prints until integration fills it in.


## Starts a match against the NPC with this id (data/npcs/<id>.tres).
func request_match(npc_id: StringName) -> void:
	print("SceneFlow.request_match(%s)" % npc_id)


## Opens a full-screen menu: &"sari_sari", &"magbobote" or &"bag".
func open_screen(screen: StringName) -> void:
	print("SceneFlow.open_screen(%s)" % screen)
