class_name World
extends Node3D
## Owner: feat/flow-world. The street with its residents (GDD §2, §6).

const STREET_SCENE := preload("res://scenes/overworld/street.tscn")
const NPC_SCENE := preload("res://scenes/npc/npc.tscn")
## The box that stops the player walking through a resident, standing on their feet.
const NPC_BODY_SIZE := Vector3(0.6, 1.4, 0.4)
## Where a demo run saves, so running this scene on its own never replaces the player's save.
const DEMO_SAVE_PATH := "user://demo_save.json"
const INTRO_DIALOGUE := "res://dialogue/intro.dialogue"
## The menus open_screen() knows.
const SCREENS: Dictionary[StringName, PackedScene] = {
	&"sari_sari": preload("res://scenes/screens/sari_sari_screen.tscn"),
	&"magbobote": preload("res://scenes/screens/magbobote_screen.tscn"),
	&"bag": preload("res://scenes/screens/bag_screen.tscn"),
}

## The kid the player walks around as, spawned by the street.
var player: OverworldPlayer

@onready var _ui: CanvasLayer = $UI
@onready var _hud: Label = $UI/HUD


func _ready() -> void:
	if GameState.player_name.is_empty():
		# Run on its own (F6): nobody has started or loaded a game.
		GameState.save_path = DEMO_SAVE_PATH
		GameState.new_game("Tester")
	SceneFlow.world = self
	var street := STREET_SCENE.instantiate() as Street
	add_child(street)
	player = street.player
	if SceneFlow.return_position.is_finite():
		player.position = SceneFlow.return_position
		(street.get_node(^"Camera") as StreetCamera).snap()
	_add_residents(street)
	# Arriving on the street is an area transition (GDD §6).
	GameState.save_game()
	GameState.changed.connect(_refresh_hud)
	_refresh_hud()
	if SceneFlow.play_intro:
		SceneFlow.play_intro = false
		_play_intro()


func _exit_tree() -> void:
	if SceneFlow.world == self:
		SceneFlow.world = null


func _unhandled_input(event: InputEvent) -> void:
	if player.input_enabled and event.is_action_pressed(&"open_bag"):
		get_viewport().set_input_as_handled()
		open_screen(&"bag")


## Opens one of the SCREENS over the street. The player stands still until it closes.
func open_screen(screen: StringName) -> void:
	var menu := SCREENS[screen].instantiate() as MenuScreen
	player.input_enabled = false
	_ui.add_child(menu)
	menu.closed.connect(_on_screen_closed.bind(menu))
	menu.open()


## The opening scene of a new game. The player stands still until the balloon closes.
func _play_intro() -> void:
	player.input_enabled = false
	var balloon: Node = DialogueManager.show_dialogue_balloon_scene(
		Npc.BALLOON, load(INTRO_DIALOGUE) as DialogueResource, &"start")
	balloon.tree_exited.connect(_on_intro_closed)


func _refresh_hud() -> void:
	var junk := 0
	for count: int in GameState.junk.values():
		junk += count
	_hud.text = "%s · %s\nBag %d · Album %d · Junk %d\nTab/I: bag" % [
		GameState.player_name, GameState.reputation_title(),
		GameState.bag.size(), GameState.album.size(), junk]


## One NPC at every marker under NpcSpots that has data under the marker's name.
func _add_residents(street: Street) -> void:
	for spot: Node in street.get_node(^"NpcSpots").get_children():
		var marker := spot as Marker3D
		if marker == null:
			continue
		var data := SceneFlow.npc_data(marker.name)
		if data:
			_add_resident(data, marker.global_position)


func _add_resident(data: NpcData, at: Vector3) -> void:
	var npc := NPC_SCENE.instantiate() as Npc
	npc.name = data.id
	npc.data = data
	add_child(npc)
	npc.global_position = at
	var height := PixelSprites.ADULT_HEIGHT if data.look.is_adult else PixelSprites.KID_HEIGHT
	var sprite := npc.get_node(^"Sprite") as AnimatedSprite3D
	# Npc lifts the picture by an offset and stand_up lifts the node; both would float it.
	sprite.offset = Vector2.ZERO
	BlockKit.stand_up(sprite, height)
	BlockKit.add_shadow(npc, height)
	BlockKit.solid(npc, NPC_BODY_SIZE, Vector3(0.0, NPC_BODY_SIZE.y / 2.0, 0.0))
	npc.talk_started.connect(_on_talk_started)
	npc.talk_finished.connect(_on_talk_finished)


func _on_talk_started(npc: Npc) -> void:
	player.input_enabled = false
	npc.face(player.global_position)


func _on_talk_finished(_npc: Npc) -> void:
	# A queued match or menu keeps the player frozen.
	if not SceneFlow.run_pending():
		# Deferred, so the press that closed the balloon can't start the talk again.
		_free_player.call_deferred()


func _on_intro_closed() -> void:
	_free_player.call_deferred()


func _on_screen_closed(menu: MenuScreen) -> void:
	menu.queue_free()
	# Deferred, so the press that closed the menu can't reach the player.
	_free_player.call_deferred()


func _free_player() -> void:
	player.input_enabled = true
