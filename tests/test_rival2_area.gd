extends TestCase
## The saved current_area (feat/rival-2): the real field that replaced the area_<id> flag.

const TEMP_SAVE := "user://test_rival2_save.json"


func test_current_area_survives_a_save() -> void:
	_use_temp_save()
	GameState.new_game("Nene")
	check_eq(GameState.current_area, &"street", "a new game starts on the street")
	GameState.set_flag(&"beat_rival_1")
	GameState.current_area = &"court"
	GameState.save_game()
	GameState.new_game("Iba")
	check(GameState.load_game(), "loads")
	check_eq(GameState.current_area, &"court", "the area comes back")
	check_eq(SceneFlow.current_area, &"court", "SceneFlow shows the same area")
	# continue_game() enters this area; it also changes scene, which a synchronous test can't do.
	check_eq(SceneFlow._saved_area(), &"court", "continue enters the court")
	GameState.new_game("Iba")
	check_eq(GameState.current_area, &"street", "a new game resets it")
	_restore_save()


func test_an_old_save_without_an_area_loads_on_the_street() -> void:
	_use_temp_save()
	GameState.new_game("Nene")
	GameState.current_area = &"court"
	GameState.save_game()
	var data: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(TEMP_SAVE))
	check(data.erase("current_area"), "the save had an area to remove")
	_write_save(JSON.stringify(data))
	GameState.current_area = &"court"
	check(GameState.load_game(), "an old save still loads")
	check_eq(GameState.current_area, &"street", "and starts on the street")
	_restore_save()


func test_a_bad_area_fails_the_load() -> void:
	_use_temp_save()
	GameState.new_game("Nene")
	GameState.save_game()
	var good := FileAccess.get_file_as_string(TEMP_SAVE)
	GameState.current_area = &"court"
	for bad: Variant in [3, null, ["court"], {"id": "court"}, true]:
		var data: Dictionary = JSON.parse_string(good)
		data["current_area"] = bad
		_write_save(JSON.stringify(data))
		check(not GameState.load_game(), "rejects an area of %s" % str(bad))
		check_eq(GameState.current_area, &"court", "and leaves the state alone")
	_restore_save()


func test_an_unknown_or_shut_saved_area_opens_the_street() -> void:
	GameState.new_game("Nene")
	GameState.current_area = &"nowhere"
	check_eq(SceneFlow._saved_area(), &"street", "an unknown area")
	GameState.current_area = &"court"
	check_eq(SceneFlow._saved_area(), &"street", "the court before rival 1")
	GameState.set_flag(&"beat_rival_1")
	check_eq(SceneFlow._saved_area(), &"court", "the court after rival 1")
	GameState.new_game("")


func _use_temp_save() -> void:
	GameState.save_path = TEMP_SAVE
	if FileAccess.file_exists(TEMP_SAVE):
		DirAccess.remove_absolute(TEMP_SAVE)


func _restore_save() -> void:
	DirAccess.remove_absolute(TEMP_SAVE)
	GameState.save_path = GameState.SAVE_PATH
	GameState.new_game("")


func _write_save(text: String) -> void:
	var file := FileAccess.open(TEMP_SAVE, FileAccess.WRITE)
	file.store_string(text)
	file.close()
