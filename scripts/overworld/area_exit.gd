class_name AreaExit
extends Interactable
## Owner: feat/areas. A way out of an area, at its edge (GDD §2, §6). Interacting travels to the
## area it names, arriving at the entry marker. A closed way shows the area's closed_hint instead.

const PROMPT_HEIGHT := 2.2
const REACH_RADIUS := 0.5

## The area this exit leads to: data/areas/<area_id>.tres.
@export var area_id: StringName
## The marker under that area's Entries node where the player arrives.
@export var entry: StringName
## Painted on a board beside the exit. Empty means no board.
@export var sign_text: String = ""


func _ready() -> void:
	set_meta(&"prompt_height", PROMPT_HEIGHT)
	if get_child_count() == 0:
		var shape := CollisionShape3D.new()
		shape.shape = SphereShape3D.new()
		(shape.shape as SphereShape3D).radius = REACH_RADIUS
		shape.position.y = 0.5
		add_child(shape)
	if not sign_text.is_empty():
		_add_sign()


func interact() -> void:
	super()
	if SceneFlow.travel_to(area_id, entry):
		return
	var data := SceneFlow.area_data(area_id)
	if data and SceneFlow.world:
		SceneFlow.world.show_hint(data.closed_hint)


## A post with a board on it, just behind the exit.
func _add_sign() -> void:
	var wood := BlockKit.tiled(PixelTextures.wood_planks(), Color(0.65, 0.55, 0.5))
	BlockKit.box(self, Vector3(0.12, 1.5, 0.12), Vector3(0.0, 0.75, -0.2), wood)
	var board := BlockKit.picture(PixelTextures.direction_sign(sign_text))
	BlockKit.quad(self, Vector2(1.5, 0.5), Vector3(0.0, 1.45, -0.12), board)
