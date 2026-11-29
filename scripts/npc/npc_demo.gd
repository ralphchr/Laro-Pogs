extends Node3D
## Demo of feat/npc-dialogue: the five NPCs in a row. Keys 1-5 talk to each, 0 plays the intro.
## SceneFlow is a stub on main, so match and screen requests only print.

const NPC_SCENE: PackedScene = preload("res://scenes/npc/npc.tscn")
const INTRO_PATH := "res://dialogue/intro.dialogue"
const IDS: Array[StringName] = [&"rival_1", &"aling_bining", &"mang_celso", &"kid_1", &"kid_2"]
const SPACING := 1.7

var _npcs: Array[Npc] = []


func _ready() -> void:
	if GameState.player_name.is_empty():
		GameState.player_name = "Bida"
	for i: int in IDS.size():
		var npc := NPC_SCENE.instantiate() as Npc
		npc.data = load("res://data/npcs/%s.tres" % IDS[i]) as NpcData
		npc.position.x = (i - (IDS.size() - 1) / 2.0) * SPACING
		npc.talk_started.connect(_on_talk.bind("talk_started"))
		npc.talk_finished.connect(_on_talk.bind("talk_finished"))
		add_child(npc)
		_npcs.append(npc)
		var tag := Label3D.new()
		tag.text = "%d  %s" % [i + 1, npc.data.display_name]
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.pixel_size = 0.006
		tag.position.y = 2.35
		npc.add_child(tag)


# _unhandled_input, so an open balloon swallows the keys.
func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	var index: int = key.keycode - KEY_1
	if key.keycode == KEY_0:
		DialogueManager.show_dialogue_balloon_scene(Npc.BALLOON, load(INTRO_PATH) as DialogueResource, "start")
	elif index >= 0 and index < _npcs.size():
		(_npcs[index].get_node("Interactable") as Interactable).interact()


func _on_talk(npc: Npc, event_name: String) -> void:
	print("%s(%s)" % [event_name, npc.data.id])
