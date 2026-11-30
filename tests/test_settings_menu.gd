extends TestCase
## The settings screen (feat/pause-menu).

const TEMP := "user://test_settings_menu.cfg"
const SCENE := preload("res://scenes/menus/settings_menu.tscn")


func test_scene_instantiates_with_the_stored_values_changes_live_and_saves_on_close() -> void:
	var menu := SCENE.instantiate() as SettingsMenu
	check(menu != null, "settings_menu root is SettingsMenu")
	menu.notification(Node.NOTIFICATION_READY)
	menu.save_path = TEMP
	DirAccess.remove_absolute(TEMP)
	Settings.music_volume = 0.4
	menu.open()
	var music := menu.get_node("%Music") as HSlider
	var sfx := menu.get_node("%Sfx") as HSlider
	check_eq(music.value, 0.4, "the slider shows the current volume")
	# A slider outside the tree stays quiet, so the test sends its signal.
	music.value_changed.emit(0.2)
	sfx.value_changed.emit(0.6)
	check_eq(Settings.music_volume, 0.2, "music changes at once")
	check_eq(Settings.sfx_volume, 0.6, "sound effects change at once")
	check(not FileAccess.file_exists(TEMP), "nothing is saved while the screen is open")
	(menu.get_node("%Close") as Button).pressed.emit()
	check(not menu.visible, "Back closes it")
	Settings.music_volume = 1.0
	Settings.read(TEMP)
	check_eq(Settings.music_volume, 0.2, "closing saved the music volume")
	check_eq(Settings.sfx_volume, 0.6, "closing saved the sound effects volume")
	menu.free()
	DirAccess.remove_absolute(TEMP)
	Settings.music_volume = Settings.DEFAULT_VOLUME
	Settings.sfx_volume = Settings.DEFAULT_VOLUME
	Settings.apply()
