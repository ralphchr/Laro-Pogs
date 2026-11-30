class_name StackView
extends Node3D
## Owner: feat/stack-view. The 3D stack, its camera, and the slam animation (GDD §3.4).
## Purely cosmetic: the outcome is already decided, this only shows it.

signal outcome_finished

## Pog size in metres.
const POG_RADIUS := 0.2
const POG_HEIGHT := 0.02
## How far off-centre the slammer lands at aim accuracy 0.
const MAX_MISS := POG_RADIUS * 1.5
## Half the height of the Slammer mesh in stack_view.tscn.
const SLAMMER_HALF_HEIGHT := 0.03
const DROP_HEIGHT := 0.9
## High enough for the slammer to bounce out of frame and clear the view.
const REBOUND_HEIGHT := 1.6
const YAW_JITTER := 0.15

## Seconds. Drop + stagger + flight stays under 1.5.
const DROP_TIME := 0.25
## Spread between the top pog leaving and the bottom one.
const STAGGER_TIME := 0.2
const FLIGHT_TIME := 0.8

## Handover (a miss gives the stack away): how far the stack slides, in metres, towards
## the receiver. The player's side is the bottom of the screen (towards the camera, +z),
## the opponent's the top (away from it, -z).
const HANDOVER_DISTANCE := 0.55
## Sideways wobble of each slid pog, so the pile reads as pushed rather than teleported.
const HANDOVER_JITTER := 0.03
## Seconds: one pog's slide, and the spread between the top pog starting and the bottom one.
const HANDOVER_TIME := 0.45
const HANDOVER_STAGGER := 0.2

## Landing distance from the stack as (min, max): flipped and edge pogs, then knocked away ones.
const NEAR_RING := Vector2(0.65, 0.9)
const FAR_RING := Vector2(1.3, 1.55)
## Knocked away pogs fly mostly sideways, within this angle, so they stay on screen.
const FAR_SPREAD := 0.6
## Flattens the landing rings in depth, where the camera sees less ground.
const DEPTH_SQUASH := 0.65
## Tilt from flat of a pog propped on its edge (75 degrees).
const EDGE_TILT := PI * 5.0 / 12.0
## Turn of an edge pog's face from the camera towards the stack (70 degrees).
const EDGE_YAW := PI * 7.0 / 18.0
## Peak height of each landing's flight.
const ARCS := {
	MatchEnums.Landing.FACE_DOWN: 0.12,
	MatchEnums.Landing.FACE_UP: 0.55,
	MatchEnums.Landing.EDGE: 0.55,
	MatchEnums.Landing.KNOCKED_AWAY: 0.15,
}

## Slam feel (cosmetic only; none of it changes an outcome). Metres and seconds.
## Hit-stop: the slam tween freezes this long as the slammer lands.
const HIT_STOP_TIME := 0.065
## Camera shake: strength = power * (SHAKE_BASE + SHAKE_PER_FLIP * pogs flipped), capped.
## Metres of camera offset; the cap is a few pixels, so the pixel art never blurs.
const SHAKE_BASE := 0.006
const SHAKE_PER_FLIP := 0.002
const SHAKE_MAX := 0.02
const SHAKE_TIME := 0.18
## Squash: the stack's height scale at the hit, easing back over SQUASH_TIME.
const SQUASH_SCALE_Y := 0.85
const SQUASH_TIME := 0.14
## Dust puff at the hit point.
const DUST_COUNT := 14
const DUST_LIFETIME := 0.45
const DUST_SPEED := Vector2(0.4, 0.9)
const DUST_GRAVITY := 1.6
const DUST_SIZE := 0.03
const DUST_COLOR := Color(0.92, 0.85, 0.74, 0.9)

const POG_SHADER: Shader = preload("res://scripts/stack/pog.gdshader")

## Cosmetic randomness (yaw jitter, landing spots). Seed it for repeatable runs.
var rng := RandomNumberGenerator.new()

var _tween: Tween
var _fx_tween: Tween
var _camera_home := Vector3.ZERO
var _dust: CPUParticles3D
var _pog_mesh := _make_pog_mesh()


func _ready() -> void:
	# The street's concrete (GDD §7). The ground material tiles it once per metre.
	var plane := ($Ground as MeshInstance3D).mesh as PlaneMesh
	var ground := plane.material as StandardMaterial3D
	ground.albedo_texture = PixelTextures.road()
	_camera_home = ($Camera3D as Camera3D).position
	_dust = _make_dust()
	add_child(_dust)


## Rebuilds the visible stack. Index 0 = top.
func show_stack(stack: Array[PogData]) -> void:
	if _tween:
		_tween.kill()
	_reset_feel()
	($Slammer as Node3D).hide()
	for old: Node in $Pogs.get_children():
		$Pogs.remove_child(old)
		old.queue_free()
	for i: int in stack.size():
		var material := ShaderMaterial.new()
		material.shader = POG_SHADER
		material.set_shader_parameter(&"face_color", stack[i].color)
		material.set_shader_parameter(&"face_texture", PogFaces.texture_for(stack[i]))
		material.set_shader_parameter(&"radius", POG_RADIUS)
		var pog := MeshInstance3D.new()
		pog.mesh = _pog_mesh
		pog.material_override = material
		# Face-down: rolled over so the grey back is up.
		pog.basis = Basis(Vector3.UP, rng.randf_range(-YAW_JITTER, YAW_JITTER)) * Basis(Vector3.RIGHT, PI)
		pog.position.y = _level_height(stack.size() - 1 - i)
		$Pogs.add_child(pog)


## Animates outcome.stack_before according to outcome.landings, then emits outcome_finished.
func play_outcome(outcome: SlamOutcome) -> void:
	show_stack(outcome.stack_before)
	var hit := slam_point(outcome.attempt.aim_accuracy)
	var above := hit + Vector3.UP * DROP_HEIGHT
	var ends := plan_landings(outcome.landings)
	var slammer := $Slammer as Node3D
	slammer.position = above
	slammer.show()
	_tween = create_tween().set_parallel()
	_tween.tween_property(slammer, ^"position", hit, DROP_TIME) \
			.set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_tween.tween_property(slammer, ^"position", hit + Vector3.UP * REBOUND_HEIGHT, FLIGHT_TIME * 0.5) \
			.from(hit).set_delay(DROP_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_tween.tween_callback(Audio.play_sfx.bind(Audio.SFX_SLAM)).set_delay(DROP_TIME)
	var flipped := outcome.landings.size() - outcome.landings.count(MatchEnums.Landing.FACE_DOWN)
	var strength := shake_strength(outcome.attempt.power_accuracy, flipped)
	_tween.tween_callback(_on_hit.bind(hit, strength)).set_delay(DROP_TIME)
	if outcome.landings.has(MatchEnums.Landing.FACE_UP): _tween.tween_callback(Audio.play_sfx.bind(Audio.SFX_FLIP)).set_delay(DROP_TIME + STAGGER_TIME)
	for i: int in ends.size():
		var pog := $Pogs.get_child(i) as Node3D
		var arc: float = ARCS[outcome.landings[i]]
		_tween.tween_method(_fly.bind(pog, pog.transform, ends[i], arc), 0.0, 1.0, FLIGHT_TIME) \
				.set_delay(DROP_TIME + STAGGER_TIME * i / ends.size())
	_tween.finished.connect(_on_slam_finished.bind(outcome))


## Camera shake strength in metres: 0 for a whiff (nothing flipped or no power), rising
## with power (0 to 1) and with pogs flipped, never above SHAKE_MAX.
static func shake_strength(power_accuracy: float, flipped: int) -> float:
	if flipped <= 0:
		return 0.0
	return minf(clampf(power_accuracy, 0.0, 1.0) * (SHAKE_BASE + SHAKE_PER_FLIP * flipped), SHAKE_MAX)


## The stack's rect on screen, for SlamInput's aim target: a square centred on the
## top pog, as wide as the pog appears.
func get_stack_screen_rect() -> Rect2:
	var camera := $Camera3D as Camera3D
	var top := to_global(_top_center())
	var center := camera.unproject_position(top)
	var rim := camera.unproject_position(top + camera.global_basis.x * POG_RADIUS)
	return Rect2(center, Vector2.ZERO).grow(center.distance_to(rim))


## Where the slammer strikes the shown stack: off-centre by the aim error.
func slam_point(aim_accuracy: float) -> Vector3:
	var direction := Vector3.RIGHT.rotated(Vector3.UP, rng.randf() * TAU)
	var miss := direction * (1.0 - aim_accuracy) * MAX_MISS
	return _top_center() + miss + Vector3.UP * SLAMMER_HALF_HEIGHT


## Where each shown pog ends up for these landings, in stack order. Face-down pogs
## restack without gaps; the rest scatter around the stack.
func plan_landings(landings: Array[MatchEnums.Landing]) -> Array[Transform3D]:
	var ends: Array[Transform3D] = []
	var survivors := landings.count(MatchEnums.Landing.FACE_DOWN)
	var scattered := landings.size() - survivors
	var angle := rng.randf() * TAU
	var side := PI * rng.randi_range(0, 1)
	for i: int in landings.size():
		var from := ($Pogs.get_child(i) as Node3D).transform
		# A hair of extra height per pog stops overlapping landers from z-fighting.
		var ground := POG_HEIGHT * 0.5 + i * 0.001
		match landings[i]:
			MatchEnums.Landing.FACE_DOWN:
				survivors -= 1
				ends.append(Transform3D(from.basis, Vector3(0.0, _level_height(survivors), 0.0)))
			MatchEnums.Landing.FACE_UP:
				angle += TAU / scattered
				var spot := _spot(angle, NEAR_RING)
				var flip := Basis(Vector3.UP.cross(spot).normalized(), PI)
				ends.append(Transform3D(flip * from.basis, spot + Vector3.UP * ground))
			MatchEnums.Landing.EDGE:
				angle += TAU / scattered
				var spot := _spot(angle, NEAR_RING)
				# Propped on its rim, turned sideways so it does not read as lying flat.
				var turn := Basis(Vector3.UP, -EDGE_YAW if spot.x > 0.0 else EDGE_YAW)
				var tilt := turn * Basis(Vector3.RIGHT, PI + EDGE_TILT)
				var rise := POG_RADIUS * sin(EDGE_TILT) + ground * cos(EDGE_TILT)
				ends.append(Transform3D(tilt * from.basis, spot + Vector3.UP * rise))
			MatchEnums.Landing.KNOCKED_AWAY:
				side += PI
				var spot := _spot(side + rng.randf_range(-FAR_SPREAD, FAR_SPREAD), FAR_RING)
				ends.append(Transform3D(from.basis, spot + Vector3.UP * ground))
	return ends


## Where each pog in `from` ends up when the stack is handed to `receiver`: slid across
## the table past the stack, same height and face-down, with a hair of sideways wobble.
## An empty `from` plans no move.
func plan_handover(from: Array[Transform3D], receiver: MatchEnums.Side) -> Array[Transform3D]:
	var ends: Array[Transform3D] = []
	var direction := 1.0 if receiver == MatchEnums.Side.PLAYER else -1.0
	for pose: Transform3D in from:
		var wobble := rng.randf_range(-HANDOVER_JITTER, HANDOVER_JITTER)
		ends.append(Transform3D(pose.basis, pose.origin + Vector3(wobble, 0.0, direction * HANDOVER_DISTANCE)))
	return ends


## Tween step: blends a pog between two poses along a parabolic arc.
func _fly(t: float, pog: Node3D, from: Transform3D, to: Transform3D, arc: float) -> void:
	var pose := from.interpolate_with(to, t)
	pose.origin.y += arc * 4.0 * t * (1.0 - t)
	pog.transform = pose


## The slammer lands: freeze the slam tween (not the game), squash the stack, puff dust.
func _on_hit(point: Vector3, strength: float) -> void:
	var tween := _tween
	tween.pause()
	_squash()
	# The slammer rides the stack down instead of hovering over it.
	($Slammer as Node3D).position.y -= _top_center().y * (1.0 - SQUASH_SCALE_Y)
	_dust.position = point
	_dust.emitting = true
	# Real time, so a slowed or paused game cannot leave the tween frozen.
	get_tree().create_timer(HIT_STOP_TIME, true, false, true).timeout.connect(_end_hit_stop.bind(tween, strength))


func _squash() -> void:
	($Pogs as Node3D).scale.y = SQUASH_SCALE_Y


## Thaws the slam tween, then lets the stack spring back and the camera shake.
## Does nothing if a new stack was shown during the freeze.
func _end_hit_stop(tween: Tween, strength: float) -> void:
	if not tween.is_valid() or tween != _tween:
		return
	tween.play()
	if _fx_tween:
		_fx_tween.kill()
	_fx_tween = create_tween().set_parallel()
	_fx_tween.tween_property($Pogs, ^"scale:y", 1.0, SQUASH_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	if strength > 0.0:
		_fx_tween.tween_method(_shake_step.bind(strength), 0.0, 1.0, SHAKE_TIME)
	_fx_tween.chain().tween_callback(_reset_feel)


## Tween step: a random camera nudge in the screen plane that fades out as t goes 0 to 1.
func _shake_step(t: float, strength: float) -> void:
	var camera := $Camera3D as Camera3D
	var push := strength * (1.0 - t)
	camera.position = _camera_home + camera.basis.x * randf_range(-push, push) + camera.basis.y * randf_range(-push, push)


func _reset_feel() -> void:
	if _fx_tween:
		_fx_tween.kill()
	($Camera3D as Camera3D).position = _camera_home
	($Pogs as Node3D).scale = Vector3.ONE


func _make_dust() -> CPUParticles3D:
	var dust := CPUParticles3D.new()
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * DUST_SIZE
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	material.vertex_color_use_as_albedo = true
	quad.material = material
	dust.mesh = quad
	dust.emitting = false
	dust.one_shot = true
	dust.explosiveness = 1.0
	dust.amount = DUST_COUNT
	dust.lifetime = DUST_LIFETIME
	dust.direction = Vector3.UP
	dust.spread = 80.0
	dust.initial_velocity_min = DUST_SPEED.x
	dust.initial_velocity_max = DUST_SPEED.y
	dust.gravity = Vector3.DOWN * DUST_GRAVITY
	dust.color = DUST_COLOR
	var fade := Gradient.new()
	fade.set_color(0, Color.WHITE)
	fade.set_color(1, Color(1, 1, 1, 0))
	dust.color_ramp = fade
	return dust


func _on_slam_finished(outcome: SlamOutcome) -> void:
	($Slammer as Node3D).hide()
	if outcome.handed_over.is_empty():
		outcome_finished.emit()
		return
	# Rules say who got the stack; the pogs just slide to that side, top one first.
	var nodes: Array[Node3D] = []
	var from: Array[Transform3D] = []
	for i: int in outcome.stack_before.size():
		if outcome.handed_over.has(outcome.stack_before[i]):
			nodes.append($Pogs.get_child(i) as Node3D)
			from.append(nodes[-1].transform)
	var receiver := MatchEnums.Side.OPPONENT if outcome.slammer_side == MatchEnums.Side.PLAYER else MatchEnums.Side.PLAYER
	var ends := plan_handover(from, receiver)
	_tween = create_tween().set_parallel()
	for i: int in nodes.size():
		_tween.tween_property(nodes[i], ^"transform", ends[i], HANDOVER_TIME) 				.set_delay(HANDOVER_STAGGER * i / nodes.size()).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
	_tween.finished.connect(outcome_finished.emit)


func _spot(angle: float, ring: Vector2) -> Vector3:
	var reach := rng.randf_range(ring.x, ring.y)
	return Vector3(cos(angle) * reach, 0.0, sin(angle) * reach * DEPTH_SQUASH)


## Height of a pog's centre, counting levels up from the ground.
func _level_height(level: int) -> float:
	return (level + 0.5) * POG_HEIGHT


func _top_center() -> Vector3:
	return Vector3(0.0, $Pogs.get_child_count() * POG_HEIGHT, 0.0)


static func _make_pog_mesh() -> CylinderMesh:
	var mesh := CylinderMesh.new()
	mesh.top_radius = POG_RADIUS
	mesh.bottom_radius = POG_RADIUS
	mesh.height = POG_HEIGHT
	# Fine enough that yaw-jittered caps do not peek out between stacked pogs.
	mesh.radial_segments = 96
	mesh.rings = 0
	return mesh
