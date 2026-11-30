extends TestCase
## The player's options and where they are stored (feat/pause-menu).

const TEMP := "user://test_settings.cfg"


func test_missing_file_gives_the_defaults() -> void:
	_set_all(0.1, 0.2, true)
	DirAccess.remove_absolute(TEMP)
	Settings.read(TEMP)
	_check_defaults("missing file")


func test_volumes_are_held_to_the_range() -> void:
	check_eq(Settings.clean_volume(-3.0), 0.0, "below the range")
	check_eq(Settings.clean_volume(7), 1.0, "above the range")
	check_eq(Settings.clean_volume(INF), 1.0, "infinity")
	check_eq(Settings.clean_volume(0.35), 0.35, "inside the range")
	check_eq(Settings.clean_volume(NAN), Settings.DEFAULT_VOLUME, "not a number")
	check_eq(Settings.clean_volume("loud"), Settings.DEFAULT_VOLUME, "text")
	check_eq(Settings.clean_volume(null), Settings.DEFAULT_VOLUME, "nothing")


func test_save_and_load_round_trip() -> void:
	_set_all(0.25, 0.0, true)
	Settings.write(TEMP)
	_set_all(1.0, 1.0, false)
	Settings.read(TEMP)
	check_eq(Settings.music_volume, 0.25, "music")
	check_eq(Settings.sfx_volume, 0.0, "sound effects")
	check_eq(Settings.fullscreen, true, "fullscreen")
	_reset()


func test_broken_file_gives_the_defaults() -> void:
	# The first value is good, so this also checks that a half-read file is thrown away.
	_store("[settings]\nmusic_volume=0.1\nsfx_volume=}{ not a value\n")
	_set_all(0.1, 0.2, true)
	Settings.read(TEMP)
	_check_defaults("broken file")


func test_bad_values_in_a_good_file_are_cleaned() -> void:
	_store("[settings]\nmusic_volume=9.5\nsfx_volume=\"loud\"\nfullscreen=\"yes\"\n")
	Settings.read(TEMP)
	check_eq(Settings.music_volume, 1.0, "clamped")
	check_eq(Settings.sfx_volume, Settings.DEFAULT_VOLUME, "text volume")
	check_eq(Settings.fullscreen, false, "text fullscreen")
	_reset()


func _check_defaults(what: String) -> void:
	check_eq(Settings.music_volume, 0.8, "%s: music" % what)
	check_eq(Settings.sfx_volume, 0.8, "%s: sound effects" % what)
	check_eq(Settings.fullscreen, false, "%s: windowed" % what)
	_reset()


func _store(text: String) -> void:
	var file := FileAccess.open(TEMP, FileAccess.WRITE)
	file.store_string(text)
	file.close()


func _set_all(music: float, sfx: float, full: bool) -> void:
	Settings.music_volume = music
	Settings.sfx_volume = sfx
	Settings.fullscreen = full


## Leaves the defaults and no temp file behind for the next test.
func _reset() -> void:
	_set_all(Settings.DEFAULT_VOLUME, Settings.DEFAULT_VOLUME, false)
	DirAccess.remove_absolute(TEMP)
