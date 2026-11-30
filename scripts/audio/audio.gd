extends Node
## Autoload "Audio". Owner: feat/audio. Sound effects and music (GDD §8).
## Game code only calls play_sfx / play_music with the ids below; files and synthesis live here.
## STUB on main: signatures are the contract; bodies are filled in by feat/audio.

## Sound effect ids.
const SFX_SLAM := &"slam"
const SFX_FLIP := &"flip"
const SFX_WIN_POG := &"win_pog"
const SFX_UI_MOVE := &"ui_move"
const SFX_UI_CONFIRM := &"ui_confirm"
const SFX_UI_BACK := &"ui_back"
const SFX_PICKUP := &"pickup"
const SFX_BUY := &"buy"
## Music track ids, one per mood (GDD §8).
const MUSIC_TITLE := &"title"
const MUSIC_STREET := &"street"
const MUSIC_MATCH := &"match"
const MUSIC_FIESTA := &"fiesta"
## Audio buses in default_bus_layout.tres.
const BUS_MUSIC := &"Music"
const BUS_SFX := &"SFX"


## Plays one sound effect by id. Unknown ids do nothing.
func play_sfx(id: StringName) -> void:
	pass


## Crossfades to a music track by id; the same track again keeps playing. &"" stops the music.
func play_music(track: StringName) -> void:
	pass


## Sets a bus's volume from 0.0 (silent) to 1.0 (full).
func set_bus_volume(bus: StringName, linear: float) -> void:
	pass


## A bus's volume from 0.0 to 1.0.
func bus_volume(bus: StringName) -> float:
	return 1.0
