extends TestCase
## Onboarding (feat/onboarding): the How to play and Credits screens and the first-time hints.

const HOW := preload("res://scenes/menus/how_to_play.tscn")
const CREDITS := preload("res://scenes/menus/credits.tscn")


func test_screens_instantiate_and_build_in_a_tree() -> void:
	for scene: PackedScene in [HOW, CREDITS]:
		var screen := scene.instantiate() as MenuScreen
		check(screen != null, "a MenuScreen")
		screen.notification(Node.NOTIFICATION_READY)
		check((screen.find_child("Close", true, false) as Button) != null, "has a Close button")
		screen.free()


func test_how_to_play_lists_every_used_action_with_its_real_keys() -> void:
	var screen := HOW.instantiate() as HowToPlay
	screen.notification(Node.NOTIFICATION_READY)
	var texts: Array[String] = []
	for label: Node in screen.find_children("*", "Label", true, false):
		texts.append((label as Label).text)
	var listed: Array[StringName] = []
	for row: Array in Onboarding.CONTROLS:
		listed.append_array(row[1])
		var keys := Onboarding.bindings_text(row[1])
		check(not keys.is_empty(), "%s has bindings" % row[0])
		check(texts.has(keys), "%s shows %s" % [row[0], keys])
	for action: StringName in [&"move_left", &"move_right", &"move_up", &"move_down", &"interact",
			&"open_bag", &"zoom_in", &"zoom_out", &"pause", &"ui_accept", &"ui_cancel"]:
		check(listed.has(action), "%s is listed" % action)
	screen.free()


func test_each_hint_shows_once() -> void:
	var flags: Dictionary[StringName, bool] = {}
	for flag: StringName in Onboarding.HINTS:
		check(Onboarding.hint_due(flag, flags), "%s due on a fresh save" % flag)
		flags[flag] = true
		check(not Onboarding.hint_due(flag, flags), "%s never again" % flag)
	check(not Onboarding.hint_due(&"hint_other", {}), "unknown flags never show")
	check_eq(Onboarding.HINTS.keys().size(), 3, "three hints")


func test_credits_omit_inkoria_without_the_font() -> void:
	var without := "\n".join(Credits.lines(false))
	var with := "\n".join(Credits.lines(true))
	check(not without.contains("INKORIA"), "no INKORIA without the font")
	check(with.contains("INKORIA"), "INKORIA with the font")
	for text: String in [without, with]:
		check(text.contains("Godot") and text.contains("Dialogue Manager") and text.contains("provisional"), "core credits")
