class_name Settings
extends RefCounted
## Owner: feat/pause-menu. The player's options (music volume, sound effects volume, fullscreen),
## kept in their own file apart from the save slot.

## Where the options are stored.
const PATH := "user://settings.cfg"
## Both volumes when nothing readable says otherwise, from 0.0 (silent) to 1.0 (full).
const DEFAULT_VOLUME := 0.8

const _SECTION := "settings"

## Music bus volume, 0.0 to 1.0.
static var music_volume: float = DEFAULT_VOLUME
## Sound effects bus volume, 0.0 to 1.0.
static var sfx_volume: float = DEFAULT_VOLUME
## Whether the game fills the screen.
static var fullscreen: bool = false


## A stored volume held to 0.0–1.0. Anything that is not a number gives the default.
static func clean_volume(value: Variant) -> float:
	if (value is float or value is int) and not is_nan(value):
		return clampf(value, 0.0, 1.0)
	return DEFAULT_VOLUME


## Reads the options. A missing or broken file, or a bad value in it, gives the defaults.
static func read(path: String = PATH) -> void:
	var file := ConfigFile.new()
	if file.load(path) != OK:
		# A broken file may have loaded in part.
		file.clear()
	music_volume = clean_volume(file.get_value(_SECTION, "music_volume", DEFAULT_VOLUME))
	sfx_volume = clean_volume(file.get_value(_SECTION, "sfx_volume", DEFAULT_VOLUME))
	var stored: Variant = file.get_value(_SECTION, "fullscreen", false)
	fullscreen = stored is bool and stored


## Stores the options.
static func write(path: String = PATH) -> void:
	var file := ConfigFile.new()
	file.set_value(_SECTION, "music_volume", music_volume)
	file.set_value(_SECTION, "sfx_volume", sfx_volume)
	file.set_value(_SECTION, "fullscreen", fullscreen)
	if file.save(path) != OK:
		push_warning("Couldn't save the settings: %s" % path)


## Puts the options into effect.
static func apply() -> void:
	Audio.set_bus_volume(Audio.BUS_MUSIC, music_volume)
	Audio.set_bus_volume(Audio.BUS_SFX, sfx_volume)
	var mode := DisplayServer.window_get_mode()
	var is_full := (mode == DisplayServer.WINDOW_MODE_FULLSCREEN
			or mode == DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
	# Only on a change, so a maximized window is not shrunk back.
	if is_full != fullscreen:
		DisplayServer.window_set_mode(
				DisplayServer.WINDOW_MODE_FULLSCREEN if fullscreen else DisplayServer.WINDOW_MODE_WINDOWED)


## What the game does once at startup.
static func load_and_apply(path: String = PATH) -> void:
	read(path)
	apply()
