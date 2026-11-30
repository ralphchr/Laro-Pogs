extends TestCase
## Dialogue balloon sizing, upward growth, overflow scrolling, and response positioning.

const BALLOON_SCENE: PackedScene = preload("res://scenes/npc/balloon.tscn")
const DIALOGUE_DIR := "res://dialogue"
const VIEWPORTS: Array[Vector2] = [Vector2(1280.0, 720.0), Vector2(1920.0, 1080.0)]


func test_balloon_scene_stacks_responses_above_panel() -> void:
	var balloon := _spawn(Vector2(1280.0, 720.0))
	var stack := balloon.get_node_or_null("%Stack") as VBoxContainer
	var menu := balloon.get_node_or_null("%ResponsesMenu") as DialogueResponsesMenu
	var panel := balloon.get_node_or_null("%Panel") as PanelContainer
	var label := balloon.get_node_or_null("%DialogueLabel") as DialogueLabel
	var speaker := balloon.get_node_or_null("%CharacterLabel") as RichTextLabel
	var progress := balloon.get_node_or_null("%Progress") as Polygon2D
	check(stack != null, "Stack VBoxContainer exists")
	check(menu != null, "ResponsesMenu exists")
	check(panel != null, "Panel PanelContainer exists")
	check(label != null, "DialogueLabel exists")
	check(speaker != null, "CharacterLabel exists")
	check(progress != null, "Progress Polygon2D exists")
	if stack != null and menu != null and panel != null:
		check_eq(menu.get_parent(), stack, "ResponsesMenu is inside Stack")
		check_eq(panel.get_parent(), stack, "Panel is inside Stack")
		check(menu.get_index() < panel.get_index(), "ResponsesMenu sits above Panel in Stack")
		check_eq(stack.grow_vertical, Control.GROW_DIRECTION_BEGIN, "Stack grows upward from bottom anchor")
		check_eq(stack.anchor_top, 1.0, "Stack top anchor is pinned to bottom")
		check_eq(stack.anchor_bottom, 1.0, "Stack bottom anchor is pinned to bottom")
		check_eq(stack.alignment, BoxContainer.ALIGNMENT_END, "Stack aligns children to bottom")
		check(stack.get_theme_constant("separation") > 0, "Stack keeps a positive gap between responses and panel")
		check_eq(panel.custom_minimum_size.y, DialogueBalloon.MIN_PANEL_HEIGHT, "Panel preserves minimum height")
	balloon.free()


func test_short_line_keeps_minimum_height_without_scrolling() -> void:
	for vp: Vector2 in VIEWPORTS:
		var balloon := _spawn(vp)
		_show_line(balloon, "Jun-Jun", "Two slams.")
		var label := balloon.get_node("%DialogueLabel") as DialogueLabel
		var stack := balloon.get_node("%Stack") as VBoxContainer
		check_eq(balloon.desired_panel_height(), DialogueBalloon.MIN_PANEL_HEIGHT, "short line keeps min height at %s" % vp)
		check(label.fit_content, "short line uses fit_content at %s" % vp)
		check(not label.scroll_active, "short line does not scroll at %s" % vp)
		check_eq(stack.offset_bottom, -DialogueBalloon.BOTTOM_MARGIN, "stack stays anchored to bottom margin at %s" % vp)
		balloon.free()


func test_long_line_grows_upward_above_minimum_height() -> void:
	var vp := Vector2(1280.0, 720.0)
	var balloon := _spawn(vp)
	var tall_text := (
		"Want something tougher? Go to the court. Rina's there. She's even better than me, "
		+ "and don't you dare tell her I said that. Once you beat her, try the school yard "
		+ "and the alley behind the market, then come back here when you think your slam can "
		+ "handle champion rules on painted concrete."
	)
	_show_line(balloon, "Jun-Jun", tall_text)
	var label := balloon.get_node("%DialogueLabel") as DialogueLabel
	var stack := balloon.get_node("%Stack") as VBoxContainer
	var panel_h: float = balloon.desired_panel_height()
	check(panel_h > DialogueBalloon.MIN_PANEL_HEIGHT, "multi-row line grows panel above min height (got %.1f)" % panel_h)
	check(panel_h <= balloon.max_panel_height(), "grown panel stays within height cap (%.1f <= %.1f)" % [panel_h, balloon.max_panel_height()])
	check(label.fit_content and not label.scroll_active, "line within cap grows without scrolling")
	check_eq(stack.offset_bottom, -DialogueBalloon.BOTTOM_MARGIN, "grown panel stays anchored to bottom")
	balloon.free()


func test_extreme_line_caps_height_scrolls_and_shrinks_back() -> void:
	var extreme_text := ""
	for i: int in 20:
		extreme_text += "Every summer the barangay plaza fills up from the basketball court to the sari-sari store with kids trading cardboard pogs and plastic slammers. "
	for vp: Vector2 in VIEWPORTS:
		var balloon := _spawn(vp)
		_show_line(balloon, "Kagawad Liza", extreme_text)
		var label := balloon.get_node("%DialogueLabel") as DialogueLabel
		var cap: float = balloon.max_panel_height()
		var capped_h: float = balloon.desired_panel_height()
		check(label.scroll_active, "extreme line enables scrolling at %s" % vp)
		check(not label.fit_content, "extreme line disables fit_content at %s" % vp)
		check(capped_h <= cap + 0.5, "extreme line panel height capped at %s (%.1f <= %.1f)" % [vp, capped_h, cap])
		check(label.custom_minimum_size.y > 0.0 and label.custom_minimum_size.y < cap, "scroll area fits inside panel chrome at %s" % vp)

		_show_line(balloon, "Kagawad Liza", "Back to normal.")
		check(not label.scroll_active, "short line disables scrolling after extreme line at %s" % vp)
		check(label.fit_content, "short line restores fit_content at %s" % vp)
		check_eq(label.custom_minimum_size.y, 0.0, "short line clears fixed scroll height at %s" % vp)
		check_eq(balloon.desired_panel_height(), DialogueBalloon.MIN_PANEL_HEIGHT, "panel shrinks back to min height at %s" % vp)
		balloon.free()


func test_responses_always_sit_above_panel_with_headroom() -> void:
	var longest_with_responses := "But whatever you stake in each match comes back to you. Nothing on the table is lost, win or lose."
	var medium_tall := (
		"Want something tougher? Go to the court. Rina's there. She's even better than me, "
		+ "and don't you dare tell her I said that. Once you beat her, try the school yard "
		+ "and the alley behind the market, then come back here when you think your slam can "
		+ "handle champion rules on painted concrete."
	)
	var extreme := ""
	for i: int in 20:
		extreme += "Every summer the barangay plaza fills up with kids bringing shoeboxes of cardboard pogs and heavy plastic slammers for the fiesta bracket. "
	var cases: Array[Array] = [
		["longest game line with responses", longest_with_responses, ["See the bracket.", "Maybe later."]],
		["grown multi-row line with responses", medium_tall, ["Game. I'll arrange them.", "Sure, a fair match.", "Let me think about it."]],
		["extreme scrollable line with responses", extreme, ["Game. I'll arrange them.", "Let me think about it."]],
	]
	for vp: Vector2 in VIEWPORTS:
		var balloon := _spawn(vp)
		var stack := balloon.get_node("%Stack") as VBoxContainer
		var menu := balloon.get_node("%ResponsesMenu") as DialogueResponsesMenu
		var panel := balloon.get_node("%Panel") as PanelContainer
		var sep: float = float(stack.get_theme_constant("separation"))
		for entry: Array in cases:
			var case_name: String = entry[0]
			var text: String = entry[1]
			var choices: Array = entry[2]
			_show_line(balloon, "Kagawad Liza", text, choices)
			var panel_h: float = balloon.desired_panel_height()
			var responses_h: float = balloon._responses_height()
			var panel_top: float = vp.y - DialogueBalloon.BOTTOM_MARGIN - panel_h
			var menu_bottom: float = panel_top - sep
			var menu_top: float = menu_bottom - responses_h
			check(menu.visible, "%s shows ResponsesMenu at %s" % [case_name, vp])
			check(menu.get_index() < panel.get_index(), "%s keeps ResponsesMenu stacked above Panel at %s" % [case_name, vp])
			check(responses_h > 0.0, "%s measures positive ResponsesMenu height at %s" % [case_name, vp])
			check(menu_bottom < panel_top, "%s keeps a gap above panel at %s" % [case_name, vp])
			check(menu_top >= DialogueBalloon.TOP_MARGIN - 0.5, "%s stays on-screen at %s (top=%.1f)" % [case_name, vp, menu_top])
		balloon.free()


func test_every_dialogue_line_fits_without_overflow() -> void:
	var checked_lines := 0
	var max_name := "Maximiliano!"  # Max 12-character player name.
	for vp: Vector2 in VIEWPORTS:
		var balloon := _spawn(vp)
		var label := balloon.get_node("%DialogueLabel") as DialogueLabel
		for file: String in DirAccess.get_files_at(DIALOGUE_DIR):
			if not file.ends_with(".dialogue"):
				continue
			var path: String = DIALOGUE_DIR.path_join(file)
			var compiled: DMCompilerResult = DMCompiler.compile_string(FileAccess.get_file_as_string(path), path)
			for line_id: String in compiled.lines:
				var raw: Dictionary = compiled.lines[line_id]
				if raw.get("type", "") != DMConstants.TYPE_DIALOGUE:
					continue
				var speaker: String = str(raw.get("character", ""))
				var text: String = str(raw.get("text", ""))
				text = text.replace("{{GameState.player_name}}", max_name)
				text = text.replace("{{Tournament.ENTRY_FEE}}", str(Tournament.ENTRY_FEE))
				_show_line(balloon, speaker, text)
				checked_lines += 1
				var panel_h: float = balloon.desired_panel_height()
				var cap: float = balloon.max_panel_height()
				check(not label.scroll_active, "%s:%s fits without scrolling at %s" % [file, line_id, vp])
				check(panel_h <= cap + 0.5, "%s:%s within cap at %s (%.1f <= %.1f)" % [file, line_id, vp, panel_h, cap])
				check(panel_h >= DialogueBalloon.MIN_PANEL_HEIGHT, "%s:%s keeps min height at %s" % [file, line_id, vp])
		balloon.free()
	check(checked_lines > 400, "scanned every dialogue file across viewports (checked %d)" % checked_lines)


func _spawn(viewport_size: Vector2) -> DialogueBalloon:
	var balloon := BALLOON_SCENE.instantiate() as DialogueBalloon
	var menu := balloon.get_node("%ResponsesMenu") as DialogueResponsesMenu
	menu.auto_configure_focus = false
	if menu.response_template != null:
		menu.response_template.hide()
	balloon.notification(Node.NOTIFICATION_READY)
	var control := balloon.get_node("%Balloon") as Control
	control.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	control.position = Vector2.ZERO
	control.size = viewport_size
	return balloon


func _show_line(balloon: DialogueBalloon, speaker: String, text: String, response_texts: Array = []) -> void:
	var control := balloon.get_node("%Balloon") as Control
	var char_label := balloon.get_node("%CharacterLabel") as RichTextLabel
	var label := balloon.get_node("%DialogueLabel") as DialogueLabel
	var menu := balloon.get_node("%ResponsesMenu") as DialogueResponsesMenu
	char_label.visible = not speaker.is_empty()
	char_label.text = speaker
	var line := DialogueLine.new({
		"id": "1",
		"next_id": "2",
		"type": DMConstants.TYPE_DIALOGUE,
		"character": speaker,
		"text": text,
	})
	var responses: Array = []
	for i: int in response_texts.size():
		responses.append(DialogueResponse.new({
			"id": "r%d" % i,
			"type": DMConstants.TYPE_RESPONSE,
			"next_id": "2",
			"is_allowed": true,
			"character": "",
			"character_replacements": [] as Array[Dictionary],
			"text": str(response_texts[i]),
			"text_replacements": [] as Array[Dictionary],
			"tags": PackedStringArray(),
			"translation_key": str(response_texts[i]),
			"condition_as_text": "",
		}))
	line.responses = responses
	label.dialogue_line = line
	label.visible_characters = -1
	menu.responses = responses
	menu.visible = not responses.is_empty()
	control.show()
	label.show()
	balloon.update_layout()
