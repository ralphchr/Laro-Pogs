class_name World
extends Node3D
## Owner: feat/flow-world. The street with its residents (GDD §2, §6).

const STREET_SCENE := preload("res://scenes/overworld/street.tscn")
## Where a demo run saves, so running this scene on its own never replaces the player's save.
const DEMO_SAVE_PATH := "user://demo_save.json"

## The kid the player walks around as, spawned by the street.
var player: OverworldPlayer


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
	# Arriving on the street is an area transition (GDD §6).
	GameState.save_game()


func _exit_tree() -> void:
	if SceneFlow.world == self:
		SceneFlow.world = null
