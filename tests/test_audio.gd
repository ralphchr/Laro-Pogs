extends TestCase
## The Audio autoload and its code-made placeholder sounds. The runner never puts autoloads in the
## tree, so what is heard is checked windowed; these cover streams, unknown ids and volumes.

const _SFX_IDS: Array[StringName] = [
	&"slam", &"flip", &"win_pog", &"ui_move", &"ui_confirm", &"ui_back", &"pickup", &"buy",
]


func test_every_sfx_id_makes_a_stream() -> void:
	for id: StringName in _SFX_IDS:
		var stream: AudioStream = Audio.sfx_stream(id)
		check(stream != null and stream.get_length() > 0.0, "%s has a sound" % id)


func test_every_placeholder_is_audible_and_short() -> void:
	for id: StringName in _SFX_IDS:
		var wav := SfxSynth.make(id)
		check(wav != null, "%s is synthesized" % id)
		if wav == null:
			continue
		check(_peak(wav) > 0.1, "%s is audible" % id)
		check(wav.get_length() < 0.6, "%s is short" % id)


func test_the_slam_is_the_loudest_sound() -> void:
	var slam := _peak(SfxSynth.make(&"slam"))
	for id: StringName in _SFX_IDS:
		if id != &"slam":
			check(_peak(SfxSynth.make(id)) < slam, "%s is quieter than the slam" % id)


func test_unknown_sfx_does_nothing() -> void:
	check(Audio.sfx_stream(&"no_such_sound") == null, "no stream for an unknown id")
	Audio.play_sfx(&"no_such_sound")


func test_missing_music_plays_nothing() -> void:
	check(Audio.music_stream(&"no_such_track") == null, "no stream for a missing track")
	check(Audio.music_stream(&"") == null, "no stream for no track")
	Audio.play_music(&"no_such_track")
	Audio.play_music(&"")


func test_bus_volume_reads_back() -> void:
	for bus: StringName in [Audio.BUS_MUSIC, Audio.BUS_SFX]:
		var before: float = Audio.bus_volume(bus)
		Audio.set_bus_volume(bus, 0.5)
		check(absf(Audio.bus_volume(bus) - 0.5) < 0.001, "%s reads back 0.5" % bus)
		Audio.set_bus_volume(bus, 0.0)
		check_eq(Audio.bus_volume(bus), 0.0, "%s can be silent" % bus)
		Audio.set_bus_volume(bus, 2.0)
		check(absf(Audio.bus_volume(bus) - 1.0) < 0.001, "%s stops at full" % bus)
		Audio.set_bus_volume(bus, before)


func test_unknown_bus_does_nothing() -> void:
	Audio.set_bus_volume(&"NoSuchBus", 0.5)
	check_eq(Audio.bus_volume(&"NoSuchBus"), 1.0, "an unknown bus reads as full")


## The loudest sample of a 16-bit mono stream, from 0 to 1.
func _peak(wav: AudioStreamWAV) -> float:
	var data := wav.data
	var peak := 0
	for i: int in range(0, data.size(), 2):
		peak = maxi(peak, absi(data.decode_s16(i)))
	return peak / 32767.0
