class_name PauseMenu
extends MenuScreen
## Owner: feat/pause-menu. Esc or Start while the player is free: the game stands still behind it.
## Resume is the %Close button. Saving goes to the one autosave slot (GDD §11).

const BAG := preload("res://scenes/screens/bag_screen.tscn")
const SETTINGS := preload("res://scenes/menus/settings_menu.tscn")
const HOW_TO_PLAY := preload("res://scenes/menus/how_to_play.tscn")
const CREDITS := preload("res://scenes/menus/credits.tscn")

@onready var _menu: Control = %Menu


func _ready() -> void:
	super()
	(%Bag as Button).pressed.connect(_show_over.bind(BAG, %Bag))
	(%Settings as Button).pressed.connect(_show_over.bind(SETTINGS, %Settings))
	(%Quit as Button).pressed.connect(_save_and_quit)
	for entry: Array in [["How to play", HOW_TO_PLAY], ["Credits", CREDITS]]:
		var button := Button.new()
		button.text = entry[0]
		button.pressed.connect(_show_over.bind(entry[1], button))
		(%Quit as Button).add_sibling(button)
		(%Quit as Button).get_parent().move_child(button, (%Quit as Button).get_index())


## Shows the menu and pauses the game tree. This node keeps running (process_mode Always).
func open() -> void:
	get_tree().paused = true
	super()


## Resumes the game.
func close() -> void:
	get_tree().paused = false
	super()


func _unhandled_input(event: InputEvent) -> void:
	# While the bag or the settings are up, they have their own way out.
	if not visible or not _menu.visible:
		return
	if event.is_action_pressed(&"pause"):
		accept_event()
		close()
	else:
		super(event)


func _show_over(scene: PackedScene, from: Button) -> void:
	SettingsMenu.open_over(self, scene.instantiate() as MenuScreen, _menu, from)


func _save_and_quit() -> void:
	GameState.save_game()
	get_tree().paused = false
	# Deferred, so the button is done with the press before the street goes away.
	get_tree().change_scene_to_file.call_deferred(SceneFlow.TITLE_SCENE)
