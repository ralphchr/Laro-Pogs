class_name SlamInput
extends Control
## Owner: feat/slam-input. The two-press slam: lock aim, then stop the power meter (GDD §3.2).
## Press = ui_accept (Space, Enter, controller A) or left mouse click.

## Both presses are in. The widget is already hidden, so begin() may be called again.
signal slam_committed(attempt: SlamAttempt)

## Centre of the sweet spot on the 0..1 meter. Mid-meter, so any width fits.
const SWEET_SPOT_CENTRE := 0.5
## The drift path swings through the centre while its direction turns (a rose curve): it passes
## dead centre every PI / swing rate (about 2.6 stack radii of travel) and never leaves the
## stack. Average speed is about 1 stack radius per unit of time.
const DRIFT_SWING_RATE := 1.2
## How fast the swing direction turns, in radians per unit of time.
const DRIFT_TURN_RATE := 0.7
## Parameter length after which the drift path repeats.
const DRIFT_PERIOD := TAU / 0.1
## Drawn radius of the aim target, in pixels.
const TARGET_RADIUS := 18.0
## Size of the power meter, in pixels.
const METER_SIZE := Vector2(420.0, 32.0)
## Gap between the power meter and the bottom of the widget, in pixels.
const METER_BOTTOM_MARGIN := 56.0
## Width of the meter's ink border, in pixels.
const METER_BORDER := 4.0
## How far the power marker sticks out above and below the meter, in pixels.
const MARKER_OVERHANG := 10.0
## Width of the power marker, in pixels.
const MARKER_WIDTH := 5.0

## Picks where on its path the aim target starts. Seed it for repeatable slams.
var rng := RandomNumberGenerator.new()

## Null while no slam is in progress.
var _tuning: MatchTuning
var _slammer: SlammerData
var _stack_rect: Rect2
## Locked aim_accuracy; negative while still aiming.
var _aim: float = -1.0
var _aim_time: float = 0.0
var _power_time: float = 0.0


## 1.0 at the centre, 0.0 at or past the radius.
static func aim_accuracy_for(pos: Vector2, centre: Vector2, radius: float) -> float:
	return clampf(1.0 - pos.distance_to(centre) / radius, 0.0, 1.0)


## 1.0 at the sweet spot's centre, 0.0 at its edges and outside. All values are meter fractions.
static func power_accuracy_for(pos: float, centre: float, width: float) -> float:
	return clampf(1.0 - absf(pos - centre) / (width / 2.0), 0.0, 1.0)


## Starts one slam. stack_rect is the stack's on-screen rect (from StackView.get_stack_screen_rect).
func begin(tuning: MatchTuning, slammer: SlammerData, stack_rect: Rect2) -> void:
	_tuning = tuning
	_slammer = slammer
	_stack_rect = stack_rect
	_aim = -1.0
	_aim_time = rng.randf() * DRIFT_PERIOD
	_power_time = 0.0
	show()
	grab_focus.call_deferred()
	queue_redraw()


func _process(delta: float) -> void:
	if not _is_slamming():
		return
	if _aim < 0.0:
		_aim_time += delta * _tuning.aim_drift_speed
	else:
		_power_time += delta * _tuning.power_meter_speed
	queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if _is_press(event):
		accept_event()
		_press()


## Catches presses when focus has moved elsewhere.
func _unhandled_input(event: InputEvent) -> void:
	if _is_press(event):
		get_viewport().set_input_as_handled()
		_press()


func _draw() -> void:
	if _tuning == null:
		return
	var target := make_canvas_position_local(_stack_rect.get_center() + _aim_offset() * _stack_rect.size / 2.0)
	# Chalk-yellow inside an ink outline reads on both the concrete and the pogs.
	draw_arc(target, TARGET_RADIUS, 0.0, TAU, 48, PixelTextures.INK, 7.0, true)
	draw_arc(target, TARGET_RADIUS, 0.0, TAU, 48, PixelTextures.YELLOW, 3.0, true)
	draw_circle(target, 5.0, PixelTextures.INK)
	draw_circle(target, 3.0, PixelTextures.YELLOW)

	var meter := Rect2(Vector2((size.x - METER_SIZE.x) / 2.0, size.y - METER_BOTTOM_MARGIN - METER_SIZE.y), METER_SIZE)
	var spot_width := _tuning.sweet_spot_width(_slammer) * METER_SIZE.x
	var spot_x := meter.position.x + SWEET_SPOT_CENTRE * METER_SIZE.x
	draw_rect(meter.grow(METER_BORDER), PixelTextures.INK)
	draw_rect(meter, PixelTextures.CREAM)
	draw_rect(Rect2(spot_x - spot_width / 2.0, meter.position.y, spot_width, METER_SIZE.y), PixelTextures.GREEN)
	draw_line(Vector2(spot_x, meter.position.y), Vector2(spot_x, meter.end.y), PixelTextures.INK, 2.0)
	if _aim >= 0.0:
		var marker_x := meter.position.x + _power_position() * METER_SIZE.x
		var marker_top := Vector2(marker_x, meter.position.y - MARKER_OVERHANG)
		var marker_bottom := Vector2(marker_x, meter.end.y + MARKER_OVERHANG)
		draw_line(marker_top, marker_bottom, PixelTextures.INK, MARKER_WIDTH + 4.0)
		draw_line(marker_top, marker_bottom, PixelTextures.RED, MARKER_WIDTH)


func _is_slamming() -> bool:
	return _tuning != null and is_visible_in_tree()


func _is_press(event: InputEvent) -> bool:
	if not _is_slamming():
		return false
	var click := event as InputEventMouseButton
	if click != null:
		return click.pressed and click.button_index == MOUSE_BUTTON_LEFT
	return event.is_action_pressed(&"ui_accept")


## The aim target's position in stack radii: (0, 0) is the centre, length 1 is the edge.
func _aim_offset() -> Vector2:
	return Vector2.from_angle(_aim_time * DRIFT_TURN_RATE) * sin(_aim_time * DRIFT_SWING_RATE)


## Marker position on the meter, ping-ponging between 0 and 1.
func _power_position() -> float:
	return pingpong(_power_time, 1.0)


func _press() -> void:
	if _aim < 0.0:
		# Measured in stack radii, so a foreshortened (elliptical) stack scores evenly.
		_aim = aim_accuracy_for(_aim_offset(), Vector2.ZERO, 1.0)
		queue_redraw()
		return
	var power := power_accuracy_for(_power_position(), SWEET_SPOT_CENTRE, _tuning.sweet_spot_width(_slammer))
	var attempt := SlamAttempt.make(_aim, power)
	# Reset before emitting, so a handler may call begin() again.
	_tuning = null
	hide()
	slam_committed.emit(attempt)
