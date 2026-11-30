extends Node
## Autoload "Audio". Owner: feat/audio. Sound effects and music (GDD §8).
## Game code only calls play_sfx / play_music with the ids below; files and synthesis live here.
## Buttons need no call: every one clicks when pressed or reached with the keys or the d-pad.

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

## Where the owner's files go (audio/README.md): a sound with a file there replaces its placeholder.
const _SFX_PATH := "res://audio/sfx/%s.%s"
const _SFX_EXTENSIONS: Array[String] = ["ogg", "wav"]
const _MUSIC_PATH := "res://audio/music/%s.ogg"
## How many sound effects can ring at once, besides the one interface sound.
const _SFX_VOICES := 6
## Each play is pitched up or down by at most this fraction, so repeats don't sound robotic.
const _PITCH_SPREAD := 0.06
## Seconds.
const _CROSSFADE_TIME := 1.0
## These share one player, so the latest replaces the one before.
const _UI_SFX: Array[StringName] = [SFX_UI_MOVE, SFX_UI_CONFIRM, SFX_UI_BACK]
## The actions that move focus.
const _FOCUS_ACTIONS: Array[StringName] = [
	&"ui_up", &"ui_down", &"ui_left", &"ui_right", &"ui_focus_next", &"ui_focus_prev",
]

var _rng := RandomNumberGenerator.new()
var _streams: Dictionary[StringName, AudioStream] = {}
var _voices: Array[AudioStreamPlayer] = []
var _next_voice := 0
var _ui_voice: AudioStreamPlayer
## The two music players: the current track's first, the one fading out second.
var _music: Array[AudioStreamPlayer] = []
var _track := &""
var _fade: Tween
## The process frame the back sound last played in.
var _back_frame := -1


func _ready() -> void:
	# Music and clicks carry on under a paused game.
	process_mode = Node.PROCESS_MODE_ALWAYS
	for i: int in _SFX_VOICES:
		_voices.append(_new_player(BUS_SFX))
	_ui_voice = _new_player(BUS_SFX)
	_music = [_new_player(BUS_MUSIC), _new_player(BUS_MUSIC)]
	get_tree().node_added.connect(_on_node_added)
	get_viewport().gui_focus_changed.connect(_on_focus_changed)


## Plays one sound effect by id. Unknown ids do nothing.
func play_sfx(id: StringName) -> void:
	var stream := sfx_stream(id)
	if stream == null or not is_inside_tree():
		return
	var voice := _ui_voice
	if not _UI_SFX.has(id):
		voice = _voices[_next_voice]
		_next_voice = (_next_voice + 1) % _voices.size()
	elif id == SFX_UI_BACK:
		_back_frame = Engine.get_process_frames()
	voice.stream = stream
	voice.pitch_scale = _rng.randf_range(1.0 - _PITCH_SPREAD, 1.0 + _PITCH_SPREAD)
	voice.play()


## Crossfades to a music track by id; the same track again keeps playing. &"" stops the music.
func play_music(track: StringName) -> void:
	if track == _track or not is_inside_tree():
		return
	_track = track
	_crossfade(music_stream(track))


## The sound an id plays: the owner's file if there is one, else the placeholder. Null if unknown.
func sfx_stream(id: StringName) -> AudioStream:
	if not _streams.has(id):
		_streams[id] = _load_sfx(id)
	return _streams[id]


## The owner's file for a track, set to loop. Null (silence) if there is none: music is never made up.
func music_stream(track: StringName) -> AudioStream:
	var path := _MUSIC_PATH % track
	if not ResourceLoader.exists(path):
		return null
	var stream := load(path) as AudioStreamOggVorbis
	if stream:
		stream.loop = true
	return stream


## Sets a bus's volume from 0.0 (silent) to 1.0 (full).
func set_bus_volume(bus: StringName, linear: float) -> void:
	var index := AudioServer.get_bus_index(bus)
	if index < 0:
		return
	var level := clampf(linear, 0.0, 1.0)
	# Silence is a mute, because 0 in decibels is minus infinity.
	AudioServer.set_bus_mute(index, level == 0.0)
	if level > 0.0:
		AudioServer.set_bus_volume_db(index, linear_to_db(level))


## A bus's volume from 0.0 to 1.0.
func bus_volume(bus: StringName) -> float:
	var index := AudioServer.get_bus_index(bus)
	if index < 0:
		return 1.0
	if AudioServer.is_bus_mute(index):
		return 0.0
	return db_to_linear(AudioServer.get_bus_volume_db(index))


## Fades the current music out while stream, if any, fades in on the other player.
func _crossfade(stream: AudioStream) -> void:
	_music.reverse()
	var next := _music[0]
	var old := _music[1]
	if _fade:
		_fade.kill()
	_fade = create_tween().set_parallel()
	_fade.tween_property(old, ^"volume_linear", 0.0, _CROSSFADE_TIME)
	_fade.tween_callback(old.stop).set_delay(_CROSSFADE_TIME)
	next.stop()
	if stream:
		next.stream = stream
		next.volume_linear = 0.0
		next.play()
		_fade.tween_property(next, ^"volume_linear", 1.0, _CROSSFADE_TIME)


func _load_sfx(id: StringName) -> AudioStream:
	for extension: String in _SFX_EXTENSIONS:
		var path := _SFX_PATH % [id, extension]
		if ResourceLoader.exists(path):
			return load(path) as AudioStream
	return SfxSynth.make(id)


func _new_player(bus: StringName) -> AudioStreamPlayer:
	var player := AudioStreamPlayer.new()
	player.bus = bus
	add_child(player)
	return player


func _on_node_added(node: Node) -> void:
	var button := node as BaseButton
	# A button can enter the tree more than once.
	if button and not button.pressed.is_connected(_on_button_pressed):
		button.pressed.connect(_on_button_pressed)


func _on_button_pressed() -> void:
	# A button that goes back may have played its own sound already.
	if _back_frame != Engine.get_process_frames():
		play_sfx(SFX_UI_CONFIRM)


## Only focus the player moves makes a sound, not focus a screen grabs for itself.
func _on_focus_changed(_control: Control) -> void:
	if _FOCUS_ACTIONS.any(func(action: StringName) -> bool: return Input.is_action_pressed(action)):
		play_sfx(SFX_UI_MOVE)
