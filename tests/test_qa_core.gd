extends TestCase
## Regressions from the Phase 5 core-path QA (docs/QA.md).

const Match := preload("res://scripts/match/match_controller.gd")
const Title := preload("res://scripts/title/title.gd")


## A controller could only stake n = 1: the SpinBox's text field trapped the stick before the buttons.
func test_stake_picker_buttons_are_reachable_without_a_mouse() -> void:
	var picker := _stake_picker()
	var amount := picker.get_node(^"%Amount") as SpinBox
	check_eq(amount.get_line_edit().focus_mode, Control.FOCUS_CLICK, "arrows and stick skip the number field")
	var row: Array[Button] = []
	for button_name: String in ["Less", "More", "AutoPick"]:
		row.append(picker.get_node(NodePath("%" + button_name)) as Button)
	for i: int in row.size() - 1:
		check_eq(row[i].get_node(row[i].focus_neighbor_right), row[i + 1], "right from %s" % row[i].name)
		check_eq(row[i + 1].get_node(row[i + 1].focus_neighbor_left), row[i], "left from %s" % row[i + 1].name)
	picker.free()


## Back (Esc or B) did nothing on the stake picker.
func test_stake_picker_can_be_backed_out_of() -> void:
	var picker := _stake_picker()
	var times: Array[int] = [0]
	picker.cancelled.connect(func() -> void: times[0] += 1)
	var press := InputEventAction.new()
	press.action = &"ui_cancel"
	press.pressed = true
	picker.show()
	picker._unhandled_input(press)
	check_eq(times[0], 1, "back cancels")
	check(not picker.visible, "and hides the picker")
	picker._unhandled_input(press)
	check_eq(times[0], 1, "a hidden picker ignores back")
	picker.free()


## The first-time slam hint was drawn over the power meter.
func test_slam_hint_clears_the_power_meter() -> void:
	# Both measured up from the bottom of the screen.
	var marker_top := SlamInput.METER_BOTTOM_MARGIN + SlamInput.METER_SIZE.y + SlamInput.MARKER_OVERHANG
	check(Match.HINT_MARGIN + Match.hint_lift(&"hint_slam") >= marker_top, "slam hint starts above the meter")
	check_eq(Match.hint_lift(&"hint_stake"), 0.0, "the stake hint stays under the picker")
	check_eq(Match.hint_lift(&"hint_hand"), 0.0, "the hand hint stays at the bottom")


## A controller player could not start a new game: there is no way to type the required name.
func test_a_controller_can_start_a_new_game() -> void:
	check_eq(Title.clean_name(Title.PAD_NAME), Title.PAD_NAME, "the filled-in name is a legal name")
	var title := (load("res://scenes/title/title.tscn") as PackedScene).instantiate() as Title
	var press := InputEventJoypadButton.new()
	press.button_index = JOY_BUTTON_A
	press.pressed = true
	title._input(press)
	check(title._on_pad, "a pad press is remembered")
	var key := InputEventKey.new()
	key.pressed = true
	title._input(key)
	check(not title._on_pad, "a key press takes over")
	title.free()


## Continue on a save with an empty name started the demo "Tester" game instead.
func test_a_save_with_an_empty_name_is_rejected() -> void:
	var old_path := GameState.save_path
	GameState.save_path = "user://test_qa_core_save.json"
	GameState.new_game("")
	GameState.save_game()
	GameState.new_game("Kept")
	check(not GameState.load_game(), "an empty name is a broken save")
	check_eq(GameState.player_name, "Kept", "and nothing is changed")
	DirAccess.remove_absolute(GameState.save_path)
	GameState.save_path = old_path


## The picker with its ready code run, outside the tree (tests run before it starts).
func _stake_picker() -> StakePicker:
	var picker := (load("res://scenes/ui/stake_picker.tscn") as PackedScene).instantiate() as StakePicker
	picker.notification(Node.NOTIFICATION_READY)
	return picker


## Back (Esc or B) did nothing on the pre-match and result screens.
func test_cancel_leaves_only_from_a_menu_with_a_leave_button() -> void:
	check(Match.cancel_leaves(true, true), "pre-match and result screens: back leaves")
	check(not Match.cancel_leaves(true, false), "test menu's opponent list has nothing to leave")
	check(not Match.cancel_leaves(false, true), "pickers and the slam: menu hidden, they own the key")
	check(not Match.cancel_leaves(false, false), "hidden and no leave button")
