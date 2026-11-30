class_name DialogueBalloon
extends CanvasLayer
## The speech balloon for every conversation, trimmed from Dialogue Manager's example balloon (MIT).
## ui_accept or a click skips the typing and advances. ui_up / ui_down and ui_accept pick an answer.

const NEXT_ACTION: StringName = &"ui_accept"
const SKIP_ACTION: StringName = &"ui_cancel"
## Mutations slower than this hide the balloon until the next line.
const MUTATION_HIDE_DELAY := 0.1

var _resource: DialogueResource
var _extra_states: Array = []
var _waiting_for_input: bool = false
var _hide_for_mutation: bool = false
var _mutation_cooldown: Timer = Timer.new()

var _line: DialogueLine:
	set(value):
		_line = value
		if value == null:
			queue_free()
		else:
			_apply_line()

@onready var _balloon: Control = %Balloon
@onready var _character_label: RichTextLabel = %CharacterLabel
@onready var _dialogue_label: DialogueLabel = %DialogueLabel
@onready var _responses_menu: DialogueResponsesMenu = %ResponsesMenu
@onready var _progress: Polygon2D = %Progress


func _ready() -> void:
	FontSetup.scale_theme(_balloon.theme)
	_character_label.add_theme_font_size_override("normal_font_size", FontSetup.scaled(_character_label.get_theme_font_size("normal_font_size")))
	_balloon.hide()
	_balloon.gui_input.connect(_on_balloon_gui_input)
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
	_responses_menu.hide()
	_responses_menu.responses = _line.responses

	_balloon.show()
	_balloon.focus_mode = Control.FOCUS_ALL
	_balloon.grab_focus()
	_dialogue_label.show()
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
