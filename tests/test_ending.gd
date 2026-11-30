extends TestCase
## The ending (feat/plaza-finale): when it plays, what it says, and that it plays only once.

const SCENE := preload("res://scenes/ending/ending.tscn")


func test_it_is_due_only_after_winning_and_only_once() -> void:
	GameState.new_game("Luma")
	check(not Ending.is_due(), "nothing to end yet")
	GameState.set_flag(Tournament.WON_FLAG)
	check(Ending.is_due(), "due after the final")
	var ending := _spawn()
	ending.finish()
	check(GameState.has_flag(Ending.PLAYED_FLAG), "remembered")
	check(not Ending.is_due(), "no second showing")
	ending.free()
	GameState.new_game("Luma")


func test_next_walks_the_beats_and_then_finishes_once() -> void:
	GameState.new_game("Luma")
	for rival: int in range(1, 7):
		GameState.set_flag(StringName("beat_rival_%d" % rival))
	var ending := _spawn()
	var count: Array[int] = [0]
	ending.finished.connect(func() -> void: count[0] += 1)
	var words := ending.get_node("%Words") as Label
	var next := ending.get_node("%Next") as Button
	var seen: Array[String] = [words.text]
	for beat: int in Ending.beats("", "").size() - 1:
		next.pressed.emit()
		seen.append(words.text)
		check((ending.get_node("%Picture") as TextureRect).texture != null, "beat %d has a picture" % beat)
	check_eq(seen, Ending.beats("Luma", GameState.reputation_title()), "every beat in order")
	check("".join(seen).contains("Legend of the Barangay"), "the title earned")
	check_eq(count[0], 0, "still on the last beat")
	check_eq(next.text, "Back to the plaza", "the way back")
	next.pressed.emit()
	ending.finish()
	check_eq(count[0], 1, "finished once")
	ending.free()
	GameState.new_game("Luma")


func test_skip_and_ui_cancel_end_it_at_once() -> void:
	var cancel := InputEventAction.new()
	cancel.action = &"ui_cancel"
	cancel.pressed = true
	for use_cancel: bool in [false, true]:
		GameState.new_game("Luma")
		var ending := _spawn()
		var count: Array[int] = [0]
		ending.finished.connect(func() -> void: count[0] += 1)
		if use_cancel:
			ending._unhandled_input(cancel)
		else:
			(ending.get_node("%Skip") as Button).pressed.emit()
		check_eq(count[0], 1, "over (cancel: %s)" % use_cancel)
		check(GameState.has_flag(Ending.PLAYED_FLAG), "and not shown again")
		ending.free()
	GameState.new_game("Luma")


## It runs by itself in under a minute (the brief), and waits a beat before moving on.
func test_it_moves_on_by_itself_in_under_a_minute() -> void:
	check(Ending.beats("", "").size() * Ending.BEAT_SECONDS < 60.0, "short")
	GameState.new_game("Luma")
	var ending := _spawn()
	var words := ending.get_node("%Words") as Label
	var first := words.text
	ending._process(Ending.BEAT_SECONDS - 0.1)
	check_eq(words.text, first, "not yet")
	ending._process(0.2)
	check(words.text != first, "moved on")
	ending.free()
	GameState.new_game("Luma")


func test_each_beat_has_its_own_still() -> void:
	var stills: Dictionary[PackedByteArray, bool] = {}
	for beat: int in Ending.beats("", "").size():
		var still := EndingArt.picture(beat)
		check_eq(Vector2i(still.get_size()), EndingArt.SIZE, "beat %d size" % beat)
		stills[still.get_image().get_data()] = true
	check_eq(stills.size(), Ending.beats("", "").size(), "four different pictures")


## The scene with its nodes ready, outside a running scene tree.
func _spawn() -> Ending:
	var ending := SCENE.instantiate() as Ending
	ending.notification(Node.NOTIFICATION_READY)
	return ending
