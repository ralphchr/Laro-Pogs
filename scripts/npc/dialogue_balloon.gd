class_name DialogueBalloon
extends CanvasLayer
## The speech balloon for every conversation, trimmed from Dialogue Manager's example balloon (MIT).
## ui_accept or a click skips the typing and advances. ui_up / ui_down and ui_accept pick an answer,
## or scroll when a line exceeds the balloon's height cap.

## Action that skips typing or advances to the next line.
const NEXT_ACTION: StringName = &"ui_accept"
## Action that skips typing without advancing.
const SKIP_ACTION: StringName = &"ui_cancel"
## Mutations slower than this hide the balloon until the next line.
const MUTATION_HIDE_DELAY := 0.1
## Minimum panel height so short 1-2 row lines keep the original frame.
const MIN_PANEL_HEIGHT := 194.0
## Maximum fraction of viewport height the panel may occupy before scrolling internally.
const MAX_PANEL_HEIGHT_RATIO := 0.45
## Gap between the bottom of the balloon stack and the bottom of the viewport.
const BOTTOM_MARGIN := 20.0
## Minimum gap kept between the top of the screen and the balloon stack (including responses).
const TOP_MARGIN := 24.0
## Pixels scrolled per ui_up / ui_down key press when a line overflows into scroll mode.
const SCROLL_STEP := 48.0

var _resource: DialogueResource
var _extra_states: Array = []
var _waiting_for_input: bool = false
var _hide_for_mutation: bool = false
var _mutation_cooldown: Timer = Timer.new()
var _last_dialogue_width: float = -1.0

var _line: DialogueLine:
	set(value):
		_line = value
		if value == null:
			queue_free()
		else:
			_apply_line()

@onready var _balloon: Control = %Balloon
@onready var _stack: VBoxContainer = %Stack
@onready var _panel: PanelContainer = %Panel
@onready var _padding: MarginContainer = %Padding
@onready var _lines: VBoxContainer = %Lines
@onready var _character_label: RichTextLabel = %CharacterLabel
@onready var _dialogue_label: DialogueLabel = %DialogueLabel
@onready var _progress_slot: Control = %ProgressSlot
@onready var _responses_menu: DialogueResponsesMenu = %ResponsesMenu
@onready var _progress: Polygon2D = %Progress


func _ready() -> void:
	FontSetup.scale_theme(_balloon.theme)
	_character_label.add_theme_font_size_override("normal_font_size", FontSetup.scaled(_character_label.get_theme_font_size("normal_font_size")))
	_panel.custom_minimum_size.y = MIN_PANEL_HEIGHT
	_balloon.hide()
	_balloon.gui_input.connect(_on_balloon_gui_input)
	_balloon.resized.connect(update_layout)
	_dialogue_label.resized.connect(_on_dialogue_label_resized)
	_responses_menu.next_action = NEXT_ACTION
	_responses_menu.response_selected.connect(_on_response_selected)
	DialogueManager.mutated.connect(_on_mutated)
	_mutation_cooldown.one_shot = true
	_mutation_cooldown.timeout.connect(_on_mutation_cooldown_timeout)
	add_child(_mutation_cooldown)


func _process(_delta: float) -> void:
	if _line != null:
		_progress.visible = not _dialogue_label.is_typing and _line.responses.is_empty()


func _unhandled_input(_event: InputEvent) -> void:
	# Nothing behind the balloon reacts while it is open.
	get_viewport().set_input_as_handled()


## Called by DialogueManager.show_dialogue_balloon_scene().
func start(resource: DialogueResource, title: String, extra_game_states: Array = []) -> void:
	_resource = resource
	_extra_states = [self] + extra_game_states
	_line = await _resource.get_next_dialogue_line(title, _extra_states)


## Maximum height the dialogue panel may grow to before switching to internal scrolling.
func max_panel_height() -> float:
	var viewport_height: float = _viewport_size().y
	var cap: float = maxf(MIN_PANEL_HEIGHT, floorf(viewport_height * MAX_PANEL_HEIGHT_RATIO))
	if _responses_menu != null and _responses_menu.visible and _stack != null:
		var stack_sep: float = float(_stack.get_theme_constant("separation"))
		var responses_height: float = _responses_height()
		var room_below_responses: float = viewport_height - BOTTOM_MARGIN - TOP_MARGIN - responses_height - stack_sep
		cap = minf(cap, maxf(MIN_PANEL_HEIGHT, room_below_responses))
	return cap


## Target height of the dialogue panel for the current line and viewport (clamped between min and max).
func desired_panel_height() -> float:
	if _dialogue_label == null or _panel == null or _stack == null:
		return MIN_PANEL_HEIGHT
	var width: float = _dialogue_width()
	var content_height: float = _measure_dialogue_height(width)
	var needed: float = _panel_chrome_height() + content_height
	return clampf(needed, MIN_PANEL_HEIGHT, max_panel_height())


## Updates panel height clamping, scrolling mode, and stack anchoring for the current viewport and line.
func update_layout() -> void:
	if _dialogue_label == null or _panel == null or _stack == null:
		return
	var dialogue_width: float = _dialogue_width()
	_last_dialogue_width = _dialogue_label.size.x

	_dialogue_label.fit_content = true
	_dialogue_label.scroll_active = false
	_dialogue_label.custom_minimum_size.y = 0.0

	var max_height: float = max_panel_height()
	var max_dialogue_height: float = maxf(1.0, max_height - _panel_chrome_height())
	var content_height: float = _measure_dialogue_height(dialogue_width)

	if content_height > max_dialogue_height:
		_dialogue_label.fit_content = false
		_dialogue_label.scroll_active = true
		_dialogue_label.custom_minimum_size.y = max_dialogue_height

	# Re-anchor vertical offsets so the stack shrinks cleanly back down on shorter lines.
	_stack.offset_top = -BOTTOM_MARGIN
	_stack.offset_bottom = -BOTTOM_MARGIN


func _next(next_id: String) -> void:
	_line = await _resource.get_next_dialogue_line(next_id, _extra_states)


func _apply_line() -> void:
	_mutation_cooldown.stop()
	_hide_for_mutation = false
	_waiting_for_input = false
	_progress.hide()

	_character_label.visible = not _line.character.is_empty()
	_character_label.text = _line.character
	_dialogue_label.hide()
	_dialogue_label.dialogue_line = _line
	_dialogue_label.scroll_to_line(0)
	_responses_menu.hide()
	_responses_menu.responses = _line.responses

	_balloon.show()
	_balloon.focus_mode = Control.FOCUS_ALL
	_balloon.grab_focus()
	_dialogue_label.show()
	update_layout()
	update_layout.call_deferred()
	if not _line.text.is_empty():
		_dialogue_label.type_out()
		await _dialogue_label.finished_typing

	if _line.responses.is_empty():
		_waiting_for_input = true
		_balloon.grab_focus()
	else:
		# Showing the menu focuses its first answer.
		_balloon.focus_mode = Control.FOCUS_NONE
		_responses_menu.show()
		update_layout()
		update_layout.call_deferred()


func _viewport_size() -> Vector2:
	if _balloon != null and _balloon.size.x > 0.0 and _balloon.size.y > 0.0:
		return _balloon.size
	if is_inside_tree():
		var rect: Rect2 = get_viewport().get_visible_rect()
		if rect.size.x > 0.0 and rect.size.y > 0.0:
			return rect.size
	return Vector2(1280.0, 720.0)


func _dialogue_width() -> float:
	if is_inside_tree() and _dialogue_label.size.x > 0.0:
		return _dialogue_label.size.x
	var stack_width: float = _viewport_size().x - _stack.offset_left + _stack.offset_right
	return maxf(1.0, stack_width - _panel_chrome_width())


func _measure_dialogue_height(width: float) -> float:
	if is_inside_tree():
		var live_height: int = _dialogue_label.get_content_height()
		if live_height > 0:
			return float(live_height)
	var plain: String = _dialogue_label.get_parsed_text()
	if plain.is_empty():
		return 0.0
	var font: Font = _dialogue_font()
	if font == null:
		return 0.0
	var font_size: int = _dialogue_font_size()
	return font.get_multiline_string_size(plain, HORIZONTAL_ALIGNMENT_LEFT, width, font_size).y


func _dialogue_font() -> Font:
	var font: Font = _dialogue_label.get_theme_font("normal_font")
	if font != null:
		return font
	return ThemeDB.fallback_font


func _dialogue_font_size() -> int:
	if is_inside_tree():
		return _dialogue_label.get_theme_font_size("normal_font_size")
	if _balloon.theme != null and _balloon.theme.has_font_size("normal_font_size", "RichTextLabel"):
		return _balloon.theme.get_font_size("normal_font_size", "RichTextLabel")
	return _dialogue_label.get_theme_font_size("normal_font_size")


func _panel_style() -> StyleBox:
	if is_inside_tree():
		return _panel.get_theme_stylebox("panel")
	if _balloon.theme != null and _balloon.theme.has_stylebox("panel", "PanelContainer"):
		return _balloon.theme.get_stylebox("panel", "PanelContainer")
	return null


func _padding_margin(side: StringName) -> int:
	if is_inside_tree():
		return _padding.get_theme_constant(side)
	if _balloon.theme != null and _balloon.theme.has_constant(side, "MarginContainer"):
		return _balloon.theme.get_constant(side, "MarginContainer")
	return 0


func _panel_chrome_width() -> float:
	var style: StyleBox = _panel_style()
	var style_h: float = style.get_minimum_size().x if style != null else 0.0
	var pad_h: float = float(_padding_margin(&"margin_left") + _padding_margin(&"margin_right"))
	return style_h + pad_h


func _panel_chrome_height() -> float:
	var style: StyleBox = _panel_style()
	var style_v: float = style.get_minimum_size().y if style != null else 0.0
	var pad_v: float = float(_padding_margin(&"margin_top") + _padding_margin(&"margin_bottom"))
	var sep: float = float(_lines.get_theme_constant("separation"))
	var height: float = style_v + pad_v + _progress_slot.get_combined_minimum_size().y + sep
	if _character_label.visible:
		height += _character_height() + sep
	return height


func _character_height() -> float:
	if is_inside_tree():
		var live_h: float = _character_label.get_combined_minimum_size().y
		if live_h > 0.0:
			return live_h
	var font: Font = _dialogue_font()
	var char_size: int = _character_label.get_theme_font_size("normal_font_size")
	return font.get_height(char_size) if font != null else float(char_size)


func _responses_height() -> float:
	if _responses_menu == null or not _responses_menu.visible:
		return 0.0
	if is_inside_tree():
		var live_h: float = _responses_menu.get_combined_minimum_size().y
		if live_h > 0.0:
			return live_h
	var count: int = _responses_menu.get_menu_items().size()
	if count == 0:
		return 0.0
	var btn_style: StyleBox = _balloon.theme.get_stylebox("normal", "Button") if (_balloon.theme != null and _balloon.theme.has_stylebox("normal", "Button")) else null
	var btn_pad: float = btn_style.get_minimum_size().y if btn_style != null else 0.0
	var btn_font_size: int = _balloon.theme.default_font_size if (_balloon.theme != null and _balloon.theme.default_font_size > 0) else 26
	var font: Font = _dialogue_font()
	var row_h: float = btn_pad + (font.get_height(btn_font_size) if font != null else float(btn_font_size))
	var sep: float = float(_responses_menu.get_theme_constant("separation"))
	return count * row_h + maxf(0.0, float(count - 1)) * sep


func _on_dialogue_label_resized() -> void:
	if not is_equal_approx(_dialogue_label.size.x, _last_dialogue_width):
		update_layout()


func _scroll_dialogue(delta: float) -> void:
	var bar: VScrollBar = _dialogue_label.get_v_scroll_bar()
	if bar != null:
		bar.value = clampf(bar.value + delta, bar.min_value, bar.max_value)


func _on_balloon_gui_input(event: InputEvent) -> void:
	var mouse := event as InputEventMouseButton
	var clicked: bool = mouse != null and mouse.pressed and mouse.button_index == MOUSE_BUTTON_LEFT
	if _dialogue_label.is_typing:
		if clicked or event.is_action_pressed(NEXT_ACTION) or event.is_action_pressed(SKIP_ACTION):
			get_viewport().set_input_as_handled()
			_dialogue_label.skip_typing()
		return
	if not _waiting_for_input:
		return
	if _dialogue_label.scroll_active:
		if event.is_action_pressed(&"ui_down"):
			_scroll_dialogue(SCROLL_STEP)
			get_viewport().set_input_as_handled()
			return
		if event.is_action_pressed(&"ui_up"):
			_scroll_dialogue(-SCROLL_STEP)
			get_viewport().set_input_as_handled()
			return
	get_viewport().set_input_as_handled()
	if clicked or event.is_action_pressed(NEXT_ACTION):
		_next(_line.next_id)


func _on_response_selected(response: DialogueResponse) -> void:
	_next(response.next_id)


func _on_mutated(mutation: Dictionary) -> void:
	if not mutation.is_inline:
		_waiting_for_input = false
		_hide_for_mutation = true
		_mutation_cooldown.start(MUTATION_HIDE_DELAY)


func _on_mutation_cooldown_timeout() -> void:
	if _hide_for_mutation:
		_hide_for_mutation = false
		_balloon.hide()
