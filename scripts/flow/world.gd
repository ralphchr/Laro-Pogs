class_name World
extends Node3D
## Owner: feat/flow-world. The street with its residents (GDD §2, §6).

const NPC_SCENE := preload("res://scenes/npc/npc.tscn")
## The box that stops the player walking through a resident, standing on their feet.
const NPC_BODY_SIZE := Vector3(0.6, 1.4, 0.4)
## Where a demo run saves, so running this scene on its own never replaces the player's save.
const DEMO_SAVE_PATH := "user://demo_save.json"
const HINT_SECONDS := 3.0
const INTRO_DIALOGUE := "res://dialogue/intro.dialogue"
## Where the ending plays once the fiesta is won (GDD §6).
const PLAZA := &"plaza"
const ENDING_SCENE := preload("res://scenes/ending/ending.tscn")
## The menus open_screen() knows.
const SCREENS: Dictionary[StringName, PackedScene] = {
	&"sari_sari": preload("res://scenes/screens/sari_sari_screen.tscn"),
	&"magbobote": preload("res://scenes/screens/magbobote_screen.tscn"),
	&"bag": preload("res://scenes/screens/bag_screen.tscn"),
	&"tournament": preload("res://scenes/screens/tournament_screen.tscn"),
	&"pause": preload("res://scenes/menus/pause_menu.tscn"),
}

## The kid the player walks around as, spawned by the area.
var player: OverworldPlayer

var _area: AreaScene
var _hint_tween: Tween

@onready var _ui: CanvasLayer = $UI
@onready var _hud: Label = $UI/HUD
@onready var _hint: Label = $UI/Hint


func _ready() -> void:
	_hud.add_theme_font_size_override("font_size", FontSetup.scaled(_hud.get_theme_font_size("font_size")))
	_hint.add_theme_font_size_override("font_size", FontSetup.scaled(_hint.get_theme_font_size("font_size")))
	if GameState.player_name.is_empty():
		# Run on its own (F6): nobody has started or loaded a game.
		GameState.save_path = DEMO_SAVE_PATH
		GameState.new_game("Tester")
	SceneFlow.world = self
	_load_area()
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
	# input_enabled is off during dialogue, menus and the ending, so those can't be paused over.
	if player.input_enabled and event.is_action_pressed(&"pause"):
		get_viewport().set_input_as_handled()
		open_screen(&"pause")


## Swaps in the area SceneFlow.current_area names, arriving at SceneFlow.current_entry.
func show_area() -> void:
	remove_child(_area)
	_area.queue_free()
	_load_area()


## Shows a line for a moment, e.g. why a way is closed.
func show_hint(text: String) -> void:
	_hint.text = text
	_hint.modulate.a = 1.0
	_hint.visible = true
	if _hint_tween:
		_hint_tween.kill()
	_hint_tween = create_tween()
	_hint_tween.tween_interval(HINT_SECONDS)
	_hint_tween.tween_callback(_hint.hide)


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
	_hud.reset_size()


## Builds the current area and puts the player in it: where they stood before a match, else at the
## entry they came through. Arriving is an area transition, so it autosaves (GDD §6).
func _load_area() -> void:
	var data := SceneFlow.area_data(SceneFlow.current_area)
	if data == null:
		push_error("No area to show: %s" % SceneFlow.current_area)
		data = SceneFlow.area_data(SceneFlow.STREET)
	_area = (load(data.scene_path) as PackedScene).instantiate() as AreaScene
	add_child(_area)
	player = _area.player
	if SceneFlow.return_position.is_finite():
		player.position = SceneFlow.return_position
	else:
		player.position = _area.entry_position(SceneFlow.current_entry)
	(_area.get_node(^"Camera") as StreetCamera).snap()
	_hint.hide()
	_add_residents(_area)
	Audio.play_music(Audio.MUSIC_FIESTA if data.id == PLAZA else Audio.MUSIC_STREET)
	GameState.save_game()
	if data.id == PLAZA and Ending.is_due():
		_play_ending()


## The ending covers the plaza; the player stands still until it is over.
func _play_ending() -> void:
	player.input_enabled = false
	var ending := ENDING_SCENE.instantiate() as Ending
	ending.finished.connect(_on_ending_finished.bind(ending))
	_ui.add_child(ending)


## One NPC at every marker under NpcSpots that has data under the marker's name.
func _add_residents(area: AreaScene) -> void:
	for spot: Node in area.get_node(^"NpcSpots").get_children():
		var marker := spot as Marker3D
		if marker == null:
			continue
		var data := SceneFlow.npc_data(marker.name)
		if data:
			_add_resident(area, data, marker.global_position)


func _add_resident(area: AreaScene, data: NpcData, at: Vector3) -> void:
	var npc := NPC_SCENE.instantiate() as Npc
	npc.name = data.id
	npc.data = data
	area.add_child(npc)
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
	# A menu may queue a match (the tournament board), which keeps the player frozen.
	if not SceneFlow.run_pending():
		# Deferred, so the press that closed the menu can't reach the player.
		_free_player.call_deferred()


func _on_ending_finished(ending: Ending) -> void:
	ending.queue_free()
	GameState.save_game()
	# Deferred, so the press that ended it can't reach the player.
	_free_player.call_deferred()


func _free_player() -> void:
	player.input_enabled = true
