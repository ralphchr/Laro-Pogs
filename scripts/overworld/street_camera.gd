class_name StreetCamera
extends Camera3D
## Owner: feat/overworld. A fixed-angle camera that follows its target along the street, zooms
## between two limits and keeps the target's strip sharp for the tilt-shift look (GDD §7).

const PITCH_DEGREES := 50.0
## The point the camera looks at: it slides along x, and toward the target's z only when zoomed in.
const FOCUS_Y := 0.8
const FOCUS_Z := -0.2
const DISTANCE_DEFAULT := 17.0
const DISTANCE_MIN := 12.0
const DISTANCE_MAX := 20.0
const ZOOM_STEP := 1.5
## Higher follows more tightly.
const FOLLOW_RATE := 5.0
const ZOOM_RATE := 8.0
const STREET_HALF_LENGTH := 20.0
## How far the view leans toward the target's z at the closest zoom, so it never leaves the frame.
const ZOOM_Z_FOLLOW := 0.8
## Depth in front of and behind the target that stays sharp.
const SHARP_NEAR := 1.8
const SHARP_FAR := 3.6

var target: Node3D
## Half the length of the area the view must stay inside.
var half_length := STREET_HALF_LENGTH

var _focus_x := 0.0
var _distance := DISTANCE_DEFAULT
var _goal_distance := DISTANCE_DEFAULT


## Keeps a view of half-width half_view inside the street.
static func clamp_focus(x: float, half_length: float, half_view: float) -> float:
	var limit := maxf(half_length - half_view, 0.0)
	return clampf(x, -limit, limit)


## The distance after a number of zoom steps; negative steps move closer.
static func zoomed(distance: float, steps: int) -> float:
	return clampf(distance + steps * ZOOM_STEP, DISTANCE_MIN, DISTANCE_MAX)


## The z the camera looks at for a target at target_z, seen from this distance.
static func focus_z(target_z: float, distance: float) -> float:
	var closeness := clampf(inverse_lerp(DISTANCE_DEFAULT, DISTANCE_MIN, distance), 0.0, 1.0)
	return lerpf(FOCUS_Z, target_z, closeness * ZOOM_Z_FOLLOW)


## Jumps straight to where the camera is heading.
func snap() -> void:
	_distance = _goal_distance
	_focus_x = _goal_x()
	_apply()


func _process(delta: float) -> void:
	_distance = lerpf(_distance, _goal_distance, 1.0 - exp(-ZOOM_RATE * delta))
	_focus_x = lerpf(_focus_x, _goal_x(), 1.0 - exp(-FOLLOW_RATE * delta))
	_apply()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"zoom_in"):
		_goal_distance = zoomed(_goal_distance, -1)
	elif event.is_action_pressed(&"zoom_out"):
		_goal_distance = zoomed(_goal_distance, 1)


func _goal_x() -> float:
	if target == null:
		return _focus_x
	var size := get_viewport().get_visible_rect().size
	var half_view := _distance * tan(deg_to_rad(fov / 2.0)) * size.x / size.y
	return clamp_focus(target.position.x, half_length, half_view)


func _apply() -> void:
	var pitch := deg_to_rad(PITCH_DEGREES)
	rotation = Vector3(-pitch, 0.0, 0.0)
	var look_z := focus_z(target.position.z if target else FOCUS_Z, _distance)
	position = Vector3(_focus_x, FOCUS_Y, look_z) + Vector3(0.0, sin(pitch), cos(pitch)) * _distance
	var blur := attributes as CameraAttributesPractical
	if blur and target:
		var depth := (target.position + Vector3(0.0, FOCUS_Y, 0.0) - position).dot(-transform.basis.z)
		blur.dof_blur_near_distance = depth - SHARP_NEAR
		blur.dof_blur_far_distance = depth + SHARP_FAR
