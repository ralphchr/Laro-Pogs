extends TestCase
## StackView, TuningPanel and the demo scene (docs/tasks/feat-stack-view.md).
## Tests run synchronously outside the scene tree, so they check poses, not tweens.

const VIEW_SCENE := "res://scenes/stack/stack_view.tscn"
const PANEL_SCENE := "res://scenes/stack/tuning_panel.tscn"
const DEMO_SCENE := "res://scenes/stack/stack_demo.tscn"


class ExtraTuning extends MatchTuning:
	@export var extra_without_range: float = 3.0


func test_scenes_instantiate_with_their_script_class() -> void:
	var expected := {VIEW_SCENE: &"StackView", PANEL_SCENE: &"TuningPanel", DEMO_SCENE: &"StackDemo"}
	for path: String in expected:
		var packed := load(path) as PackedScene
		check(packed != null, "scene loads: %s" % path)
		if packed == null:
			continue
		var root := packed.instantiate()
		var script := root.get_script() as Script
		check(script != null and script.get_global_name() == expected[path], "%s root is %s" % [path, expected[path]])
		root.free()


func test_show_stack_rebuilds_one_node_per_pog() -> void:
	var view := _view()
	view.show_stack(_pogs(10))
	check_eq(view.get_node("Pogs").get_child_count(), 10, "10 pogs shown")
	view.show_stack(_pogs(4))
	check_eq(view.get_node("Pogs").get_child_count(), 4, "rebuild leaves exactly 4")
	view.free()


func test_stack_is_face_down_with_index_0_on_top() -> void:
	var view := _view()
	var stack := _pogs(3)
	view.show_stack(stack)
	var pogs := view.get_node("Pogs").get_children()
	for i: int in pogs.size():
		var pog := pogs[i] as MeshInstance3D
		check(pog.basis.y.y < -0.99, "pog %d is face-down" % i)
		var material := pog.material_override as ShaderMaterial
		check_eq(material.get_shader_parameter("face_color"), stack[i].color, "pog %d face colour" % i)
		if i > 0:
			check(pog.position.y < (pogs[i - 1] as Node3D).position.y, "pog %d lies under pog %d" % [i, i - 1])
	view.free()


func test_each_landing_ends_in_its_own_pose() -> void:
	var view := _view()
	view.show_stack(_pogs(5))
	var landings: Array[MatchEnums.Landing] = [
		MatchEnums.Landing.FACE_UP,
		MatchEnums.Landing.FACE_DOWN,
		MatchEnums.Landing.EDGE,
		MatchEnums.Landing.KNOCKED_AWAY,
		MatchEnums.Landing.FACE_DOWN,
	]
	var ends := view.plan_landings(landings)
	check_eq(ends.size(), 5, "one end pose per pog")
	if ends.size() != 5:
		view.free()
		return
	var ground := StackView.POG_HEIGHT * 0.5

	var up := ends[0]
	check(up.basis.y.y > 0.99, "face-up shows its face")
	check(absf(up.origin.y - ground) < 0.01, "face-up lies on the ground")
	check(_flat_distance(up) > StackView.POG_RADIUS * 2.0, "face-up lands clear of the stack")

	var edge := ends[2]
	check(absf(edge.basis.y.y) < 0.5, "edge pog is steeply tilted")
	check(edge.origin.y > StackView.POG_RADIUS * 0.5, "edge pog stands on its rim, above the ground")
	check(_flat_distance(edge) > StackView.POG_RADIUS * 2.0, "edge lands clear of the stack")
	var to_camera := ((view.get_node("Camera3D") as Camera3D).position - edge.origin).normalized()
	check(edge.basis.y.dot(to_camera) < 0.75, "edge pog is seen at an angle, not mistaken for a flat one")

	var away := ends[3]
	check(_flat_distance(away) > 1.0, "knocked away ends far")
	check(_flat_distance(away) > _flat_distance(up), "knocked away ends farther than face-up")

	for i: int in [1, 4]:
		check(ends[i].basis.y.y < -0.99, "pog %d stays face-down" % i)
		check(_flat_distance(ends[i]) < 0.001, "pog %d returns to the stack" % i)
	check(is_equal_approx(ends[1].origin.y, StackView.POG_HEIGHT * 1.5), "upper survivor restacks second from the ground")
	check(is_equal_approx(ends[4].origin.y, ground), "lower survivor restacks on the ground")
	view.free()


func test_handover_slides_the_stack_past_itself_to_the_receiver() -> void:
	var view := _view()
	view.show_stack(_pogs(5))
	var from: Array[Transform3D] = []
	for pog: Node in view.get_node("Pogs").get_children():
		from.append((pog as Node3D).transform)
	# The player's side is the near edge of the screen (+z), the opponent's the far one (-z).
	for receiver: MatchEnums.Side in [MatchEnums.Side.PLAYER, MatchEnums.Side.OPPONENT]:
		var toward := 1.0 if receiver == MatchEnums.Side.PLAYER else -1.0
		var ends := view.plan_handover(from, receiver)
		check_eq(ends.size(), 5, "one end pose per handed-over pog")
		var spots := {}
		for i: int in ends.size():
			check(ends[i].origin.z * toward > StackView.POG_RADIUS * 2.0, "pog %d ends past the stack on side %d" % [i, receiver])
			check(ends[i].basis.y.y < -0.99, "pog %d stays face-down" % i)
			check(is_equal_approx(ends[i].origin.y, from[i].origin.y), "pog %d keeps its height" % i)
			spots[ends[i].origin] = true
		check_eq(spots.size(), 5, "no two pogs share a spot")
	view.free()


func test_no_handover_plans_no_move() -> void:
	var view := _view()
	check(view.plan_handover([], MatchEnums.Side.PLAYER).is_empty(), "nothing handed over, nothing planned")
	view.free()


func test_slammer_misses_by_the_aim_error() -> void:
	var view := _view()
	view.show_stack(_pogs(10))
	check(_flat(view.slam_point(1.0)).length() < 0.001, "perfect aim hits the centre")
	check(is_equal_approx(_flat(view.slam_point(0.0)).length(), StackView.MAX_MISS), "no aim misses by the most")
	check(is_equal_approx(_flat(view.slam_point(0.5)).length(), StackView.MAX_MISS * 0.5), "half aim, half miss")
	view.free()


func test_panel_builds_one_slider_per_exported_number() -> void:
	var tuning := MatchTuning.new()
	var panel := _panel()
	panel.bind(tuning)
	panel.bind(tuning)
	var names := _exported_numbers(tuning)
	check(not names.is_empty(), "MatchTuning has numbers")
	check_eq(panel.find_children("*", "HSlider", true, false).size(), names.size(), "one slider per number, even after rebinding")
	var defaults := MatchTuning.new()
	for property: String in names:
		check(panel.find_child(property, true, false) is HSlider, "slider for %s" % property)
		check_eq(tuning.get(property), defaults.get(property), "binding does not change %s" % property)
	panel.free()


func test_slider_edits_apply_live_within_the_range_hint() -> void:
	var tuning := MatchTuning.new()
	var panel := _panel()
	panel.bind(tuning)
	var base := panel.find_child("base_p", true, false) as HSlider
	var depth := panel.find_child("top_bonus_depth", true, false) as HSlider
	if base == null or depth == null:
		check(false, "sliders exist")
		panel.free()
		return
	_drag(base, 0.25)
	check(is_equal_approx(tuning.base_p, 0.25), "float edit applies")
	check_eq(depth.min_value, 1.0, "range hint minimum")
	check_eq(depth.max_value, 20.0, "range hint maximum")
	_drag(depth, 7.4)
	check_eq(tuning.top_bonus_depth, 7, "int tunable stays whole")
	check(panel.values_text().contains("var base_p: float = 0.25"), "float printed as a default")
	check(panel.values_text().contains("var top_bonus_depth: int = 7"), "int printed as a default")
	panel.free()


func test_new_tunable_without_a_range_still_gets_a_usable_slider() -> void:
	var tuning := ExtraTuning.new()
	var panel := _panel()
	panel.bind(tuning)
	var slider := panel.find_child("extra_without_range", true, false) as HSlider
	check(slider != null, "new tunable appears without code changes")
	if slider != null:
		check(is_equal_approx(slider.value, 3.0), "starts at the current value")
		check(slider.max_value > 3.0, "leaves room to raise it")
		check_eq(tuning.extra_without_range, 3.0, "binding keeps the value")
	panel.free()


func test_shake_strength_is_zero_for_a_whiff_rises_and_is_capped() -> void:
	check_eq(StackView.shake_strength(1.0, 0), 0.0, "nothing flipped, no shake")
	check_eq(StackView.shake_strength(0.0, 5), 0.0, "no power, no shake")
	check(StackView.shake_strength(0.8, 3) > StackView.shake_strength(0.4, 3), "more power shakes more")
	check(StackView.shake_strength(0.8, 6) > StackView.shake_strength(0.8, 3), "more flipped pogs shake more")
	check(StackView.shake_strength(1.0, 1) > 0.0, "one flip shakes a little")
	check_eq(StackView.shake_strength(1.0, 500), StackView.SHAKE_MAX, "capped")
	check_eq(StackView.shake_strength(9.0, 500), StackView.SHAKE_MAX, "out-of-range power is clamped")


func test_outcome_finishes_exactly_once_with_the_feel_effects_on() -> void:
	var view := _view()
	view._ready()
	var outcome := SlamOutcome.new()
	outcome.attempt = SlamAttempt.make(0.5, 1.0)
	outcome.stack_before = _pogs(4)
	outcome.landings = [MatchEnums.Landing.FACE_UP, MatchEnums.Landing.FACE_DOWN, MatchEnums.Landing.EDGE, MatchEnums.Landing.FACE_DOWN]
	var finished: Array[int] = [0]
	view.outcome_finished.connect(func() -> void: finished[0] += 1)
	view.show_stack(outcome.stack_before)
	view._squash()
	check(is_equal_approx(view.get_node("Pogs").scale.y, StackView.SQUASH_SCALE_Y), "the stack squashes on impact")
	check_eq(finished[0], 0, "the hit does not finish the outcome")
	view._on_slam_finished(outcome)
	check_eq(finished[0], 1, "finished once")
	view.show_stack(_pogs(2))
	check_eq(view.get_node("Pogs").scale, Vector3.ONE, "a new stack starts unsquashed")
	check_eq(view.get_node("Camera3D").position, view._camera_home, "and with the camera home")
	view.free()


## Sliders only emit value_changed inside the scene tree, so emit it here.
func _drag(slider: HSlider, value: float) -> void:
	slider.value = value
	slider.value_changed.emit(slider.value)


func _view() -> StackView:
	var view := (load(VIEW_SCENE) as PackedScene).instantiate() as StackView
	view.rng.seed = 1
	return view


func _panel() -> TuningPanel:
	return (load(PANEL_SCENE) as PackedScene).instantiate() as TuningPanel


func _pogs(count: int) -> Array[PogData]:
	var pogs: Array[PogData] = []
	for i: int in count:
		pogs.append(PogData.make(StringName("p%d" % i), "Pog %d" % i, PogData.Rarity.COMMON, Color.from_hsv(i / float(count), 0.8, 0.9)))
	return pogs


func _exported_numbers(object: Object) -> Array[String]:
	var names: Array[String] = []
	var exported := PROPERTY_USAGE_SCRIPT_VARIABLE | PROPERTY_USAGE_EDITOR
	for property: Dictionary in object.get_property_list():
		if property["usage"] & exported == exported and property["type"] in [TYPE_INT, TYPE_FLOAT]:
			names.append(property["name"])
	return names


func _flat(point: Vector3) -> Vector2:
	return Vector2(point.x, point.z)


func _flat_distance(pose: Transform3D) -> float:
	return _flat(pose.origin).length()
