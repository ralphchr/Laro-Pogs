class_name OverworldPlayer
extends CharacterBody3D
## Owner: feat/overworld. The kid the player walks around as. Moves on the move_* actions and uses
## the nearest Interactable in reach.

const SPEED := 3.5
## Height of the prompt above an interactable, unless it sets the "prompt_height" metadata.
const PROMPT_HEIGHT := 3.4

@export var look: CharacterLook

## While false the player ignores input and stands still. Set during dialogue and menus.
var input_enabled: bool = true

var _facing: StringName = &"down"
var _target: Interactable

@onready var _sprite: AnimatedSprite3D = $Sprite
@onready var _reach: Area3D = $Reach
@onready var _prompt: Label3D = $Prompt


## Index of the point closest to from, measured on the ground, or -1 if there are none.
static func nearest_index(from: Vector3, points: PackedVector3Array) -> int:
	var best := -1
	var best_distance := INF
	for index: int in points.size():
		var distance := Vector2(points[index].x - from.x, points[index].z - from.z).length_squared()
		if distance < best_distance:
			best = index
			best_distance = distance
	return best


## The facing for a movement vector (x right, y down). Exact diagonals face up or down.
static func facing_for(direction: Vector2) -> StringName:
	if absf(direction.x) > absf(direction.y):
		return &"right" if direction.x > 0.0 else &"left"
	return &"down" if direction.y > 0.0 else &"up"


func _ready() -> void:
	_prompt.font_size = FontSetup.scaled(_prompt.font_size)
	motion_mode = CharacterBody3D.MOTION_MODE_FLOATING
	var shown := look if look else CharacterLook.new()
	var height := PixelSprites.ADULT_HEIGHT if shown.is_adult else PixelSprites.KID_HEIGHT
	BlockKit.stand_up(_sprite, height)
	BlockKit.add_shadow(self, height)
	_sprite.sprite_frames = PixelSprites.character_frames(shown)
	_sprite.play(&"idle_down")


func _physics_process(_delta: float) -> void:
	var direction := Vector2.ZERO
	if input_enabled:
		direction = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down")
	velocity = Vector3(direction.x, 0.0, direction.y) * SPEED
	move_and_slide()
	var walking := not direction.is_zero_approx()
	if walking:
		_facing = facing_for(direction)
	var animation := StringName(("walk_" if walking else "idle_") + _facing)
	if _sprite.animation != animation:
		_sprite.play(animation)
	_update_target()


func _unhandled_input(event: InputEvent) -> void:
	if input_enabled and is_instance_valid(_target) and event.is_action_pressed(&"interact"):
		get_viewport().set_input_as_handled()
		_target.interact()


func _update_target() -> void:
	var found: Array[Interactable] = []
	var points := PackedVector3Array()
	if input_enabled:
		for area: Area3D in _reach.get_overlapping_areas():
			var candidate := area as Interactable
			if candidate and not candidate.is_queued_for_deletion():
				found.append(candidate)
				points.append(candidate.global_position)
	var index := nearest_index(global_position, points)
	_target = null
	if index >= 0:
		_target = found[index]
		var height: float = _target.get_meta(&"prompt_height", PROMPT_HEIGHT)
		_prompt.text = _target.prompt
		_prompt.global_position = points[index] + Vector3(0.0, height, 0.0)
	_prompt.visible = index >= 0
